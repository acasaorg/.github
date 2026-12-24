# Contributing to acasa

Thank you for helping. acasa is in early development, so parts of this guide describe checks that arrive later. Those are marked.

## Before you start

- Read the `AGENTS.md` of the repository you are changing. Its rules apply to people and to coding agents.
- Found a security problem? Follow the [security policy](SECURITY.md).
- For a new feature, open an issue with the feature form first. Work starts when the owner labels it `accepted`. [Issues](docs/issues.md) explains the way from an idea to code.

## What a pull request contains

The template asks for six things:

1. **Problem:** what goes wrong and for whom, in plain words.
2. **Approach:** why this way. Don't describe the diff.
3. **Evidence:** before and after screenshots on desktop and phone for anything visible. Otherwise the steps, the build and a short result.
4. **Risk:** what could lose data, and how to undo it.
5. **Not tested:** said openly.
6. **AI use:** which tool and model, and who checked it. AI work is welcome, but the person who submits it must be able to explain it.

One concern each. Pull requests are squash merged, with a [Conventional Commit](https://www.conventionalcommits.org) title that becomes the release note. Above about 400 changed lines without generated files, split it or explain why not.

## How risky is the change?

The changed files decide the level, and the highest level wins.

| Level | Files in `acasa` | Before merging |
| --- | --- | --- |
| **Red** | Storage, backup, accounts, updates, `acasa-hostd`, `acasa-filed`, `acasa-updater`, migrations, installer, `.github`, signing, `docs/architecture`, and files that decide how a change is checked | All checks, full VM tests, and an AI review that takes extra care |
| **Yellow** | API contract, plugin contract, gateway, apps, remote access, dependencies, and everything not named here | All checks and one AI review |
| **Green** | Web screens, interface texts, docs, tests | All checks and one AI review |

A script sets the level as a label, next to a label for the size. Checks, the AI review and the merge all run on the owner's computer, never on GitHub Actions. A pull request is merged when the checks passed and the review finds nothing that must be fixed. That includes red ones. [Pull request automation](docs/pull-request-automation.md) says how, and how to stop it.

## Reviews

- The review is always a fresh run that did not write the change. For work by Claude Code, a second look by Antigravity is still welcome, because different models miss different things.
- What the review says must be fixed blocks the merge of that commit. The next review checks that it is fixed.
- Pull requests from forks are not checked automatically, because their code would run on the owner's computer. The owner reads the diff first, and it runs only inside a virtual machine.

## Working with coding agents

- Each agent works on its own branch in its own git worktree. Never two agents in the same folder.
- `AGENTS.md` is the only rules file, for Claude Code, Antigravity and opencode alike. Don't add a `CLAUDE.md`, because Claude Code then stops reading `AGENTS.md`.
- Which tool does what is in [Building with AI](https://github.com/acasaorg/acasa/blob/main/docs/architecture/ai-development.md).
- Agents never touch signing keys, releases, rulesets or repository settings.
