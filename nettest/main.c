// Skink Max: the mailbox (rtl/skinkmax_io.sv), the 64 KB of DDR3 at
// 0x1FF00000 that the ARM side sees too, where Main_MiSTer's network bridge
// trades frames with the kernel's skinkmax_eth. Results go to the log.
//  1. The version says the core has it.
//  2. Every word holds its own value, written and read back.
//  3. Bytes, halves and words, written and read in their places.
//  4. The same words while the caches refill and write back all around them.
//  5. The bridge answers and sends frames back (the simulator's does; on the
//     board this needs the wire, so it's left out there).
//  6. Speed: clocks a word, read and written.
#include <stdint.h>
#include "log.h"
#include "skinkmax.h"

#define VERSION (*(volatile uint64_t *)0x10006008 >> 56)
#define MB      0x1FF00000ul
#define MB_SIZE 0x10000u
#define MB64(o) (*(volatile uint64_t *)(MB + (o)))
#define MB32(o) (*(volatile uint32_t *)(MB + (o)))
#define MB16(o) (*(volatile uint16_t *)(MB + (o)))
#define MB8(o)  (*(volatile uint8_t *)(MB + (o)))

// The bridge's words (Main_MiSTer, support/skinkmax/skinkmax_enet.cpp)
#define MAGIC   0x0000
#define GEN     0x0008
#define TXW     0x0010
#define RXW     0x0020
#define RXR     0x0028
#define MAC     0x0030
#define ANSWER  0x0038
#define HOSTMAC 0x0040
#define TX(n)   (0x1000 + 0x800 * ((n) % 8))
#define RX(n)   (0x5000 + 0x800 * ((n) % 16))
#define SKMETH01 0x534B4D4554483031ull

static int failures;

static void result(const char *what, int bad)
{
	log_printf("%s: %s", what, bad ? "FAIL" : "ok");
	if (bad)
		log_printf(" (%d wrong)", bad);
	log_printf("\n");
	failures += bad != 0;
}

static uint64_t mix(uint64_t x)
{
	x ^= x >> 30;
	x *= 0xBF58476D1CE4E5B9ull;
	x ^= x >> 27;
	x *= 0x94D049BB133111EBull;
	return x ^ x >> 31;
}

static void words(void)
{
	int bad = 0;

	for (uint32_t o = 0; o < MB_SIZE; o += 8)
		MB64(o) = mix(o + 1);
	for (uint32_t o = 0; o < MB_SIZE; o += 8)
		bad += MB64(o) != mix(o + 1);
	result("every word", bad);
}

static void parts(void)
{
	const uint32_t at = 0x2340;
	int bad = 0;

	MB64(at) = 0x1111111111111111ull;
	MB64(at + 8) = 0x2222222222222222ull;
	MB8(at + 1) = 0xA5;
	MB16(at + 4) = 0xBEEF;
	MB8(at + 7) = 0x5A;
	MB32(at + 12) = 0xC0FFEE00;
	bad += MB64(at) != 0x5A11BEEF1111A511ull;
	bad += MB64(at + 8) != 0xC0FFEE0022222222ull;
	bad += MB8(at + 1) != 0xA5;
	bad += MB8(at + 2) != 0x11;
	bad += MB16(at + 4) != 0xBEEF;
	bad += MB16(at + 6) != 0x5A11;
	bad += MB32(at) != 0x1111A511;
	bad += MB32(at + 4) != 0x5A11BEEF;
	bad += MB32(at + 12) != 0xC0FFEE00;
	result("bytes, halves, words", bad);
}

// More than the data cache holds, so most steps miss and push a line out
#define BIG (96 * 1024 / 8)
static uint64_t big[BIG];

static void among_misses(void)
{
	int bad = 0;

	for (int pass = 0; pass < 2; pass++)
		for (uint32_t i = 0; i < BIG / 8; i++) {
			uint32_t at = i * 8 * 7 % BIG;       // another line each time
			uint32_t o = i * 8 % MB_SIZE;

			if (pass) {
				bad += big[at] != mix(at + 77);
				bad += MB64(o) != mix(o + 5);
			}
			big[at] = mix(at + 77);
			MB64(o) = mix(o + 5);
			__asm__ volatile("fence");
			bad += MB64(o) != mix(o + 5);
		}
	result("among cache misses", bad);
}

#ifdef NETTEST_SIM
static void frames(void)
{
	uint64_t start, txw = 0, rxr = 0;
	int bad = 0;

	MB64(MAGIC) = 0;
	for (uint32_t o = 8; o <= HOSTMAC; o += 8)
		MB64(o) = 0;
	MB64(MAC) = 1ull << 63 | 0x021122334455ull;
	MB64(GEN) = 0x12345678;
	MB64(MAGIC) = SKMETH01;
	start = skinkmax_mtime();
	while (MB64(ANSWER) != (1ull << 32 | 0x12345678))
		if (skinkmax_mtime() - start > 100000) {
			result("the bridge answers", 1);
			return;
		}
	bad += MB64(HOSTMAC) != (1ull << 63 | 0x021122334455ull);
	result("the bridge answers", bad);

	bad = 0;
	for (int n = 0; n < 40; n += 4) {
		for (int k = 0; k < 4; k++) {
			uint32_t len = 60 + (n + k) * 37 % 1455;

			for (uint32_t i = 0; i < len; i += 8)
				MB64(TX(txw) + 8 + i) = mix(n + k + i * 64);
			MB64(TX(txw)) = len;
			MB64(TXW) = ++txw;
		}
		start = skinkmax_mtime();
		while (MB64(RXW) != txw && skinkmax_mtime() - start < 100000)
			;
		for (int k = 0; k < 4; k++) {
			uint32_t len = 60 + (n + k) * 37 % 1455;

			bad += MB64(RX(rxr)) != len;
			for (uint32_t i = 0; i < len; i += 8)
				bad += MB64(RX(rxr) + 8 + i) != mix(n + k + i * 64);
			MB64(RXR) = ++rxr;
		}
	}
	result("frames there and back", bad);
	MB64(MAGIC) = 0;
}
#endif

static void speed(void)
{
	uint64_t t, sum = 0;

	t = skinkmax_cycles();
	for (uint32_t o = 0x1000; o < 0x1800; o += 32) {
		sum += MB64(o);
		sum += MB64(o + 8);
		sum += MB64(o + 16);
		sum += MB64(o + 24);
	}
	t = skinkmax_cycles() - t;
	log_printf("a word read in %u clocks", (unsigned)(t / 256));
	t = skinkmax_cycles();
	for (uint32_t o = 0x1000; o < 0x1800; o += 32) {
		MB64(o) = sum;
		MB64(o + 8) = sum;
		MB64(o + 16) = sum;
		MB64(o + 24) = sum;
	}
	t = skinkmax_cycles() - t;
	log_printf(", written in %u\n", (unsigned)(t / 256));
}

int main(void)
{
	log_printf("The network bridge's mailbox, core version %u\n", (unsigned)VERSION);
	if (VERSION < 2) {
		log_printf("This core hasn't got it\nDone.\n");
		return 0;
	}
	words();
	parts();
	among_misses();
#ifdef NETTEST_SIM
	frames();
#endif
	speed();
	log_printf("%s\nDone.\n", failures ? "FAILED" : "All passed");
	return 0;
}
