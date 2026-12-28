---
title: "libskinkmax"
---

`libskinkmax` is a C library for games and other full-screen programs. It
gives the console, keyboard, mouse, pads, screen, sound and timer, through
Linux's own interfaces. Most of Skink Max's games use it.

This page lists its calls by area, and the two libraries built on it.

## Installing it

```sh
doas apk add libskinkmax-devel
```

| | |
| --- | --- |
| Header | `<libskinkmax.h>`. It describes every call |
| Link with | `-lskinkmax` |
| Errors | calls that can fail return -1 and print the reason |

## A first program

This fills the screen with a moving pattern until <kbd>Esc</kbd>.

```c
#include <libskinkmax.h>
#include <linux/input-event-codes.h>

static int done;

static void key(int code, int pressed)
{
	if (pressed && code == KEY_ESC)
		done = 1;
}

int main(void)
{
	if (SM_ConsoleOpen() < 0 || SM_FbSetMode(320, 200, 32) < 0)
		return 1;
	for (int t = 0; !done; t++) {
		int pitch;
		unsigned char *page = SM_FbBackPage(&pitch);

		for (int y = 0; y < 200; y++) {
			unsigned *row = (unsigned *)(page + y * pitch);
			for (int x = 0; x < 320; x++)
				row[x] = ((x + t) & 255) << 16 | y;
		}
		SM_FbFlip();
		SM_PollKeyboard(key);
	}
	return 0;
}
```

The console comes back by itself when the program exits or crashes.

## The console and input

| Call | What it does |
| ---- | ---- |
| `SM_ConsoleOpen()` | puts the console in graphics mode and its keyboard in raw mode |
| `SM_AtRestore(fn)` | runs `fn` as the console is put back |
| `SM_PollKeyboard(key)` | calls `key(code, pressed)` for each key since the last call, with Linux's keycodes |
| `SM_MouseOpen()`, `SM_PollMouse(&dx, &dy, &buttons, &wheel)` | the mouse, through libinput, at the speed and acceleration set in skinkmax-config |
| `SM_PadCount()`, `SM_PadOpen(i)`, `SM_PollPads()` | the pads. Then `SM_PadAxis`, `SM_PadButton` and `SM_PadHat` read one |

### Started from a terminal

A program linked to the library and started from somewhere other than a
console moves to a free console. That includes SSH and a terminal on the
desktop.

A program that should stay in its terminal defines `SM_KeepTerminal`:

```c
const int SM_KeepTerminal = 1;
```

## The screen

| Call | What it does |
| --- | --- |
| `SM_FbSetMode(width, height, bpp)` | sets a mode of 8, 16 or 32 bits a pixel, with two pages. See [Modes under Linux](/skinkmax-os/reference/video/#modes-under-linux) |
| `SM_FbBackPage(&pitch)` | the page to draw into |
| `SM_FbFlip()` | shows that page |
| `SM_FbSetColors` | in 8 bits: sets the palette |
| `SM_FbCopy(pixels, pitch)` | copies a whole frame, in the mode's own format, to the page to draw into. It reads up to 8 bytes past the last row |
| `SM_FbPresent(pixels, pitch)` | the same, and shows it |

## Sound

There are two ways to play sampled sound on the Sound Blaster. A program
uses one of them.

### Its own mix

`SM_AudioOpen(rate, channels, period, periods, fill, user)` calls
`fill(user, buf, frames)` from a thread of its own, each time it needs
16-bit samples.

Take `SM_AudioLock` around changes to what `fill` reads.

### The library's mixer

For a game with sound effects to play.

| Call | What it does |
| ---- | ---- |
| `SM_MixOpen(rate, voices)` | opens the mixer, with up to 64 voices |
| `SM_SoundNew(samples, frames, bits, rate)` | makes a mono sound, 8-bit unsigned or 16-bit signed. The samples are copied |
| `SM_MixPlay(voice, sound, pitch, left, right)` | plays it. Pitch 0x10000 is as it is, and 0x20000 an octave up. Volumes are 0 to 256 |
| `SM_MixVolume` | sets a voice's volumes |
| `SM_MixStop` | stops a voice |
| `SM_MixPlaying` | whether a voice is still going |

### The rate

Open either one at the sounds' own rate, from 4,000 to 48,000 Hz. The card
plays every one of them. A sound at that rate and pitch 0x10000 is mixed
as it is, which costs the CPU least.

For the OPL3 and the GUS, see [the OPL3](/skinkmax-os/reference/opl3/)
and [the GUS](/skinkmax-os/reference/gus/).

## The timer

| Call | What it does |
| --- | --- |
| `SM_TimerStart(tick, ns)` | calls `tick` every `ns` nanoseconds from a thread of its own, as a DOS game's timer interrupt did |
| `SM_PIT_NS(divisor)` | the period for a divisor of the PC's timer chip |

## Programs written for SDL

`libskinkmax-sdl` has SDL 2's and SDL 3's calls for keys, the mouse, pads,
events, sound and files, on libskinkmax.

It has no video. A port brings its own `SDL_video.h`, with the window,
renderer and surfaces drawn its own way.

```sh
doas apk add libskinkmax-sdl-devel
```

Get the flags from `pkg-config skinkmax-sdl2` or `skinkmax-sdl3`.

## Text screens

`libskinkmax-txt` is the screen, keyboard, mouse and pads of textscreen,
the text-mode interface library from Chocolate Doom. It does what
textscreen's `txt_sdl.c` does with SDL, on libskinkmax.

It's for programs that carry their own copy of textscreen, as Chocolate
Doom, its setup and Raptor do. They use it for their setup screens and
their text screens at quitting.

```sh
doas apk add libskinkmax-txt-devel
```

| | |
| --- | --- |
| Header | `<skinkmax-txt.h>` |
| Flags | `pkg-config skinkmax-txt` |
| The screen | 80×25 cells of code page 437, drawn with textscreen's 8×16 font in the framebuffer's 640×400 mode. The core shows it at 70 Hz, as a VGA showed its text mode |

### Which calls are whose

The calls of textscreen's `txt_main.h` that are the same in every copy of
`txt_sdl.c` are the library's, under their own names: `TXT_SetColor`,
`TXT_UpdateScreen` and the rest.

The four that copies change stay the program's. Each calls the library's
for the work:

| The program's | Calls |
| ------------- | ----- |
| `TXT_Init`, `TXT_Shutdown` | `SMT_Init(colors)`, with the 16 colours, or NULL for textscreen's own. `SMT_Shutdown()` |
| `TXT_GetChar` | `SMT_GetChar()`: textscreen's keys, the mouse's buttons from 256, text past ASCII from 512. -1 for none |
| `TXT_Sleep` | `SMT_Sleep(timeout, fds, nfds)`, waking for keys, the mouse or the pads' descriptors |

### Other calls

| Call | What it does |
| --- | --- |
| `SMT_Suspend()` | gives the console back for another program, as a setup does when it starts its game |
| `SMT_Resume()` | takes the console again |
| `SMT_PollPads(event, user)` | reports each pad's buttons and axes as SDL's game controller events would, for a setup to bind them |
