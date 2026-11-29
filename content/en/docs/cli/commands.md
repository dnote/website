---
title: CLI Commands
linkTitle: Commands
description: Complete reference for Dnote CLI commands
weight: 2
---

## Core Commands

### Add

Add a new note to a book. Opens your configured editor if no content is provided.

**Aliases:** `a`, `n`, `new`

```bash
dnote add <book>
dnote add <book> -c "content"
```

**Options:**
- `-c, --content` - Provide note content directly without opening editor
- `--json` - Print the added note as JSON

**Examples:**

```bash
# Open editor
dnote add docker

# Direct content
dnote add docker -c "docker system prune removes unused data"
```

**Stdin Support:**

You can pipe content directly from stdin, useful for capturing command output:

```bash
# Pipe from echo
echo "useful command" | dnote add cli

# Capture command output
docker images | dnote add docker

# Heredoc
dnote add git << EOF
Common Git commands:
- git status
- git log --oneline
EOF
```

### View

List books or notes, or view a specific note.

**Alias:** `v`

```bash
dnote view                    # List all books
dnote view <book>             # List notes in a book
dnote view <note-id>          # View a specific note
```

**Options:**
- `--name-only` - Print book names only (when listing books)
- `--content-only` - Print note content only (when viewing a note)
- `--json` - Print the output as JSON
- `--browser` - Open books, a book, or a note in a web browser (can't be used with the other options)
- `--limit <n>` - List at most n notes (when listing notes in a book)
- `--since <time>` - List notes added or edited since an RFC 3339 time, like `2026-01-02T15:04:05Z` (when listing notes in a book)
- `--sort <order>` - `oldest` (default, first added first) or `newest` (last added first) (when listing notes in a book)

**Examples:**

```bash
# List all books
dnote view

# List notes in docker book
dnote view docker

# View the note with ID 12
dnote view 12

# List the 10 newest notes in docker book added or edited since a time
dnote view docker --sort newest --limit 10 --since 2026-01-02T00:00:00Z

# Browse books, a book, or a note in a web browser
dnote view --browser
dnote view docker --browser
dnote view 12 --browser
```

**Browser:**

`--browser` serves your notes on localhost, on a random port, and opens the page in your default browser. It keeps running until you press Ctrl+C. It needs no server or sign-in, and it only reads your notes.

```
serving at http://127.0.0.1:54321/ (press Ctrl+C to stop)
```

- Every page has a search box that uses the same search as [`dnote find`](#find).
- A book page lists its notes. A note page shows the rendered markdown, its ID, uuid, timestamps, and sync fields, and the raw markdown and JSON (the same as `dnote view <note-id> --json`).
- The **About** link on the books page shows your database and config paths, config values, and sync status, such as when you last synced and how many changes aren't synced yet.
- Reload the page to see edits.
- To link to another note, use its uuid as the link target, like `[setup notes](5ab7d8bd-11da-42ed-af75-cf1db8f46f8b)`. Get a note's uuid with `dnote view <note-id> --json`.

### Edit

Edit a note or rename a book. Opens your configured editor by default.

**Alias:** `e`

```bash
dnote edit <note-id>
dnote edit <book>
```

**Options:**
- `-c, --content` - Set note content without opening editor
- `--append` - Add the content to the end of the note on a new line
- `-b, --book` - Move note to a different book
- `-n, --name` - Rename a book without opening editor
- `--json` - Print the edited note or book as JSON

**Examples:**

```bash
# Edit note with ID 3
dnote edit 3

# Update note content directly
dnote edit 3 -c "new content"

# Add a line to the end of a note
dnote edit 3 --append -c "another line"

# Move note to different book
dnote edit 3 -b linux

# Rename a book
dnote edit javascript -n js
```

You can also pipe the new content or book name in:

```bash
echo "new content" | dnote edit 3
echo "another line" | dnote edit 3 --append
echo "js" | dnote edit javascript
```

### Remove

Remove a note or an entire book.

**Aliases:** `rm`, `d`, `delete`

```bash
dnote remove <note-id>
dnote remove <book>
```

**Options:**
- `-y, --yes` - Skip confirmation prompts (non-interactive mode)
- `--json` - Print the removed note or book as JSON, as it was before removal

**Examples:**

```bash
# Remove note by ID
dnote remove 5

# Remove a book
dnote remove javascript

# Remove without confirmation
dnote remove 5 -y
```

### Find

Search notes using full-text search. A note must contain every keyword. Keywords also match part of a word, so `book` finds `notebook` and `work` finds `homework`. Notes that match whole words are listed first. A keyword shorter than three characters matches whole words only.

**Alias:** `f`

```bash
dnote find <keywords>
```

**Options:**
- `-b, --book` - Search only within a specific book
- `--json` - Print matching notes as JSON
- `--limit <n>` - List at most n notes
- `--since <time>` - List notes added or edited since an RFC 3339 time, like `2026-01-02T15:04:05Z`
- `--sort <order>` - `relevance` (default, best match first), `newest`, or `oldest`

**Examples:**

```bash
# Search all notes
dnote find "docker prune"

# Search within a book
dnote find "merge sort" -b algorithms

# The 5 newest matching notes added or edited since a time
dnote find "merge sort" --sort newest --limit 5 --since 2026-01-02T00:00:00Z
```

## Sync Commands

### Sync

Sync your local notes with a Dnote server.

**Alias:** `s`

```bash
dnote sync
```

**Options:**
- `-f, --full` - Perform a full sync instead of incremental sync
- `-y, --yes` - Answer yes to prompts, such as before uploading local data to an empty server
- `--apiEndpoint` - Override API endpoint (defaults to config value)

**Examples:**

```bash
# Incremental sync (default)
dnote sync

# Full sync
dnote sync --full

# Sync without asking for confirmation
dnote sync -y
```

If a note or book could not be sent, `sync` keeps everything else it synced and exits with `1`. The unsent changes are retried on the next sync. A note whose book no longer exists is never sent: `sync` lists it with its ID, and `dnote edit <note-id> -b <book>` moves it to a book.

### Login

Authenticate with a Dnote server to enable syncing.

```bash
dnote login
```

**Options:**
- `-u, --username` - Email address (skip prompt)
- `--password-stdin` - Read the password from stdin (requires `-u`)
- `-p, --password` - Password (skip prompt). Prefer `--password-stdin`, because `-p` shows the password in your shell history and the process list
- `--apiEndpoint` - API endpoint to connect to

**Examples:**

```bash
# Interactive (prompts for credentials)
dnote login

# Non-interactive, reading the password from stdin
printf '%s' "$PASSWORD" | dnote login -u me@example.com --password-stdin --apiEndpoint https://dnote.example.com/api
```

You'll be prompted for any missing credentials. `--password-stdin` reads up to the end of stdin and ignores a trailing newline.

### Logout

Log out from the Dnote server and remove stored credentials.

```bash
dnote logout
```

**Options:**
- `--apiEndpoint` - API endpoint to connect to (defaults to config value)

## Utility Commands

### Config

Read and change [settings](../configuration/#keys) without editing the config file by hand.

```bash
dnote config get <key>
dnote config set <key> <value>
```

The keys are `editor`, `apiEndpoint`, and `enableUpgradeCheck`.

**Examples:**

```bash
# Connect to your own server
dnote config set apiEndpoint https://your.server/api

# Print a setting
dnote config get editor
```

`set` checks the value before saving it: `apiEndpoint` must be an `http` or `https` URL (a trailing slash is removed), `enableUpgradeCheck` must be `true` or `false`, and `editor` can't be empty. An unknown key or an invalid value exits with `2`. The rest of the config file, including comments, is kept.

### Version

Display the installed Dnote version.

```bash
dnote version
```

## Global Flags

All commands support the following global flag:

- `--dbPath` - Specify a custom database path (overrides default `~/.local/share/dnote/dnote.db`)

**Example:**

```bash
dnote --dbPath /path/to/custom.db view
dnote --dbPath /tmp/notes.db add docker -c "note content"
```

## JSON Output

`view`, `find`, `add`, `edit`, and `remove` accept `--json` for machine-readable output. Notes always include the full body:

```json
{
  "id": 12,
  "uuid": "5ab7d8bd-11da-42ed-af75-cf1db8f46f8b",
  "book": "golang",
  "body": "full note content",
  "added_on": "2026-11-28T18:41:47.044281Z",
  "edited_on": null
}
```

Books are `{"uuid", "label", "note_count"}`. `--json` combines with the other flags: `dnote view --name-only --json` prints an array of book names, and `dnote view 12 --content-only --json` prints the note body as a JSON string. `find` results add a plain-text `"snippet"` of the match. Lists are always arrays, and an empty result is `[]`.

With `--json`, errors are printed to stderr as `{"error": "..."}`.

## Exit Codes

- `0` - Success
- `1` - Error
- `2` - Unknown command, or invalid arguments or flags
- `3` - Note or book not found

## Scripting

When Dnote isn't running in a terminal, it never opens a text editor. `add` and `edit` read piped input instead, and fail with a hint if nothing is piped and no `-c` or `-n` is given. `login` takes the email from `-u` and the password from `--password-stdin`.

`remove` and `sync` can ask for confirmation. Pass `-y` to answer yes to any prompt. Without `-y`, the answer is read from stdin (`echo y | dnote remove 1` works), and the command fails with a hint to pass `-y` if stdin ends without an answer.

Only command output (notes, search results, book lists, JSON) goes to stdout. Messages such as successes, warnings, errors, progress, and prompts go to stderr, so `dnote view --json > notes.json` produces clean output.

If several Dnote commands run at the same time, they wait for each other instead of failing with "database is locked".
