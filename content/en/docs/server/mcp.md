---
title: MCP
linkTitle: MCP
description: Connect Claude and other AI apps to your Dnote server
weight: 6
---

Claude and other apps that support the [Model Context Protocol](https://modelcontextprotocol.io) (MCP) can search, read, add, and edit your notes on the server. Create an [API token](../api/#api-tokens) and connect the app to:

```
https://your-server.com/api/mcp
```

## Claude Code

```bash
claude mcp add --transport http dnote https://your-server.com/api/mcp \
  --header "Authorization: Bearer dnote_..."
```

## Claude on the Web and Desktop

In Settings, go to Connectors and add a custom connector. Enter the URL above, choose no sign-in, and add a request header named `Authorization` with the value `Bearer dnote_...`. The server must be reachable from the internet over HTTPS.

## Tools

Each tool runs the same code as the [API endpoint](../api/) it's named after and returns the same JSON.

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
