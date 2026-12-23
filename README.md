# acasa organisation files

Shared files for every repository in [acasaorg](https://github.com/acasaorg).

| Path | What it does |
| --- | --- |
| [`profile/README.md`](profile/README.md) | The organisation's front page |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to contribute, and how pull requests are reviewed |
| [`SECURITY.md`](SECURITY.md) | How to report a security problem privately |
| [`PULL_REQUEST_TEMPLATE.md`](PULL_REQUEST_TEMPLATE.md) | Default pull request template |
| [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE) | Issue forms: bug report, app request, app update problem, feature |
| [`.github/workflows/`](.github/workflows) | Reusable checks: `fast.yml`, `security.yml`, `docs.yml`. `ci.yml` runs them on this repository. `pull-request.yml` labels, reviews and merges, and `review.yml` starts it here ([how it works](docs/pull-request-automation.md)) |
| [`default.json`](default.json) | Shared Renovate rules |

GitHub shows the front page, and uses the guide, policy and templates in other repositories, only while this repository is public.

## Commands

Install [mise](https://mise.jdx.dev), then:

```bash
mise install   # the pinned tools
make check     # workflows, links and leaked secrets
```

## Use the shared checks in another repository

The repository needs a `mise.toml` that pins the tools listed in [this one](mise.toml), a `make check` target and a `docs/README.md`. Then copy [`ci.yml`](.github/workflows/ci.yml) and replace each local path with `acasaorg/.github/.github/workflows/<name>.yml@<full commit>`. For the automatic review, do the same with [`review.yml`](.github/workflows/review.yml).

## Licence

[Apache-2.0](LICENSE)
