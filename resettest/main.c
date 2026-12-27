// Skink Max: the test of starting again (rtl/skinkmax_soc.sv's copy of the
// loaded program, and the reset register in rtl/skinkmax_io.sv). Results go
// to the log.
//
// The program runs several times. A count of the runs and the clock's time
// are kept in RAM outside the program, so they live through a reset. Each
// run but the last overwrites a variable in its own image, a register of a
// device, and the count, pushes them out of the data cache into the DDR3,
// and has itself reset:
//  run 1: 0x7777 written to the reset register
//  run 2: (simulator only, RESETTEST_SIM) the OSD's reset, asked of
//         sim/tb_soc.sv by a line in the log
//  then:  the watchdog (rtl/skinkmax_wdt.sv), on a core that has it (version
//         3). It's kept fed past the time it takes to go off, then stopped
//         for as long, and nothing may happen; then it's started and left,
//         and has to. The run after checks it says so, once. On the board
//         that takes two and a half minutes
// A run after a reset checks that the variable has its first value again
// (so the copy went back into RAM), that the device was reset, and that the
// clock kept counting through it.
#include <stdint.h>
#include "log.h"
#include "skinkmax.h"

#define RESET       ((volatile uint64_t *)0x10000010)
#define VERSION     (*(volatile uint64_t *)0x10006008 >> 56)
#define WDT_CSR0    ((volatile uint32_t *)0x10006100)
#define WDT_CSR1    ((volatile uint32_t *)0x10006104)
#define WDT_TBR     ((volatile uint32_t *)0x10006108)
#define WRS 8u
#define WDS 4u
#define EWDT1 2u
#define EWDT2 1u
#define RTC_TIME    ((volatile uint64_t *)0x10003000)
#define IN_IE       ((volatile uint64_t *)0x10005010)

// Outside the program and its stack (link.ld: 8M with the stack at the top)
#define KEPT        ((volatile uint64_t *)0x80900000)
#define KEPT_MAGIC  0x534B4D5852455354ull   // "SKMXREST"
#define K_MAGIC     0
#define K_RUNS      1
#define K_TIME      2

#ifdef RESETTEST_SIM
#define OSD_RUN  2
#define WDT_RUN  3
#define INTERVAL 14    // sim/tb_soc.sv's
#else
#define OSD_RUN  0     // none
#define WDT_RUN  2
#define INTERVAL 30
#endif

static int failures;
static volatile uint64_t marker = 0x5EED5EED;   // in the image's .data

// Read past the 16K data cache to push what's dirty out to the DDR3
static volatile uint64_t evict[64 * 1024 / 8];

static void check(const char *what, int ok)
{
	log_printf("  %s: %s\n", what, ok ? "right" : "WRONG");
	if (!ok) failures++;
}

static void flush(void)
{
	uint64_t sum = 0;
	for (unsigned i = 0; i < sizeof evict / sizeof evict[0]; i++)
		sum += evict[i];
	(void)sum;
	__asm__ volatile("fence" ::: "memory");
}

static void wait_clocks(uint64_t n)
{
	uint64_t end = skinkmax_mtime() + n;
	while (skinkmax_mtime() < end) {
	}
}

// Everything but the last step, which main waits on
static void watchdog(void)
{
	const uint64_t half = 1ull << (INTERVAL - 1);
	uint32_t t = *WDT_TBR;
	check("the watchdog's clock runs", *WDT_TBR != t);
	check("it's off, and says nothing of itself", *WDT_CSR0 == 0);

	*WDT_CSR0 = WRS | WDS | EWDT1;
	*WDT_CSR1 = EWDT2;
	check("on", (*WDT_CSR0 & (EWDT1 | EWDT2)) == (EWDT1 | EWDT2));
	for (int i = 0; i < 6; i++) {
		wait_clocks(half);
		*WDT_CSR0 = WDS | EWDT1;
	}
	check("fed for three intervals, it holds off", (*WDT_CSR0 & (WRS | WDS)) == 0);
	wait_clocks(half + half / 2 + half);
	check("unfed for one, it says so", (*WDT_CSR0 & WDS) != 0);

	*WDT_CSR0 = WDS;
	*WDT_CSR1 = 0;
	wait_clocks(5 * half);
	check("off for more than two, nothing", *WDT_CSR0 == 0);

	KEPT[K_TIME] = *RTC_TIME;
	flush();
	log_printf("  leaving the watchdog to it\n");
	*WDT_CSR0 = WRS | WDS | EWDT1;
	*WDT_CSR1 = EWDT2;
}

int main(void)
{
	uint64_t runs;
	const uint64_t last = VERSION >= 3 ? WDT_RUN + 1 : WDT_RUN;
	if (KEPT[K_MAGIC] != KEPT_MAGIC) {
		KEPT[K_MAGIC] = KEPT_MAGIC;
		runs = 1;
	} else
		runs = KEPT[K_RUNS] + 1;
	KEPT[K_RUNS] = runs;

	uint64_t now = *RTC_TIME;
	log_printf("Skink Max: starting again, run %u\n", (unsigned)runs);
	if (runs == 1) {
		check("the variable has its first value", marker == 0x5EED5EED);
	} else {
		check("the variable has its first value again: the copy went back", marker == 0x5EED5EED);
		check("the device was reset", *IN_IE == 0);
		check("the clock kept counting", now > KEPT[K_TIME]);
		log_printf("  %u us from the reset's request to this run\n",
			(unsigned)((now - KEPT[K_TIME]) / 1000));
		if (VERSION >= 3) {
			check(runs == WDT_RUN + 1 ? "the watchdog says it did it" : "the watchdog says it didn't",
			      *WDT_CSR0 == (runs == WDT_RUN + 1 ? WRS : 0));
			*WDT_CSR0 = WRS;
			check("and nothing once it's told", *WDT_CSR0 == 0);
		}
	}

	if (runs >= last || failures) {
		KEPT[K_MAGIC] = 0;   // the next load starts from run 1
		flush();
		log_printf("%d wrong\nDone.\n", failures);
		return 0;
	}

	marker = 0;
	*IN_IE = 3;
	KEPT[K_TIME] = *RTC_TIME;
	flush();
	if (runs == 1) {
		log_printf("  resetting through the register\n");
		*RESET = 0x7777;
	} else if (runs == OSD_RUN) {
		log_printf("  asking for the OSD's reset\n<RST>\n");
	} else {
		watchdog();
		wait_clocks(2ull << INTERVAL);
	}
	wait_clocks(skinkmax_timebase());
	log_printf("  no reset after 1 s: WRONG\n1 wrong\nDone.\n");
	return 0;
}
