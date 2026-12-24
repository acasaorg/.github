# Repositories

How the repositories of acasa are set up, and what has to happen before they become public.

## Rules

- **Code that must change together lives together.** When a service gets its own repository is in the [overview](https://github.com/acasaorg/acasa/blob/main/docs/architecture/overview.md) of `acasa`.
- Never overwrite or delete an existing repository. Create one only after a clear yes from the owner.
- New repositories start private. The owner makes them public after settling the name.
- Settings: squash merge only, branches deleted after merging. No repository has a GitHub Actions workflow.
- Everything is public on GitHub in the end, in one organisation, [acasaorg](https://github.com/acasaorg).

**READMEs** are short, honest about the state of the project, and without invented screenshots, badges or feature claims.

**Rules files.** Each repository has a short `AGENTS.md`: what the repository is, its few hard rules, its commands and a link to its docs index. It holds rules and links. Explanations belong in docs.

## Licences

| Repository | Licence |
| --- | --- |
| `acasa` | AGPL-3.0-or-later. `sdk/` will have its own Apache-2.0 `LICENSE`. `api/openapi.json` carries an Apache-2.0 notice, and `design/tokens.json` will |
| `acasa-os` | AGPL-3.0-or-later |
| All others | Apache-2.0 |

## Going public

1. **`.github` goes first.** The organisation page and the shared templates appear only when it is public.
2. Then turn on secret scanning, private vulnerability reporting, and rulesets that require `Checks` and `AI review`. Free plans offer rulesets only for public repositories.

## What to set up when

| When | Set up |
| --- | --- |
| Bootstrap | The repositories, `AGENTS.md` in each, issue forms, pull request template, `tools/checks.sh`, Renovate |
| Step 1 | Risk levels, browser and VM tests, AI review, signed releases. Risk levels came earlier |
| Step 3 | Upgrade tests and tester command in `acasa-apps` |
| Step 5 | Contribution guide for outsiders, Discussions, daily issue sorting, website |

The steps are in the [build order](https://github.com/acasaorg/acasa/blob/main/docs/architecture/build-order.md). Don't build all of it first. Rules without code to protect are also technical debt.

## Why the repositories exist already

The first plan was to create four, and the others when their work starts, because empty public repositories look abandoned. The owner chose to create all ten at once. They are private, and the ones that haven't started say so in their README.
