# Packages

Skink Max's packages are built with Chimera Linux's own build system,
[cports](https://github.com/chimera-linux/cports), from a fork of it:
[skinkmax-cports](https://github.com/bleach86/skinkmax-cports), branch
`skinkmax`. Each package is a template, `template.py`, in the fork's
`main/` or `user/` folder, written as any cports template is.

| Folder | Holds                                                                  |
| ------ | ---------------------------------------------------------------------- |
| `main` | Skink Max's builds of packages Chimera also has: `bash`, `opendoas`    |
| `user` | packages only Skink Max has: the kernel, its base, the games and more |

## How a change gets to the machine

Pushing to the `skinkmax` branch is the whole release:

1. GitHub Actions (`.github/workflows/skinkmax.yml`) lints the templates,
   then builds every package whose template differs from Chimera's
   `master` and isn't already published at the same version.
2. It signs them with Skink Max's key, removes the versions they replace,
   and rebuilds the repository's index.
3. It publishes the result to
   [skinkmax-packages](https://github.com/bleach86/skinkmax-packages),
   which GitHub Pages serves at `https://bleach86.github.io/skinkmax-packages`.
4. On Skink Max, `apk update` and `apk upgrade` take it.

So a change to a package is: edit its template, raise its `pkgrel` (or
`pkgver` for a new upstream version), push. A pull request is built too,
without signing or publishing.

The workflow needs two secrets in skinkmax-cports:

| Secret                 | What it is                                                 |
| ---------------------- | ---------------------------------------------------------- |
| `SKINKMAX_SIGNING_KEY` | the private half of `skinkmax-packages.rsa.pub`             |
| `PAGES_DEPLOY_KEY`     | an SSH key with write access to skinkmax-packages (a deploy key) |

## Building one on a PC

For trying a template before pushing it. Set up cports as its own
documentation says, then, in the fork:

```
./cbuild binary-bootstrap
./cbuild -a riscv64 pkg user/tcc
```

The package lands in `packages/user/riscv64`. cbuild builds for RISC-V on
an x86-64 PC as a cross compile.

Two things cports' linter checks that are easy to trip on: `pkgdesc` with
no brackets, and a comment just before `options` saying why, when it turns
`check` off. `ruff format` the template before building.
