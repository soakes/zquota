# zquota website

This folder is the source of the zquota documentation site,
<https://soakes.github.io/zquota/>, built with Astro and Starlight. The pages are
Markdown and MDX in `src/content/docs`, and some of them use components that only
render on the site, so read the docs there rather than here. The files in the
repository's [`docs/`](../docs/) folder are pointers to the site.

The components and styles use the `ns-` prefix and don't name zquota. What's
particular to zquota, such as its name, description, links and footer columns, is in `src/lib/site.ts`.
The sidebar groups, their colours and icons, and which header tab shows which group
are defined in `src/lib/sections.ts` and matched to the sidebar in
`astro.config.mjs` by label. The palette at the top of `src/styles/theme.css` comes
from the README generator's colours.

## Working on it

Run these from the repository root:

```bash
make website-install   # npm ci, from package-lock.json
make website-dev       # local server with live reload
make website-build     # production build into website/dist/
make website-check     # every page, the search index, icons, share card and internal links
make website-test      # theme, header, tabs, version menu and an archived line in headless Chrome
make website-capture   # desktop and phone screenshots in both themes into website/.captures/
```

`make website-check` reads `website/dist`, so it always runs after the build. `make
website-test` builds its own copies into `website/.test/`. You need a Node release at
least as new as `engines` in `package.json`, which is Astro's minimum.

The output on the home page and in the guides is what zquota printed for a sample
response, so keep it in step with the code when an output format changes. The CLI
reference is checked by `tests/test_docs.py`, which fails when a flag is added to
or removed from `build_parser()` without updating `reference/cli.mdx`.

## Versioned docs

Only the latest release line's pages live here. Docs for older lines stay online
under `/zquota/vX.Y/`, built from git, so never copy pages into per-version folders.
Keep page links root-relative (`/zquota/...`) so archived builds can rewrite them.

## Beside the APT repository

The site shares its Pages root with the signed APT repository, so it mustn't break
the `dists/`, `pool/` or key download paths. Link to those files with absolute URLs:
they aren't part of the build, and `make website-check` only follows links into it.
