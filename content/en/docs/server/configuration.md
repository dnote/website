---
title: Server Configuration
linkTitle: Configuration
description: Configure your Dnote server
weight: 4
---

## Options

Each option can be set via flag or environment variable:

- `--port` / `PORT` - Server port. Default: `3001`
- `--dbPath` / `DBPath` - Database file path. Default: `$XDG_DATA_HOME/dnote/server.db`
- `--disableRegistration` / `DisableRegistration` - Disable user registration. Default: `false`. With registration on, a server with no accounts sends visitors to sign up for the first one. With it off, create accounts with [`dnote-server user create`](../commands/#create-user).
- `--logLevel` / `LOG_LEVEL` - Log level (`debug`, `info`, `warn`, `error`). Default: `info`
- `--baseUrl` / `BaseURL` - Full server URL (no trailing slash). Default: `http://localhost:3001`. Set this to the public URL you use to reach the server, such as `https://dnote.example.com`, so links in emails point to the right place.

## Examples

### Docker Compose

```yaml
environment:
  - PORT=3001
  - DBPath=~/custom.db
  - DisableRegistration=false
  - LOG_LEVEL=debug
```

### Systemd

```ini
Environment="PORT=3001"
Environment="DBPath=~/custom.db"
Environment="DisableRegistration=false"
Environment="LOG_LEVEL=debug"
```

### Command Line

```bash
dnote-server start \
  --port=3001 \
  --dbPath=/var/lib/dnote/server.db \
  --disableRegistration=true \
  --logLevel=debug
```

## Email (Optional)

Email is not required. Configure SMTP only if you want users to reset their own passwords by email. Set the following environment variables:

- `SmtpHost` - SMTP server hostname
- `SmtpPort` - SMTP server port (default: `587`)
- `SmtpUsername` - SMTP username
- `SmtpPassword` - SMTP password

Without SMTP, the password reset page tells users to ask the server admin, who can reset a password with [`dnote-server user reset-password`](../commands/#reset-password). The startup log shows whether email is enabled.
