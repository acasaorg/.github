# acasa

acasa is a community-driven open source project for home servers. It turns a Linux server into a home cloud: apps, files, backups and remote access behind one calm home screen.

> **In early development, not ready for real data.** There is no release yet. The points below say what we are building, not what works today.

## Why acasa

1. **Every app update is tested before you get it**, and rolls back cleanly, code and data together, if it still goes wrong.
2. **Remote access is part of the product.** It starts with Tailscale and is designed for other providers to follow.
3. **It installs on a server you already have**: tested on Debian and Ubuntu, allowed on other systems with systemd, amd64 or arm64. It still starts when Docker or a data disk is down.
4. **It is built to be looked after and extended**: diagnostics that an AI assistant can use, clear versioned contracts, and a fast companion app.

## Projects

**Server**

| Repository | What it is | State |
| --- | --- | --- |
| [`acasa`](https://github.com/acasaorg/acasa) | The server: core programs, web interface, installer and plugin SDK | Started. The programs start, stop and answer health checks. It installs on any Linux server with systemd, but there is no release yet |
| [`acasa-apps`](https://github.com/acasaorg/acasa-apps) | The app catalogue and its upgrade tests | Started. One example app, no upgrade tests yet |

**Clients**

| Repository | What it is | State |
| --- | --- | --- |
| [`acasa-android`](https://github.com/acasaorg/acasa-android) | Android companion app | Not started |
| [`acasa-apple`](https://github.com/acasaorg/acasa-apple) | iPhone and iPad companion app | Not started |

**Plugins**

| Repository | What it is | State |
| --- | --- | --- |
| [`acasa-plugin-sdk`](https://github.com/acasaorg/acasa-plugin-sdk) | Go SDK and contracts for plugins | Not started. Will begin inside `acasa` |
| [`acasa-plugins`](https://github.com/acasaorg/acasa-plugins) | Signed list of plugins | Not started |

**Shared**

| Repository | What it is | State |
| --- | --- | --- |
| [`.github`](https://github.com/acasaorg/.github) | This page, the contribution guide, issue forms and shared checks | In use |
| [`acasa-translations`](https://github.com/acasaorg/acasa-translations) | Every interface text, in every language | Started. English and Romanian test texts |
| [`acasa-website`](https://github.com/acasaorg/acasa-website) | Website and user manual | Not started |
| [`acasa-os`](https://github.com/acasaorg/acasa-os) | Read-only Debian image | Not started |
