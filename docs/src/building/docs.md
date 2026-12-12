# This site

These pages are in skinkmax-os's `docs/` folder, as Markdown, built into a
site by [mdBook](https://rust-lang.github.io/mdBook/).

| Path               | What it is                              |
| ------------------ | --------------------------------------- |
| `docs/book.toml`   | the site's settings                     |
| `docs/src/SUMMARY.md` | the contents: every page is listed here |
| `docs/src/`        | the pages                               |

To see it while writing:

```
cargo install mdbook
cd docs
mdbook serve
```

and open `http://localhost:3000`. `mdbook build` writes the site to
`docs/book/`.

A push that changes `docs/` builds the site and publishes it on GitHub
Pages (`.github/workflows/docs.yml`).
