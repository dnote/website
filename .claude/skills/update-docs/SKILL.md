---
name: update-docs
description: Update the website docs for a Dnote release (server or CLI) by diffing release tags in the local dnote repo. Use when asked to document a release or bring the docs up to date with a version.
argument-hint: "[tag, e.g. server-v3.2.0 or cli-v0.18.0]"
---

# Update docs for a Dnote release

Releases of [dnote/dnote](https://github.com/dnote/dnote) are tagged `server-vX.Y.Z` and `cli-vX.Y.Z`.

## 1. Get the source, then pick the release and its previous tag

Use a local checkout if there is one next to this repo (`../dnote` whose `origin` is `dnote/dnote`). If not, clone it to a temporary directory. Don't add it inside this repo.

```bash
SRC=../dnote
if [ -d "$SRC/.git" ] && git -C "$SRC" remote get-url origin | grep -q 'dnote/dnote'; then
  git -C "$SRC" fetch --tags -q
else
  SRC="$(mktemp -d)/dnote"
  git clone -q --filter=blob:none https://github.com/dnote/dnote.git "$SRC"
fi
git -C "$SRC" tag --sort=-creatordate | head -10
```

Run the git commands below with `git -C "$SRC"`, and read the source files under `$SRC`.

- With an argument, use that tag. Without one, use the newest `server-v*` and `cli-v*` tags, and say which ones you chose.
- The previous tag is the one before it for the same component: `git tag -l 'server-v*' --sort=-v:refname`.
- If the tag doesn't exist, stop and say so. Don't guess what's in it.

## 2. Read what changed

```bash
git log --format='%h %s%n%n%b' <prev>..<tag>
git diff --stat <prev>..<tag>
```

Then read the diffs that change what users see:

- **Server:** `pkg/server/cmd` (commands and flags), `pkg/server/controllers/routes.go` (endpoints and auth), `pkg/server/middleware`, `pkg/server/app/errors.go`, config and env vars, and `pkg/server/views/templates/static/docs.gohtml`. That last one is the server's own docs page, so it's a good summary to check against.
- **CLI:** `pkg/cli/cmd` (commands and flags), and anything about config, install, or sync.

Leave out internal changes such as tests, refactors, and CI, unless they change behavior that users notice.

## 3. Update the docs

- Server: `content/en/docs/server/` (`api.md`, `commands.md`, `configuration.md`, `docker.md`, `manual.md`, `troubleshooting.md`).
- CLI: `content/en/docs/cli/` (`commands.md`, `configuration.md`, `installation.md`, `autocomplete.md`).
- Check `content/en/docs/quick-start.md` and `content/en/_index.md` too, and grep for version numbers that need bumping.

Follow the style of the existing pages: a `**Flags:**` list with `(required)` or `(optional)`, a short example, and example output where it helps. Take flag names, limits, defaults, and output formats from the code, not from guesses. Write plainly and briefly.

Write a news post (`content/en/news/YYYY-MM-DD-slug.md`) only if the user asks for one.

## 4. Verify

```bash
hugo --quiet -d "$(mktemp -d)"
```

Make sure the build works and that new cross-page anchor links (such as `../commands/#create-token`) resolve.

## 5. Report

Say which pages you changed, what you left out and why, and anything you weren't sure about. Don't commit unless asked. If asked, commit on a new branch from master and open a PR.
