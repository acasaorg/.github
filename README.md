# acasa organisation files

Shared files for every repository in [acasaorg](https://github.com/acasaorg).

| Path | What it does |
| --- | --- |
| [`profile/README.md`](profile/README.md) | The organisation's front page |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to contribute, and how pull requests are reviewed |
| [`SECURITY.md`](SECURITY.md) | How to report a security problem privately |
| [`PULL_REQUEST_TEMPLATE.md`](PULL_REQUEST_TEMPLATE.md) | Default pull request template |
| [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE) | Issue forms: bug report, app request, app update problem, feature |
| [`tools/`](tools) | Checks, labels and merges pull requests of every repository, on your own computer ([how it works](docs/pull-request-automation.md)) |
| [`default.json`](default.json) | Shared Renovate rules |

GitHub shows the front page, and uses the guide, policy and templates in other repositories, only while this repository is public.

## Commands

Install [mise](https://mise.jdx.dev), then:

```bash
mise install   # the pinned tools
make check     # scripts, links and leaked secrets
```

## Check another repository

Clone it next to this one. In its folder:

```bash
../.github/tools/checks.sh
```

It needs a `mise.toml` that pins the tools it uses, among them `osv-scanner`, a `make check` target and a `docs/README.md`. Slow checks go into a second target, `make verify`, which also runs `make check`.

## Licence

[AGPL-3.0-or-later](LICENSE)
