---
title: API Reference
description: Dnote Server API documentation
weight: 5
---

The Dnote server provides a REST API (v3) for syncing notes and books, and an [MCP](#mcp) endpoint for AI apps.

## Base URL

```
https://your-server.com/api/v3
```

## Authentication

Send an API token or a session key in the `Authorization` header:

```bash
Authorization: Bearer your-api-token
```

### API Tokens

An API token lets a script or another app use the API without your password. Create one in the web UI under **Settings > API tokens**, or from the server with [`dnote-server token create`](../commands/#create-token). The token is shown only once, so copy it when you create it. Every token starts with `dnote_`.

Example:

```bash
curl -H "Authorization: Bearer dnote_..." \
  https://your-server.com/api/v3/notes
```

Each token has scopes that say what it can do:

| Scope | Allows |
|---|---|
| `read:note` | List and get notes |
| `add:note` | Create notes |
| `edit:note` | Update notes |
| `remove:note` | Delete notes |
| `read:book` | List and get books |
| `add:book` | Create books |
| `edit:book` | Rename books |
| `remove:book` | Delete books |

Each endpoint below lists the scopes it needs. Deleting a book needs both `remove:book` and `remove:note`, since its notes are deleted with it. Downloading changes with sync needs `read:note` and `read:book`, and sending changes also needs the add, edit, and remove scopes for what changed.

A request the token has no scope for fails with `403`. A token can't sign in or out, and it only works on API routes, not the web UI.

A token stops working when it expires, if it was given an expiration, or when it's revoked. A user can have up to 50 tokens.

### Sign In

Sign in with an email and password to get a session key:

```bash
POST /v3/signin
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "your-password"
}
```

Example:

```bash
curl -X POST https://your-server.com/api/v3/signin \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"your-password"}'
```

Response:

```json
{
  "key": "your-session-key",
  "expires_at": 1234567890
}
```

Use the session key in subsequent requests:

```bash
Authorization: Bearer your-session-key
```

A session key works on every endpoint, with no scopes.

### Sign Out

End the current session and invalidate the session key.

```bash
POST /v3/signout
```

Example:

```bash
curl -X POST https://your-server.com/api/v3/signout \
  -H "Authorization: Bearer your-session-key"
```

## Notes

### List Notes

Get all notes for the authenticated user.

Scope: `read:note`

```bash
GET /v3/notes
```

Query parameters:
- `page` - Page number (default: 1)
- `year` - Filter by year
- `month` - Filter by month (1-12)
- `book` - Filter by book name. Repeat it for more than one book, like `book=js&book=go`
- `q` - Search words

A search returns notes that contain every word. A word also matches part of a word, so `book` finds `notebook`. Notes that match whole words come first. A word shorter than three characters matches whole words only. In search results, `content` is a snippet of the match, with each match wrapped in `<dnotehl>` and `</dnotehl>`.

Example:

```bash
curl -H "Authorization: Bearer your-session-key" \
  https://your-server.com/api/v3/notes?page=1&q=search
```

Response:

```json
{
  "notes": [
    {
      "uuid": "note-uuid",
      "content": "Note content",
      "created_at": "2024-01-01T00:00:00Z",
      "updated_at": "2024-01-01T00:00:00Z",
      "added_on": 1704067200,
      "public": false,
      "usn": 1,
      "book": {
        "uuid": "book-uuid",
        "label": "javascript"
      },
      "user": {
        "uuid": "user-uuid",
        "name": ""
      }
    }
  ],
  "total": 42
}
```

### Get Note

Retrieve a specific note by UUID.

Scope: `read:note`

```bash
GET /v3/notes/{noteUUID}
```

Example:

```bash
curl -H "Authorization: Bearer your-session-key" \
  https://your-server.com/api/v3/notes/note-uuid
```

Returns `404` if the note doesn't exist.

### Create Note

Create a new note in a book.

Scope: `add:note`

```bash
POST /v3/notes
Content-Type: application/json

{
  "book_uuid": "book-uuid",
  "content": "Note content",
  "added_on": 1704067200,
  "edited_on": 1704067200
}
```

Example:

```bash
curl -X POST https://your-server.com/api/v3/notes \
  -H "Authorization: Bearer your-session-key" \
  -H "Content-Type: application/json" \
  -d '{"book_uuid":"book-uuid","content":"Note content"}'
```

### Update Note

Update an existing note. All fields are optional.

Scope: `edit:note`

```bash
PATCH /v3/notes/{noteUUID}
Content-Type: application/json

{
  "content": "Updated content",
  "book_uuid": "new-book-uuid",
  "public": false
}
```

Example:

```bash
curl -X PATCH https://your-server.com/api/v3/notes/note-uuid \
  -H "Authorization: Bearer your-session-key" \
  -H "Content-Type: application/json" \
  -d '{"content":"Updated content"}'
```

### Delete Note

Delete a note by UUID.

Scope: `remove:note`

```bash
DELETE /v3/notes/{noteUUID}
```

Example:

```bash
curl -X DELETE https://your-server.com/api/v3/notes/note-uuid \
  -H "Authorization: Bearer your-session-key"
```

## Books

### List Books

Get all books for the authenticated user.

Scope: `read:book`

```bash
GET /v3/books
```

Query parameters:
- `name` - Only return books whose name contains this text

Example:

```bash
curl -H "Authorization: Bearer your-session-key" \
  https://your-server.com/api/v3/books
```

Response:

```json
{
  "books": [
    {
      "uuid": "book-uuid",
      "label": "javascript",
      "usn": 1,
      "created_at": "2024-01-01T00:00:00Z",
      "updated_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Book

Retrieve a specific book by UUID.

Scope: `read:book`

```bash
GET /v3/books/{bookUUID}
```

Example:

```bash
curl -H "Authorization: Bearer your-session-key" \
  https://your-server.com/api/v3/books/book-uuid
```

Returns `400` for an invalid UUID and `404` if the book doesn't exist.

### Create Book

Create a new book (notebook/collection).

Scope: `add:book`

```bash
POST /v3/books
Content-Type: application/json

{
  "name": "javascript"
}
```

Example:

```bash
curl -X POST https://your-server.com/api/v3/books \
  -H "Authorization: Bearer your-session-key" \
  -H "Content-Type: application/json" \
  -d '{"name":"javascript"}'
```

A book name can't be empty, contain spaces or line breaks, or be only numbers. An invalid name returns `400`. The same rules apply when renaming a book.

### Update Book

Rename an existing book.

Scope: `edit:book`

```bash
PATCH /v3/books/{bookUUID}
Content-Type: application/json

{
  "name": "typescript"
}
```

Example:

```bash
curl -X PATCH https://your-server.com/api/v3/books/book-uuid \
  -H "Authorization: Bearer your-session-key" \
  -H "Content-Type: application/json" \
  -d '{"name":"typescript"}'
```

### Delete Book

Delete a book and all its notes.

Scopes: `remove:book` and `remove:note`

```bash
DELETE /v3/books/{bookUUID}
```

Example:

```bash
curl -X DELETE https://your-server.com/api/v3/books/book-uuid \
  -H "Authorization: Bearer your-session-key"
```

## MCP

Claude and other apps that support the [Model Context Protocol](https://modelcontextprotocol.io) (MCP) can search, read, add, and edit your notes on the server. Create an [API token](#api-tokens) and connect the app to:

```
https://your-server.com/api/mcp
```

### Claude Code

```bash
claude mcp add --transport http dnote https://your-server.com/api/mcp \
  --header "Authorization: Bearer dnote_..."
```

### Claude on the Web and Desktop

In Settings, go to Connectors and add a custom connector. Enter the URL above, choose no sign-in, and add a request header named `Authorization` with the value `Bearer dnote_...`. The server must be reachable from the internet over HTTPS.

### Tools

Each tool runs the same code as the API endpoint it's named after and returns the same JSON.

| Tool | Does | Scopes |
|---|---|---|
| `list_books` | List books, optionally by part of a name | `read:book` |
| `create_book` | Create a book | `add:book` |
| `update_book` | Rename a book | `edit:book` |
| `delete_book` | Delete a book and its notes | `remove:book`, `remove:note` |
| `list_notes` | List or search notes | `read:note` |
| `get_note` | Get a note | `read:note` |
| `create_note` | Create a note | `add:note` |
| `update_note` | Change a note's content or book | `edit:note` |
| `delete_note` | Delete a note | `remove:note` |

The app sees only the tools its token has scopes for, so give it only the `read` scopes if it shouldn't change your notes. MCP accepts only API tokens, not session keys. Results longer than 100,000 characters are cut off.

## Health

Check that the server is running and can read its database. Returns `200` with `ok`, or `503` with `database unavailable` if the database query fails. Docker uses this endpoint for its healthcheck.

```bash
GET /health
```

Example:

```bash
curl https://your-server.com/health
```

Response:

```
ok
```
