# Repository Guidelines

## Project Structure & Module Organization

`zquota` is a small Python CLI for displaying Z.ai quota usage and exact reset
windows.

- Keep the runtime CLI in `zquota.py`.
- Keep unit tests in `tests/` and prefer stdlib `unittest` unless the project
  deliberately adopts another test runner.
- Keep user-facing docs in the docs site (`website/`) and `README.md`. The files
  in `docs/` are pointers kept so old links still land somewhere; don't add
  guides there.
- Keep Debian packaging metadata in `debian/`.
- Keep release helper scripts in `scripts/`.
- Keep the README hero generator in `scripts/readme/`. `make readme-hero` generates
  `assets/zquota-readme-hero.svg`, the social cards (`website/public/og-image.*`
  and `assets/zquota-social-card.png`) and the docs site's mark and icons
  (`website/src/assets/mark.svg`, and `favicon.svg`, `favicon.ico` and
  `apple-touch-icon.png` in `website/public`); edit the script, not the generated
  files. If you change the headline's words, measure them again with
  `uv run scripts/readme/measure_headline.py` and update `ADVANCE`.
  `make readme-hero` needs `uv` and Chrome or Chromium. GitHub has no API for
  social previews, so `assets/zquota-social-card.png` is uploaded by hand in the
  repository settings.
- Keep GitHub Actions, labels, Dependabot, and release-drafter metadata under
  `.github/`.
- Treat `website/` as a first-party release surface, not a throwaway demo. It
  is the zquota documentation, built with Astro and Starlight, and the front of
  the signed APT repository, which shares its Pages root. The pages are Markdown
  and MDX in `website/src/content/docs`.
- Each sidebar group has its own colour and icon, and each header tab owns some
  of the groups and shows only those in its sidebar. Both are in
  `website/src/lib/sections.ts`, matched to the sidebar in
  `website/astro.config.mjs` by label, so adding or renaming a group means
  updating `sections` and `tabs` there.
- The site's components and styles are shared with the other netspeedy docs
  sites, so their classes, custom properties and elements use the neutral `ns-`
  prefix and they don't name zquota. s3ctl's site is the standard, so carry
  design changes over from there rather than diverging. What's particular to
  zquota (its name, description, links, footer columns and the home page's
  directory line) lives in `website/src/lib/site.ts`, and the pages written for
  it are `HomeTop.astro`, `InstallTabs.astro` and `src/pages/404.astro`,
  alongside the content, `astro.config.mjs`, `src/lib/sections.ts` and the
  palette and mark colours in `theme.css`. Keep it that way, so a change to a
  shared file can be copied between the sites as it is.
- The docs are versioned by release line. Only the latest line lives in
  `website/src/content/docs`; never copy pages into per-version folders. When a
  new minor ships, the release workflow rebuilds the outgoing line from git with
  `SITE_ARCHIVE=vX.Y`, which serves it under `/zquota/vX.Y/`, and both Pages
  workflows publish it beside the latest. Keep page links root-relative
  (`/zquota/...`): archived builds rewrite them into their own line. Links to the APT files (`dists/`, `pool/`, the
  keyring and its fingerprint) are absolute URLs, because they're published
  beside the build rather than in it.
- Keep the website under `website/`, not under `.github/`: Dependabot stopped
  being able to open npm pull requests for manifests under `.github/` in June
  2026 (its create-PR call is rejected as "invalid or unauthorized changes").
- Keep root-level files for build, packaging, license, editor, and repository
  metadata only.
- Do not add GitLab-specific CI, release, or repository metadata to this GitHub
  repository.
- Retired files should be removed rather than kept as dead alternatives.

## Build, Test, and Development Commands

- Format Python code:
  ```bash
  make fmt
  ```
- Check formatting without rewriting files:
  ```bash
  make fmt-check
  ```
- Run static validation:
  ```bash
  make lint
  ```
- Run unit tests and bytecode compilation:
  ```bash
  make test
  ```
- Smoke test the CLI:
  ```bash
  make smoke
  ```
- Build package artifacts when the local environment has `build` installed:
  ```bash
  make build
  ```
- Check version metadata alignment:
  ```bash
  make version-check
  ```
- Build the docs site, then validate the built output (pages, search index,
  icons, share card and every internal link). The check reads `website/dist`,
  so it always runs after the build. The build always starts with a fresh
  content cache (`astro build --force`), because Astro doesn't notice edits to
  the Markdown plugins in `website/src/lib`:
  ```bash
  make website-install
  make website-build
  make website-check
  ```
- When `make website-check` says the svgo override can go or holds svgo back,
  remove or update it in the same pull request as the svgo bump, usually
  Dependabot's, with a freshly written `website/package-lock.json`. Never
  remove it on its own while svgo still wants the old css-what major, which
  would bring the unpatched css-what back.
- Drive the site in headless Chrome: the theme controls, the header and its
  tabs, the version menu and an archived line. It builds its own latest and
  archived copies under `website/.test/`, so it needs no release metadata:
  ```bash
  make website-test
  ```
- Screenshot the built site in both themes at desktop and phone widths. The
  first run downloads the Chrome build Puppeteer pins:
  ```bash
  make website-capture
  ```
- Serve the site with live reload while editing pages with `make website-dev`.
  When Astro detects an agent it starts the server in the background and
  returns, so stop it afterwards with `cd website && npx astro dev stop`.
  Search only works in a build, because Pagefind indexes the finished pages.
  `website/README.md` summarises the folder and its targets for contributors;
  keep it in step when either changes.
- Build the Debian package when a Debian build environment is available:
  ```bash
  make package
  ```
- Syntax-check release helper scripts after editing them:
  ```bash
  bash -n scripts/*.sh
  ```

## Coding Style & Naming Conventions

- Python 3.12+ is the minimum supported runtime.
- Runtime code must remain stdlib-only. Development dependencies belong in the
  `dev` optional dependency group in `pyproject.toml`.
- Keep `zquota.py` readable as a single-file CLI: helpers, API parsing, output
  formatters, argument parsing, and entrypoint logic should stay clearly
  separated.
- Keep `main()` thin. Put validation, fetch, render, and loop behavior in
  focused helpers.
- Use type annotations on function signatures.
- Keep production functions documented with docstrings.
- Prefer structured JSON handling over ad hoc string parsing.
- Keep output fields stable unless the change is intentional and documented.
- Avoid broad refactors when a targeted fix is enough.
- Follow `.editorconfig`: Python uses 4 spaces, Markdown/YAML/JSON use 2
  spaces, and Makefiles use tabs.

## CLI Behavior Rules

- The default output is the human-readable quota view.
- Format flags are mutually exclusive: default, `--compact`, `--json`,
  `--jsonl`, and `--raw`.
- Keep exact reset visibility central to the tool. JSON-style outputs should
  preserve script-friendly reset fields such as `resets_at_utc` and
  `reset_epoch_ms`.
- Keep threshold behavior distinct: runtime errors exit `1`, and threshold
  breaches exit `2`.
- Do not make live API calls in tests. Mock `fetch_json()` or test parsing and
  formatting helpers directly.

## Versioning, Release, and Packaging Rules

- The default branch is `main`.
- Stable release tags use `v<major>.<minor>.<patch>`.
- Release candidate tags use `v<major>.<minor>.<patch>-rc.<n>`.
- Keep `VERSION` in `zquota.py` and `project.version` in `pyproject.toml`
  aligned with the stable target version in `debian/changelog`.
- Stable release tags must match the committed source version. RC tags are
  allowed to share the same committed source version as their stable target
  because promotion points the stable tag at the same commit.
- Release-note categories and version bump behavior are shared between
  `.github/release-drafter.yml` and `scripts/next-release.sh`; update them
  together.
- `feat:` bumps the minor version; `fix:`, `perf:`, `revert:`, `build:`,
  `deps:`, `packaging:` and `release:` bump the patch; a `!` after the type or a
  `BREAKING CHANGE:` footer bumps the major. `docs:`, `ci:`, `chore:`, `test:`
  and `refactor:` don't cut a release.
- Dependabot prefixes its pip updates `deps:`, its GitHub Actions updates `ci:`
  and the docs site's npm updates `chore:`, so a site dependency bump doesn't
  cut a release.
- Automated Release Candidate runs when Build and Validate passes on a push to
  `main`. If the source versions don't match the next stable tag, it commits the
  update (`scripts/update-release-metadata.sh`) and stops; validation of that
  commit starts it again, and then it tags `vX.Y.Z-rc.N`. Release Assets
  publishes the candidate as a prerelease.
- Once the candidate's assets are published, the same run asks
  `scripts/automated-only.sh` whether every release-bearing commit since the
  last stable tag came from Dependabot, Renovate, `github-actions[bot]` or
  netspeedybot. A commit counts only when GitHub signed it as well as named it:
  the author email is one the script lists, GitHub's commits API reports the
  commit verified, and GitHub's `web-flow` committed it, as on a squash merge.
  Anyone who can push can type a bot's email into a commit, so the email alone
  proves nothing. The script asks GitHub through `gh`, so its step needs
  `GH_TOKEN`, and a commit it gets no answer about counts as a person's. It's
  byte-identical to the copies in the other netspeedy release repositories;
  change them together. If every commit counts, it tags the same commit stable
  and waits for the stable Release Assets and Publish Signed Debian Repository
  runs. Otherwise the candidate waits for a manual run of Promote Release
  Candidate with its tag, which is also how to finish an automated run that
  failed before the stable tag was pushed.
- The metadata commit goes to `main` through GitHub's `createCommitOnBranch`
  (`scripts/github-commit.sh`), so GitHub signs it; don't `git push` a commit to
  `main` from a workflow.
- Pull requests are squash-merged only. Merge commits and rebase merges are
  off in the repository settings, because both keep each commit's own author,
  which would let a commit naming Dependabot reach `main`.
- `RELEASE_AUTOMATION_TOKEN` (contents and workflows write) makes the metadata
  commits and pushes the release tags, because a commit or tag made with
  `GITHUB_TOKEN` doesn't start the workflows that follow; metadata commits and
  stable tags fail without it. Publish Homebrew Formula uses it to push to the tap. The
  `release` Environment holds it, and only `main` and `v*` tags can use it.
- The APT signing key is `APT_SIGNING_KEY` in the `apt-repository`
  Environment, which also admits only `main` and `v*` tags. It's
  `221B6A1CBFEDBA7729642447FAFE8883296F2D29`, which Publish Signed Debian
  Repository pins by fingerprint and refuses to sign without. Each job that
  names either Environment first checks for `RELEASE_ENV_PROBE`, which only the
  Environments hold.
- Until 31 March 2027 Publish Signed Debian Repository also signs `Release` and
  `InRelease` with the old key, `DDD921F2DC584A5BD4218FD96946EE31E1313662`, from
  the `APT_GPG_PRIVATE_KEY` and `APT_GPG_PASSPHRASE` repository secrets,
  publishes both keys in the keyring and checks that each signature verifies on
  its own, so machines that only trust the old key keep updating. The repository
  is only re-signed when that workflow runs, so a change to its signing reaches
  users with the next stable release or a dispatch with the current stable tag
  as `release_ref`. After 31 March 2027, merge the `ci/drop-old-apt-key`
  branch's pull request, dispatch the workflow the same way, and delete the
  `APT_GPG_PRIVATE_KEY`, `APT_GPG_PASSPHRASE` and `APT_GPG_KEY_ID` repository
  secrets.
- The release automation publishes a source archive, Debian package, Debian
  source package files, `sha256sums.txt`, a signed stable APT repository on
  GitHub Pages, and an updated Homebrew formula to the shared netspeedy tap,
  `netspeedy/homebrew-tap`.
- Keep APT keyring filenames under the `zquota-archive-keyring.*` pattern.
- The Homebrew formula is written by `.github/workflows/publish-homebrew-formula.yml`,
  which fills in the release tarball's URL and SHA256 and pushes it to
  `Formula/zquota.rb` in `netspeedy/homebrew-tap`. Change the formula there; the
  tap's copy is overwritten on each stable release.
- The site and the signed APT repository share the Pages root, so every deploy
  publishes both. Publish Signed Debian Repository deploys on a stable tag and
  then dispatches Deploy Pages Site, which also runs on every push to `main`,
  after a new docs archive and on dispatch, and rebuilds the site on top of the
  last published APT snapshot (the `pages-snapshot` branch).
- Both Pages workflows first download every docs archive
  (`scripts/download-docs-archives.sh`), then build the latest line with a JSON
  file in `SITE_METADATA_FILE` holding the stable release's tag, the archive
  key's fingerprint and the archived lines (`docs_versions`), and publish that
  file as `website-metadata.json`. The build lists the lines in the root's
  `versions.json`, which archived lines read when they load so their menus
  include newer lines. The archives are copied into the build before `make
  website-check`, so the check follows the version menu into them. Publish
  Signed Debian Repository takes the tag and fingerprint from the tag and key it
  signs with, Deploy Pages Site from the restored snapshot; local and pull
  request builds have no file, so they show the newest local tag and leave the
  fingerprint out.
- CI builds the site on the newest Node 22 (`check-latest` in setup-node),
  because a runner's cached Node can be older than the `engines` minimum in
  `website/package.json`.
- The first stable release of a new line (`vX.Y.0`) archives the outgoing
  line's docs. Release Assets finds the last commit before the new line with
  `scripts/docs-archive-commit.sh` (the same `feat:` and breaking-change rules
  as `next-release.sh`), builds it with `SITE_ARCHIVE` set to the old line,
  attaches it to that line's last release as `zquota-docs-vX.Y.tar.gz` and
  dispatches Deploy Pages Site. Lines whose last commit predates the Starlight
  site are skipped. v0.1 gets the first archive, when v0.2.0 ships.
- A failed archive doesn't fail the release: the job warns and the line stays
  unpublished. To build one by hand, check out the commit the script prints,
  build it with the line set, upload it and redeploy. Without
  `SITE_METADATA_FILE` the pages leave out the APT fingerprint; the docs-archive
  job in `.github/workflows/release-assets.yml` shows how to write it.
  ```bash
  git checkout "$(bash scripts/docs-archive-commit.sh v0.1.4 v0.2.0)"
  SITE_ARCHIVE=v0.1 make website-build
  SITE_ARCHIVE=v0.1 make website-check
  tar -C website/dist -czf zquota-docs-v0.1.tar.gz .
  gh release upload v0.1.4 zquota-docs-v0.1.tar.gz --clobber
  gh workflow run deploy-pages-site.yml
  ```
- Keep `Makefile` as the contributor-facing source of truth for common local
  validation commands.

## Documentation Sync

- When CLI flags, output formats or fields, exit codes, environment variables,
  error messages or installation behavior change, update the matching site pages
  in `website/src/content/docs` in the same change, and `README.md` and the man
  page (`debian/zquota.1`) where they cover the same thing.
  `test_cli_reference_covers_every_flag` in `tests/test_docs.py` fails when a
  flag is added or removed without updating
  `website/src/content/docs/reference/cli.mdx`.
- The sample output on the site's home page and in the guides is real zquota
  output for a sample response in the shape `tests/test_zquota.py` uses. When an
  output format changes, save such a response as JSON, run zquota against it
  with `--api-url file:///path/to/response.json` (no network needed) and paste
  what it prints, rather than editing the samples by hand.
- Update the release and publishing notes under Versioning, Release, and
  Packaging Rules when release workflows, tag rules, published artifacts or the
  workflows that publish the site change.
- Update the site's Installation page when installation, artifact, or APT
  repository behavior changes.
- Update `website/README.md` when the `make website-*` targets or the site's
  build inputs change.
- Keep examples realistic, copyable, and free of real secrets.
- Public docs should not reference private machine paths or internal-only
  repository locations.

## GitHub Actions & Public Repo Security

- Workflows that commit or tag do so as `netspeedybot`
  (`45371234+netspeedybot@users.noreply.github.com`), never as
  `github-actions[bot]`. `automated-only.sh` trusts that email, so nobody
  commits or opens pull requests as netspeedybot by hand.
- Treat this as a public repository. Workflow changes are security-sensitive.
- Keep workflow permissions least-privilege.
- Pull request workflows should validate code, not publish artifacts.
- The jobs that build in a `debian:trixie` container pull it through
  `DOCKER_HUB_MIRROR` (mirror.gcr.io, in each workflow's `env`), because Docker
  Hub refuses GitHub's runners often enough to break CI. Their "Use the Docker
  Hub mirror" step, before the first `docker run`, points dockerd at the mirror
  and logs out of Docker Hub; anything the mirror can't serve still comes from
  Docker Hub, and an empty `DOCKER_HUB_MIRROR` turns the step off. A new job
  that pulls from Docker Hub gets the same step, copied as it is.
- Publishing should stay limited to trusted `v*` and `v*-rc.*` tags or explicit
  recovery dispatches.
- Automation auto-merge may approve and merge only trusted automation authors:
  Dependabot and GitHub automation bot accounts explicitly listed in
  `.github/workflows/automation-auto-merge.yml`, and only once Build and
  Validate has passed for the pull request's current head commit. A squash
  makes a person's commit on a bot's branch the bot's, so it also runs
  `automated-only.sh --commit` on every commit the pull request adds over
  `main` (`scripts/automated-pr.sh`), and skips the pull request for a person
  if any fails, naming the commit in the log and job summary.
  Anything else that needs a person (a pull request whose newest validation
  run for its head failed, timed out or was cancelled, with none passing or
  still going; a check that can't run because GitHub doesn't list or serve
  the commits or gives no verdict on one; a merge or approval GitHub refuses;
  or a run that fails) goes in the issue "The merge
  sweep needs attention", which the run's last step opens or adds to
  (`scripts/automated-pr-issue.sh`) and which closes itself once every pull
  request it names has merged, been closed or gone through a run cleanly.
- The sweep's weekly run (Sundays at 02:00 UTC) and manual dispatches also
  bring Dependabot pull requests that have fallen behind `main` up to date,
  after the merges are done. `scripts/refresh-stale.sh` finds them and
  `scripts/refresh-from-main.sh` merges `main` into each through GitHub's merge
  API with `AUTOMATION_AUTOMERGE_TOKEN`, so Build and Validate runs on it again
  and the sweep that follows can merge it. Dependabot rebases by itself only
  when an update conflicts, so a pull request that failed against an older
  `main` would otherwise stay red. GitHub signs the merge as netspeedybot's,
  which the per-commit check accepts, and `[dependabot skip]` in its message
  keeps Dependabot managing the branch. Both scripts are byte-identical to
  cctx's and access's copies.
- Never broaden auto-approval to general contributor pull requests.
- Release and publish tags must point to commits already contained in `main`;
  keep that verification in place.
- Stable APT publishing must remain limited to stable `v<major>.<minor>.<patch>`
  tags. Do not publish prerelease tags to the stable APT repository.
- Do not broaden token permissions, expose secrets to pull requests, or add
  publish jobs without documenting the operational need.

## Commit & Pull Request Guidelines

- Do not create commits unless the user explicitly asks for one.
- Keep changes focused by concern: runtime behavior, tests, docs, and release
  automation should be easy to review.
- Use conventional commit subjects for release-bearing work:
  `feat:`, `fix:`, `perf:`, `revert:`, `build:`, `deps:`, `packaging:` or
  `release:`.
- Documentation, CI, test, and maintenance-only changes should not cause a
  release bump unless paired with an intentional shipped behavior change.
- Do not mention prompts, AI assistance, or internal instruction sources in PR
  content.

## Agent Checklist

Before making non-trivial changes:

1. Read `AGENTS.md`, `README.md`, and the files directly related to the task.
2. Check the current worktree and do not overwrite unrelated user changes.
3. Prefer existing helpers, Make targets, and workflow patterns.
4. Update tests and docs alongside behavior changes.
5. Run the relevant validation commands before handing work back.

When the change touches normal runtime code, the expected minimum validation is:

```bash
make fmt-check
make lint
make test
make smoke
```

If packaging or release metadata change, also run script syntax checks,
`make version-check`, and `make build` when the local Python environment has the
build tooling installed, and `make package` when a Debian build environment is
available. If the website changes, run `make website-build`, `make website-check`
and `make website-test`, and look at `make website-capture` output for layout
changes.
