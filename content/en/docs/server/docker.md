---
title: Docker Installation
description: Run Dnote server using Docker
weight: 1
---

## Docker compose

Create `compose.yaml`:

```yaml
services:
  dnote:
    image: dnote/dnote:latest
    container_name: dnote
    ports:
      - 3001:3001
    volumes:
      - ./dnote_data:/data
    restart: unless-stopped
```

Start the server:

```bash
docker compose up -d
```

Open `http://localhost:3001` and create the first account. The home page then shows how to connect the CLI, and the server's own docs are at `http://localhost:3001/docs`.

### Configuration

Add environment variables to customize the server:

```yaml
services:
  dnote:
    ...
    environment:
      - BaseURL=https://dnote.example.com
      - PORT=3001
      - DisableRegistration=false
```

See [configuration docs](../configuration/) for all options.

### Updating

Pull the latest image and restart the container:

```bash
docker compose pull
docker compose up -d
```


### Managing Users

Run server commands inside the container:

```bash
docker exec dnote ./dnote-server user list
```

See [Server Commands](../commands/#user-management) for all user commands.

### Health and Restarts

The image includes a healthcheck against [`/health`](../api/#health), which fails if the server can't read its database. Check it with `docker ps` or `docker inspect --format '{{.State.Health.Status}}' dnote`.

`docker compose down` and `docker restart` stop the server gracefully, so syncs in progress finish before the container exits.

## Docker run

If you prefer to use `docker run` instead of Docker Compose:

```bash
docker run -d \
  --name dnote \
  -p 3001:3001 \
  -v ./dnote_data:/data \
  dnote/dnote:latest
```

## Supported Platforms

The Docker images support the following platforms and architectures:

- **linux/amd64** (x86_64)
- **linux/arm64** (ARM 64-bit)
- **linux/arm/v7** (ARM 32-bit)
- **linux/386** (x86 32-bit)

Docker automatically selects the correct image for your platform.


## Data & Backups

All data is stored in a single SQLite file. No separate database server required. The `./dnote_data:/data` volume mount persists data on your host at `./dnote_data/dnote.db`, so your notes survive container restarts and upgrades.

**Backup:**

```bash
cp ./dnote_data/dnote.db ./backup-$(date +%Y%m%d).db
```

## Connecting CLI to Server

Point the CLI at your server, then log in:

```bash
dnote config set apiEndpoint https://dnote.example.com/api
dnote login
```

This needs CLI 0.18.1 or later. On older versions, set `apiEndpoint` in the [config file](../../cli/configuration/) instead.

See [CLI configuration](../../cli/configuration/) for more details.
