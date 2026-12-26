---
title: "libskinkmax"
---

`libskinkmax` is a C library for games and other full-screen programs: the
console, keyboard, mouse, pads, screen, sound and timer, through Linux's
own interfaces. Most of Skink Max's games stand on it.

```
doas apk add libskinkmax-devel
```

Include `<libskinkmax.h>` and link with `-lskinkmax`. The header describes
every call. Calls that can fail return -1 and print the reason.

## A first program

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

It fills the screen with a moving pattern until Esc. The console comes
back by itself when the program exits or crashes.

## The console and input

| Call | What |
| ---- | ---- |
| `SM_ConsoleOpen()` | puts the console in graphics mode and its keyboard in raw mode |
| `SM_AtRestore(fn)` | runs `fn` as the console is put back |
| `SM_PollKeyboard(key)` | calls `key(code, pressed)` for each key since the last call, with Linux's keycodes |
| `SM_MouseOpen()`, `SM_PollMouse(&dx, &dy, &buttons, &wheel)` | the mouse, through libinput, at the speed and acceleration set in skinkmax-config |
| `SM_PadCount()`, `SM_PadOpen(i)`, `SM_PollPads()` | the pads, then `SM_PadAxis`, `SM_PadButton` and `SM_PadHat` read one |

A program linked to the library and started from somewhere other than a
console, such as SSH or a terminal on the desktop, moves to a free console.
One that should stay in its terminal defines `SM_KeepTerminal`:

```c
const int SM_KeepTerminal = 1;
```

## The screen

`SM_FbSetMode(width, height, bpp)` sets a mode of 8, 16 or 32 bits a pixel,
with two pages: see [Modes under Linux](/skinkmax-os/reference/video/#modes-under-linux).
Draw into the page `SM_FbBackPage` gives and show it with `SM_FbFlip`. In 8
bits, `SM_FbSetColors` sets the palette, and `SM_FbPresent(pixels, pitch)`
copies a whole frame and shows it.

## Sound

There are two ways to play sampled sound on the Sound Blaster. A program
uses one of them.

**Its own mix.** `SM_AudioOpen(rate, channels, period, periods, fill, user)`
calls `fill(user, buf, frames)` from a thread of its own each time it needs
16-bit samples. Take `SM_AudioLock` around changes to what `fill` reads.

**The library's mixer**, for a game with sound effects to play:

| Call | What |
| ---- | ---- |
| `SM_MixOpen(rate, voices)` | up to 64 voices |
| `SM_SoundNew(samples, frames, bits, rate)` | a mono sound, 8-bit unsigned or 16-bit signed, copied |
| `SM_MixPlay(voice, sound, pitch, left, right)` | plays it. Pitch 0x10000 is as it is and 0x20000 an octave up; volumes are 0 to 256 |
| `SM_MixVolume`, `SM_MixStop`, `SM_MixPlaying` | a voice's volumes, stopping it, and whether it's still going |

Open either at the sounds' own rate, from 4,000 to 48,000 Hz. The card
plays every one of them, and a sound at that rate and pitch 0x10000 is
mixed as it is, which costs the CPU least.

For the OPL3 and the GUS, see [the OPL3](/skinkmax-os/reference/opl3/)
and [the GUS](/skinkmax-os/reference/gus/).

## The timer

`SM_TimerStart(tick, ns)` calls `tick` every `ns` nanoseconds from a thread
of its own, as a DOS game's timer interrupt did. `SM_PIT_NS(divisor)` is
the period for a divisor of the PC's timer chip.

## Programs written for SDL

`libskinkmax-sdl` has SDL 2's and SDL 3's calls for keys, the mouse, pads,
events, sound and files, on libskinkmax. It has no video: a port brings its
own `SDL_video.h`, with the window, renderer and surfaces drawn its own
way.

```
doas apk add libskinkmax-sdl-devel
```

Get the flags from `pkg-config skinkmax-sdl2` or `skinkmax-sdl3`.

## Text screens

`libskinkmax-txt` is the screen, keyboard, mouse and pads of
textscreen, the text-mode interface library from Chocolate Doom: what
its `txt_sdl.c` does with SDL, on libskinkmax. It's for programs that
carry their own copy of textscreen, as Chocolate Doom, its setup and
Raptor do, for their setup screens and their text screens at quitting.

```
doas apk add libskinkmax-txt-devel
```

Include `<skinkmax-txt.h>` and get the flags from
`pkg-config skinkmax-txt`. The screen is 80×25 cells of code page 437,
drawn with textscreen's 8×16 font in the framebuffer's 640×400 mode, which
the core shows at 70 Hz, as a VGA showed its text mode.

The calls of textscreen's `txt_main.h` that every copy of `txt_sdl.c`
has the same are the library's, under their own names (`TXT_SetColor`,
`TXT_UpdateScreen` and the rest). The four that copies change stay the
program's, each calling the library's for the work:

| The program's | Calls |
| ------------- | ----- |
| `TXT_Init`, `TXT_Shutdown` | `SMT_Init(colors)`, with the 16 colours or NULL for textscreen's own; `SMT_Shutdown()` |
| `TXT_GetChar` | `SMT_GetChar()`: textscreen's keys, the mouse's buttons from 256, text past ASCII from 512; -1 for none |
| `TXT_Sleep` | `SMT_Sleep(timeout, fds, nfds)`, waking for keys, the mouse or the pads' descriptors |

`SMT_Suspend()` gives the console back for another program, as a setup
does when it starts its game, and `SMT_Resume()` takes it again.
`SMT_PollPads(event, user)` reports each pad's buttons and axes as SDL's
game controller events would, for a setup to bind them.
