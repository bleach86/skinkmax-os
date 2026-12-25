---
title: "Commander Keen 6"
game:
  developer: "id Software"
  publisher: "FormGen"
  released: "December 1991, for MS-DOS"
  packages: ["keen6"]
  commands: ["keen6"]
  port:
    name: "Omnispeak"
    url: "https://github.com/sulix/omnispeak"
    licence: "GPL-2.0 or later"
  comesWith: "nothing: it needs your own game files"
  screenshot: "../../../../assets/games/keen-6.png"
  screenshotAlt: "Commander Keen 6 on Skink Max: a Bloog coming down the slope at Keen"
---

```
doas apk add keen6
```

Commander Keen in Aliens Ate My Baby Sitter! Copy its `GAMEMAPS.CK6`,
`EGAGRAPH.CK6` and `AUDIO.CK6` into `~/.local/share/games/keen6`. They
must be the EGA version 1.4 or 1.5, which isn't in GOG's and Steam's
Commander Keen Complete Pack; other versions crash.

It asks the original's copy-protection question as a game starts;
`keen6 /NOCOPY` skips it.

Its keys, pad, sound and settings are those of
[Commander Keen 4 and 5](/skinkmax-os/using/games/keen-galaxy/), in
`~/.local/share/omnispeak`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Commander_Keen_in_Aliens_Ate_My_Babysitter).
