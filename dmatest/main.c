// Skink Max: DMA (rtl/skinkmax_dma.sv), the card engine's and the sound's,
// and the CPU's cache-block instructions (Zicbom) that keep the data cache
// out of its way. Results go to the log.
//
// What's right comes from outside DMA: the boot loader's byte-by-byte card
// reads (../boot, sd.c), and, for the sound, the simulator, which checks
// every frame that plays is the next of the pattern (left n, right ~n).
//  1. The card to RAM: blocks read by DMA into three segments, cut across
//     the blocks, the lines already in the cache; what the cache holds is
//     the old data until cbo.inval, then the card's, as the byte path reads.
//  2. RAM to the card: blocks written into the cache, cleaned out to RAM
//     (cbo.clean), written to the card by DMA from three segments; read
//     back through the byte path.
//  3. A single block (CMD17), one segment.
//  4. Aborting a DMA read: it stops, the list is cleared, and reading again
//     works.
//  5. The interrupt when a DMA read has finished: the PLIC's source 2.
//  6. The sound: played from a ring in RAM, refilled a period at a time on
//     its interrupt and cleaned, as ALSA's driver does; the ring's position
//     goes round, and the period's interrupt comes each time.
//  6b. The same with the card reading by DMA between the refills, each
//     read checked against the byte path, as when a program loads while
//     the sound plays.
//  7. Speed: blocks in a row by DMA, read and written.
#include <stdint.h>
#include "log.h"
#include "sd.h"
#include "skinkmax.h"

#ifdef DMATEST_SIM
#define ROW          12       // blocks in a row
#define SPEED        16
#define SCRATCH      80000u   // blocks written here (inside the image)
#define SOUND_FRAMES 4096
#else
#define ROW          64
#define SPEED        2048
#define SCRATCH      4194304u // 2 GiB in, past Skink Max's partitions
#define SOUND_FRAMES (48000 * 5)
#endif

// The PLIC, machine mode's context (rtl/skinkmax_plic.sv): a source stays
// pending until it's claimed
#define PLIC         0x0C000000ul
#define PRIORITY(n)  (*(volatile uint32_t *)(PLIC + 4 * (n)))
#define PENDING      (*(volatile uint32_t *)(PLIC + 0x1000))
#define ENABLE_M     (*(volatile uint32_t *)(PLIC + 0x2000))
#define THRESHOLD_M  (*(volatile uint32_t *)(PLIC + 0x200000))
#define CLAIM_M      (*(volatile uint32_t *)(PLIC + 0x200004))
#define SRC_SPI   2
#define SRC_SOUND 6

// The card engine's DMA (rtl/skinkmax_spi.sv)
#define ENG_SG      ((volatile uint64_t *)(SPI_BASE + 0xB8))
#define ENG_SGCLEAR ((volatile uint64_t *)(SPI_BASE + 0xC0))
#define ENG_DMA     (1ull << 14)

// The sound (rtl/skinkmax_sound.sv)
#define SND_BASE    0x10006000ul
#define SND_STATUS  ((volatile uint64_t *)(SND_BASE + 0x08))
#define SND_CTRL    ((volatile uint64_t *)(SND_BASE + 0x10))
#define SND_PLAYED  ((volatile uint64_t *)(SND_BASE + 0x20))
#define SND_DBASE   ((volatile uint64_t *)(SND_BASE + 0x28))
#define SND_DSIZE   ((volatile uint64_t *)(SND_BASE + 0x30))
#define SND_DPERIOD ((volatile uint64_t *)(SND_BASE + 0x38))
#define SND_DPOS    ((volatile uint64_t *)(SND_BASE + 0x40))
#define SND_DDEPTH  ((volatile uint64_t *)(SND_BASE + 0x48))
#define SND_PLAY    1ull
#define SND_DMAON   4ull
#define SND_PIE     8ull
#define SND_PERIOD_HIT (1ull << 33)

#define LINE 64

static int failures;

static void check(const char *what, int ok)
{
	log_printf("%s: %s\n", what, ok ? "right" : "WRONG");
	if (!ok) failures++;
}

// Takes source src's interrupt as a handler would: claimed, the device's
// cause cleared by off(), completed. Whether it was pending.
static int take(int src, void (*off)(void))
{
	PRIORITY(src) = 1;
	ENABLE_M = 1u << src;
	THRESHOLD_M = 0;
	int was = (PENDING >> src) & 1;
	uint32_t id = CLAIM_M;
	off();
	if (id) CLAIM_M = id;
	ENABLE_M = 0;
	return was && id == (uint32_t)src;
}

// ---- The cache ----

static void cbo_clean(const void *p, unsigned n)
{
	for (uintptr_t a = (uintptr_t)p & ~(uintptr_t)(LINE - 1); a < (uintptr_t)p + n; a += LINE)
		__asm__ volatile(".insn i 0x0F, 2, x0, %0, 1" : : "r"(a) : "memory");
	__asm__ volatile("fence rw, rw" : : : "memory");
}

static void cbo_inval(const void *p, unsigned n)
{
	__asm__ volatile("fence rw, rw" : : : "memory");
	for (uintptr_t a = (uintptr_t)p & ~(uintptr_t)(LINE - 1); a < (uintptr_t)p + n; a += LINE)
		__asm__ volatile(".insn i 0x0F, 2, x0, %0, 0" : : "r"(a) : "memory");
}

// ---- The card, as sdtest works it ----

static void byte_out(uint8_t b)
{
	*SPI_TXDATA = b;
	while (*SPI_RXDATA & SPI_RX_EMPTY) {
	}
}

static void select(void) { *SPI_CSMODE = SPI_CSMODE_HOLD; }

static void deselect(void)
{
	*SPI_CSMODE = SPI_CSMODE_OFF;
	byte_out(0xFF);
}

static uint64_t wait_done(void)
{
	uint64_t s;
	while ((s = *ENG_STATUS) & ENG_RUNNING) {
	}
	return s;
}

static uint64_t command(int index, uint32_t arg, uint64_t flags)
{
	*ENG_CMD = ENG_COMMAND | ENG_INDEX(index) | ENG_ARG(arg) | flags;
	return wait_done();
}

static int block_addressed;
static uint32_t addr(uint32_t lba) { return block_addressed ? lba : lba * 512; }

struct seg {
	void *p;
	unsigned n;
};

static void give(const struct seg *sg, int nsg)
{
	*ENG_SGCLEAR = 1;
	for (int i = 0; i < nsg; i++)
		*ENG_SG = (uint64_t)(uintptr_t)sg[i].p | (uint64_t)sg[i].n << 32;
}

// n blocks from lba into the segments by DMA; the engine's error, or -1
static int dma_read(uint32_t lba, unsigned n, const struct seg *sg, int nsg)
{
	give(sg, nsg);
	select();
	uint64_t s = command(n > 1 ? 18 : 17, addr(lba), 0);
	if (ENG_ERR(s) || ENG_R1(s)) {
		deselect();
		return -1;
	}
	*ENG_BLKLEN = 512;
	*ENG_CMD = ENG_READ | ENG_CHECK | ENG_DMA | ENG_BLOCKS(n);
	s = wait_done();
	int err = ENG_ERR(s);
	if (!(s & ENG_FINISHED)) err = -2;
	if (n > 1) command(12, 0, ENG_R1B);
	deselect();
	return err;
}

static int dma_write(uint32_t lba, unsigned n, const struct seg *sg, int nsg)
{
	give(sg, nsg);
	select();
	uint64_t s = command(n > 1 ? 25 : 24, addr(lba), 0);
	if (ENG_ERR(s) || ENG_R1(s)) {
		deselect();
		return -1;
	}
	*ENG_BLKLEN = 512;
	*ENG_CMD = ENG_WRITE | ENG_DMA | (n > 1 ? ENG_MULTI : 0) | ENG_BLOCKS(n);
	s = wait_done();
	int err = ENG_ERR(s);
	if (!(s & ENG_FINISHED)) err = -2;
	deselect();
	return err;
}

static int same(const uint8_t *a, const uint8_t *b, unsigned n)
{
	for (unsigned i = 0; i < n; i++)
		if (a[i] != b[i]) return 0;
	return 1;
}

static int all(const uint8_t *a, uint8_t v, unsigned n)
{
	for (unsigned i = 0; i < n; i++)
		if (a[i] != v) return 0;
	return 1;
}

static int byte_read(uint32_t lba, unsigned n, uint8_t *dst)
{
	for (unsigned i = 0; i < n; i++)
		if (sd_read(lba + i, dst + 512 * i) != SD_OK) return 0;
	return 1;
}

static void fill(uint8_t *p, unsigned n, uint32_t seed)
{
	for (unsigned i = 0; i < n; i++) {
		seed = seed * 1103515245u + 12345u;
		p[i] = (uint8_t)(seed >> 16);
	}
}

// Buffers apart from each other, each line-aligned; big ones at 0x81000000
// as link.ld has it
static uint8_t want[ROW * 512] __attribute__((aligned(LINE)));
static uint8_t seg_a[512] __attribute__((aligned(LINE)));
static uint8_t seg_b[2048] __attribute__((aligned(LINE)));
static uint8_t seg_c[ROW * 512] __attribute__((aligned(LINE)));
#define BIG ((uint8_t *)0x81000000ul)

// Three segments over n blocks: 192 bytes, then 1024, then the rest, so
// each block but the first is cut across two of them
static int three(struct seg *sg, unsigned n)
{
	sg[0] = (struct seg){seg_a, 192};
	sg[1] = (struct seg){seg_b, 1024};
	sg[2] = (struct seg){seg_c, n * 512 - 1216};
	return 3;
}

static void gather(uint8_t *dst, unsigned n)
{
	for (unsigned i = 0; i < 192; i++) dst[i] = seg_a[i];
	for (unsigned i = 0; i < 1024; i++) dst[192 + i] = seg_b[i];
	for (unsigned i = 0; i < n * 512 - 1216; i++) dst[1216 + i] = seg_c[i];
}

static void scatter(const uint8_t *src, unsigned n)
{
	for (unsigned i = 0; i < 192; i++) seg_a[i] = src[i];
	for (unsigned i = 0; i < 1024; i++) seg_b[i] = src[192 + i];
	for (unsigned i = 0; i < n * 512 - 1216; i++) seg_c[i] = src[1216 + i];
}

static void set_all(uint8_t v)
{
	for (unsigned i = 0; i < sizeof seg_a; i++) seg_a[i] = v;
	for (unsigned i = 0; i < sizeof seg_b; i++) seg_b[i] = v;
	for (unsigned i = 0; i < sizeof seg_c; i++) seg_c[i] = v;
}

static void inval_all(void)
{
	cbo_inval(seg_a, sizeof seg_a);
	cbo_inval(seg_b, sizeof seg_b);
	cbo_inval(seg_c, sizeof seg_c);
}

static void clean_all(void)
{
	cbo_clean(seg_a, sizeof seg_a);
	cbo_clean(seg_b, sizeof seg_b);
	cbo_clean(seg_c, sizeof seg_c);
}

// ---- 6. The sound ----

#define RING_PERIODS 4
#define PERIOD_FRAMES 256
#define RING_FRAMES (RING_PERIODS * PERIOD_FRAMES)
static uint32_t ring[RING_FRAMES] __attribute__((aligned(LINE)));
static uint32_t snd_n;   // the next frame's number: left n, right ~n

static void ring_fill(unsigned period)
{
	uint32_t *p = ring + period * PERIOD_FRAMES;
	for (unsigned i = 0; i < PERIOD_FRAMES; i++, snd_n++)
		p[i] = (uint16_t)snd_n | (uint32_t)(uint16_t)~snd_n << 16;
	cbo_clean(p, PERIOD_FRAMES * 4);
}

static void period_off(void) { *SND_STATUS = SND_PERIOD_HIT; }
static void eng_off(void) { *ENG_IE = 0; }

// card: the card reads by DMA alongside, between the refills, as when a
// program loads while the sound plays
static void test_sound(int card)
{
	if (card)
		log_printf("6b. The sound by DMA, the card reading by DMA alongside\n");
	else
		log_printf("6. The sound by DMA\n");
	struct seg big = {BIG, 4 * 512};
	unsigned reads = 0, bad_reads = 0;
	int known = !card || byte_read(2048, 4, want);
	uint64_t hz = skinkmax_timebase();
	*SND_CTRL = 0;
	snd_n = 0;
	for (unsigned p = 0; p < RING_PERIODS; p++) ring_fill(p);
	*SND_DBASE = (uintptr_t)ring;
	*SND_DSIZE = sizeof ring;
	*SND_DPERIOD = PERIOD_FRAMES * 4;
	*SND_DDEPTH = 64;
	*SND_CTRL = 0;   // the position back to the ring's start
	check("set up: at the ring's start, nothing waiting", *SND_DPOS == 0 && (*SND_STATUS & 0x7FF) == 0);
	*SND_CTRL = SND_PLAY | SND_DMAON | SND_PIE;

	// Each period the device has passed is refilled with what comes after
	// the rest of the ring, and cleaned out of the cache
	unsigned next = 0, irqs = 0, max_level = 0, dry = 0, wrapped = 0;
	uint64_t pos_was = 0;
	uint64_t end = skinkmax_mtime() + (uint64_t)(SOUND_FRAMES + 4 * RING_FRAMES) * hz / 48000;
	while (snd_n < SOUND_FRAMES + RING_FRAMES && skinkmax_mtime() < end) {
		uint64_t st = *SND_STATUS;
		unsigned lv = (unsigned)(st & 0x7FF);
		if (lv > max_level) max_level = lv;
		dry |= (st >> 32) & 1;
		uint64_t pos = *SND_DPOS;
		if (pos < pos_was) wrapped++;
		pos_was = pos;
		if (!(PENDING & (1u << SRC_SOUND))) {
			if (card) {
				cbo_inval(BIG, 4 * 512);
				int e = dma_read(2048, 4, &big, 1);
				cbo_inval(BIG, 4 * 512);
				reads++;
				if (e != 0 || !same(BIG, want, 4 * 512)) bad_reads++;
			}
			continue;
		}
		if (!take(SRC_SOUND, period_off)) continue;
		irqs++;
		ring_fill(next);
		next = (next + 1) % RING_PERIODS;
	}
	check("a period's interrupt each time round", irqs == SOUND_FRAMES / PERIOD_FRAMES);
	check("the position went round the ring", wrapped >= SOUND_FRAMES / RING_FRAMES - 1);
	check("never ahead by more than ddepth pairs", max_level <= 64);
	// Wait for the frames fed so far to play, then stop
	while (*SND_PLAYED < SOUND_FRAMES && skinkmax_mtime() < end) {
	}
	uint64_t played = *SND_PLAYED;
	dry |= (*SND_STATUS >> 32) & 1;
	*SND_CTRL = 0;
	log_printf("  %u periods, round the ring %u times, the FIFO at most %u pairs full\n", irqs,
	           wrapped, max_level);
	check("all played, never dry", played >= SOUND_FRAMES && !dry);
	if (card) {
		log_printf("  %u reads of 4 blocks alongside\n", reads);
		check("the card's reads, as the byte path reads them", known && reads > 0 && bad_reads == 0);
	}
}

int main(void)
{
	uint64_t s;
	struct seg sg[3];
	*ENG_TIMEOUT = 2000000;   // about a second at 17.5 MHz

	struct sd_info info;
	int ok = sd_init(&info) == SD_OK;
	check("the card, started by the byte path", ok);
	if (!ok) goto out;
	block_addressed = info.block_addressed;

	log_printf("1. The card to RAM by DMA\n");
	ok = byte_read(2048, 4, want);
	set_all(0xA5);
	clean_all();   // in RAM, and still in the cache
	int e = dma_read(2048, 4, sg, three(sg, 4));
	check("four blocks into three segments", ok && e == 0);
	check("the cache still has the old data", all(seg_a, 0xA5, 192) && all(seg_b, 0xA5, 1024));
	inval_all();
	gather(BIG, 4);
	check("after cbo.inval, the card's, as the byte path reads it", same(BIG, want, 4 * 512));
	check("past the segments, untouched", all(seg_a + 192, 0xA5, sizeof seg_a - 192) &&
	                                      all(seg_b + 1024, 0xA5, sizeof seg_b - 1024) &&
	                                      all(seg_c + 4 * 512 - 1216, 0xA5, sizeof seg_c - (4 * 512 - 1216)));
	set_all(0);
	clean_all();
	e = dma_read(2048, ROW, sg, three(sg, ROW));
	inval_all();
	gather(BIG, ROW);
	check("blocks in a row", e == 0 && byte_read(2048, ROW, want) && same(BIG, want, ROW * 512));

	log_printf("2. RAM to the card by DMA\n");
	select();
	s = command(59, 1, 0);
	deselect();
	check("CMD59: the card checks CRCs", !ENG_ERR(s) && ENG_R1(s) == 0);
	fill(want, ROW * 512, SCRATCH ^ (uint32_t)skinkmax_cycles());
	scatter(want, ROW);
	clean_all();
	e = dma_write(SCRATCH, ROW, sg, three(sg, ROW));
	select();
	s = command(59, 0, 0);
	deselect();
	check("blocks written from three segments", e == 0 && !ENG_ERR(s));
	check("read back through the byte path", byte_read(SCRATCH, ROW, BIG) && same(BIG, want, ROW * 512));

	log_printf("3. A single block\n");
	sg[0] = (struct seg){seg_c, 512};
	cbo_inval(seg_c, 512);
	e = dma_read(12345, 1, sg, 1);
	cbo_inval(seg_c, 512);
	check("CMD17 by DMA, as the byte path reads it", e == 0 && byte_read(12345, 1, want) && same(seg_c, want, 512));

	log_printf("4. Aborting\n");
	give(sg, three(sg, ROW));
	select();
	command(18, addr(2048), 0);
	*ENG_BLKLEN = 512;
	*ENG_CMD = ENG_READ | ENG_CHECK | ENG_DMA | ENG_BLOCKS(ROW);
	while ((*ENG_COUNT & 0xFFFF) < 2) {
	}
	*ENG_CMD = ENG_ABORT;
	s = wait_done();
	check("aborted, and finished", ENG_ERR(s) == 7 && (s & ENG_FINISHED));
	s = command(12, 0, ENG_R1B);
	deselect();
	*ENG_SGCLEAR = 1;
	check("CMD12 after it; the list cleared", !ENG_ERR(s) && ENG_R1(s) == 0 && *ENG_SG == 0);
	set_all(0);
	clean_all();
	e = dma_read(4097, 4, sg, three(sg, 4));
	inval_all();
	gather(BIG, 4);
	check("reading again", e == 0 && byte_read(4097, 4, want) && same(BIG, want, 4 * 512));

	log_printf("5. The interrupt\n");
	*ENG_IE = 0;
	take(SRC_SPI, eng_off);
	sg[0] = (struct seg){seg_c, 512};
	*ENG_IE = 1;
	e = dma_read(12345, 1, sg, 1);
	check("finished: pending, claimed", e == 0 && take(SRC_SPI, eng_off));
	check("off and completed: not pending", !(PENDING & (1u << SRC_SPI)));

	// The old sound device: gone from cores of version 1 up, which have the
	// Sound Blaster 16 in its place
	if ((*SND_STATUS >> 56) == 0) {
		test_sound(0);
		test_sound(1);
	}

	log_printf("7. Speed\n");
	sg[0] = (struct seg){BIG, SPEED * 512};
	uint64_t t0 = skinkmax_mtime();
	e = dma_read(4096, SPEED, sg, 1);
	uint64_t us = (skinkmax_mtime() - t0) * 1000000 / skinkmax_timebase();
	check("reading", e == 0);
	log_printf("  %u blocks read in %u us, %u KB/s\n", SPEED, (unsigned)us,
	           (unsigned)((uint64_t)SPEED * 512 * 1000000 / 1024 / us));
	cbo_clean(BIG, SPEED * 512);
	t0 = skinkmax_mtime();
	e = dma_write(SCRATCH, SPEED, sg, 1);
	us = (skinkmax_mtime() - t0) * 1000000 / skinkmax_timebase();
	check("writing", e == 0);
	log_printf("  %u blocks written in %u us, %u KB/s\n", SPEED, (unsigned)us,
	           (unsigned)((uint64_t)SPEED * 512 * 1000000 / 1024 / us));

out:
	log_printf(failures ? "\n%d WRONG.\n" : "\nAll right.\n", failures);
	log_printf("Done.\n");
	for (;;) __asm__ volatile("wfi");
}
