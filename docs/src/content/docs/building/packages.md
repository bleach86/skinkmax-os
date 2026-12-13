---
title: "Packages"
---

Skink Max's packages are built with Chimera Linux's build system,
[cports](https://github.com/chimera-linux/cports), from Skink Max's fork
of it, [skinkmax-cports](https://github.com/bleach86/skinkmax-cports),
branch `skinkmax`. Each package is a `template.py` in the fork's `main/`
or `user/` folder, written as any cports template is: see cports'
`Packaging.md`.

| Folder  | Holds |
| ------- | ----- |
| `main/` | Chimera's packages, and Skink Max's own builds of two of them: `bash` and `opendoas` |
| `user/` | Chimera's user packages, and Skink Max's own: the kernel, OpenSBI, `base-skinkmax`, `skinkmax-config`, the games and the rest |

## Changing a package

1. Edit its template, and raise `pkgrel` (or set `pkgver` for a new
   upstream version, with `pkgrel = 0`).
2. Try it on your PC (below).
3. Push to `skinkmax`.

The push is the release. The **skinkmax** workflow
(`.github/workflows/skinkmax.yml`) builds every package whose template
differs from Chimera's and isn't already published at that version, signs
them, and publishes the repository to
[skinkmax-packages](https://github.com/bleach86/skinkmax-packages), served
at `https://bleach86.github.io/skinkmax-packages`. Machines get it with
`apk update` and `apk upgrade`.

A pull request is built too, but not signed or published.

The workflow needs two secrets in skinkmax-cports:

| Secret                 | What it is |
| ---------------------- | ---------- |
| `SKINKMAX_SIGNING_KEY` | the private key matching `skinkmax-packages.rsa.pub` |
| `PAGES_DEPLOY_KEY`     | an SSH deploy key with write access to skinkmax-packages |

## Building one on a PC

Set up cports as its own documentation says, then in the fork:

```
./cbuild binary-bootstrap
./cbuild -a riscv64 pkg user/tcc
```

cbuild cross-compiles for RISC-V on an x86-64 PC. The package lands in
`packages/user/riscv64`, signed with your own key.

Before pushing, `ruff format` the template and run `./cbuild lint
user/name`. The linter wants `pkgdesc` without brackets, and a comment
just before `options` saying why when it turns `check` off.

## Trying it on Skink Max

Copy the `.apk` to Skink Max and install the file:

```
doas apk add --allow-untrusted ./tcc-0.9.28-r0.apk
```

`--allow-untrusted` is needed because it's signed with your key, not
Skink Max's. The next `apk upgrade` after the real package is published
replaces it.
