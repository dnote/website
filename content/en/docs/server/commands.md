---
title: Server Commands
linkTitle: Commands
description: Dnote server CLI commands
weight: 3
---

The Dnote server provides CLI commands for managing your server instance, users, and API tokens.

## Start Server

Start the Dnote server:

```bash
dnote-server start
```

See [Configuration](../configuration/) for available flags and environment variables.

At startup the server logs its version, port, base URL, database path, and whether registration and email are enabled. Check this line first if something looks misconfigured.

The server shuts down gracefully on `SIGINT` or `SIGTERM`: it stops accepting new requests and waits up to 10 seconds for in-flight requests, such as syncs, to finish.

## User Management

### Create User

Create a new user account:

```bash
dnote-server user create --email=user@example.com --password=yourpassword
```

**Flags:**
- `--email` - User email address (required)
- `--password` - User password (required, minimum 8 characters)
- `--dbPath` - Path to database file (optional, defaults to `$XDG_DATA_HOME/dnote/server.db`)

**Example with custom database path:**

```bash
dnote-server user create \
  --dbPath=/var/lib/dnote/server.db \
  --email=user@example.com \
  --password=yourpassword
```

### List Users

List all users, one per line, as `uuid,email,created_at`:

```bash
dnote-server user list
```

**Flags:**
- `--dbPath` - Path to database file (optional)

**Example output:**

```
a1b2c3d4-e5f6-7890-abcd-ef1234567890,user@example.com,2025-11-01T21:27:27Z
```

### Reset Password

Reset a user's password:

```bash
dnote-server user reset-password --email=user@example.com --password=newpassword
```

**Flags:**
- `--email` - User email address (required)
- `--password` - New password (required, minimum 8 characters)
- `--dbPath` - Path to database file (optional)

**Example:**

```bash
dnote-server user reset-password \
  --dbPath=/var/lib/dnote/server.db \
  --email=user@example.com \
  --password=newpassword123
```

### Remove User

Remove a user account:

```bash
dnote-server user remove --email=user@example.com
```

**Flags:**
- `--email` - User email address (required)
- `--dbPath` - Path to database file (optional)

**Example:**

```bash
dnote-server user remove \
  --dbPath=/var/lib/dnote/server.db \
  --email=user@example.com
```

**Important:** Users with existing notes or books cannot be removed. Delete all their notes and books first.

Removing a user also deletes their sessions and API tokens.

### With Docker

The Docker image sets `DBPath` for you, so run user and token commands inside the container without `--dbPath`:

```bash
docker exec dnote ./dnote-server user list
docker exec dnote ./dnote-server user create --email=user@example.com --password=yourpassword
docker exec dnote ./dnote-server token list --email=user@example.com
```

`user remove` asks for confirmation, so run it with `docker exec -it`.

## API Token Management

Manage a user's [API tokens](../api/#api-tokens) from the server. Users can also manage their own tokens in the web UI under **Settings > API tokens**.

### Create Token

Create an API token for a user:

```bash
dnote-server token create --email=user@example.com --name=backup --scopes=read:note,read:book
```

**Flags:**
- `--email` - Email of the user who owns the token (required)
- `--name` - Token name (required, up to 100 characters)
- `--scopes` - Comma-separated [scopes](../api/#api-tokens), or `all` for every scope (required)
- `--expiresInDays` - Days until the token expires (optional, up to 3650; by default the token never expires)
- `--dbPath` - Path to database file (optional)

The token is printed to stdout and isn't shown again, so copy it now.

**Example with every scope and an expiration:**

```bash
dnote-server token create \
  --email=user@example.com \
  --name=laptop \
  --scopes=all \
  --expiresInDays=90
```

### List Tokens

List a user's API tokens, one per line, as `id,name,scopes,prefix,created_at,last_used_at,expires_at`:

```bash
dnote-server token list --email=user@example.com
```

**Flags:**
- `--email` - Email of the user who owns the tokens (required)
- `--dbPath` - Path to database file (optional)

**Example output:**

```
3,backup,read:note read:book,dnote_AbC123,2026-11-28T09:12:44Z,2026-11-28T10:01:02Z,
```

The prefix is the start of the token, to help you tell tokens apart. `last_used_at` is empty for a token that was never used, and `expires_at` is empty for a token that never expires.

### Revoke Token

Revoke an API token by its id from `token list`:

```bash
dnote-server token revoke --email=user@example.com --id=3
```

**Flags:**
- `--email` - Email of the user who owns the token (required)
- `--id` - Token id (required)
- `--dbPath` - Path to database file (optional)

## Version

Display the server version:

```bash
dnote-server version
```

## Help

Display help information:

```bash
# General help
dnote-server

# Command-specific help
dnote-server start --help
dnote-server user
dnote-server user create --help
dnote-server token
dnote-server token create --help
```
