---
title: CLI Configuration
linkTitle: Configuration
description: Configure your Dnote CLI
weight: 3
---

## Location

Dnote follows the [XDG Base Directory](https://specifications.freedesktop.org/basedir-spec/basedir-spec-latest.html) for organizing configuration and data files.

* **Config file:** `$XDG_CONFIG_HOME/dnote/dnoterc`
* **Database:** `$XDG_DATA_HOME/dnote/dnote.db`

You can customize these locations by setting the `XDG_CONFIG_HOME` and `XDG_DATA_HOME` environment variables. If they aren't set, the config file is `~/.config/dnote/dnoterc` and the database is `~/.local/share/dnote/dnote.db`.

On Windows, the config file is `%USERPROFILE%\.dnote\dnote\dnoterc`.

If `~/.dnote/dnoterc` exists from an older version, Dnote uses that file instead.

## Changing Settings

Use [`dnote config`](../commands/#config) to read or change a setting:

```bash
dnote config set editor vim
dnote config get apiEndpoint
```

You can also edit the config file directly.

## Keys

A config file looks like following:

```yaml
editor: vi
apiEndpoint: http://localhost:3001/api
enableUpgradeCheck: false
```

### editor

Text editor for interactive note editing.

* **Default:** `vi`
* **Examples:** `vim`, `nano`, `emacs`, `code --wait`, `subl -w`

### apiEndpoint

Server URL for syncing notes.

* **Default:** `http://localhost:3001/api`

### enableUpgradeCheck

When `true`, `add` and `sync` ask about once every 8 weeks whether to check GitHub for a newer release. Dnote never asks when it isn't running in a terminal.

* **Default:** `false`
* **Values:** `true`, `false`
