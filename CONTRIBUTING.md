# Contributing to acasa

Thank you for helping. acasa is in early development, so parts of this guide describe checks that arrive later. Those are marked.

## Before you start

- Read the `AGENTS.md` of the repository you are changing. Its rules apply to people and to coding agents.
- Found a security problem? Follow the [security policy](SECURITY.md).
- For a new feature, open an issue first. Work starts when the owner labels it `accepted`.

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
| **Red** | Storage, backup, accounts, updates, `acasa-hostd`, `acasa-filed`, `acasa-updater`, migrations, installer, `.github`, signing | All checks, full VM tests, review by a second AI tool, and the owner reads every line |
| **Yellow** | API contract, plugin contract, gateway, apps, remote access, new dependencies | All checks, one AI review, the owner reads the description and main files |
| **Green** | Web screens, interface texts, docs, tests, patch updates | All checks and one AI review without open findings |

*Arrives with step 1 of the build order:* a workflow that sets the level, the VM tests and the automatic AI review. Until then the owner decides the level and reviews by hand.

## Reviews

- The tool that wrote the code does not review it. Work by Claude Code is reviewed by Antigravity, and the other way round, because different models miss different things.
- An AI review never approves or merges. Its open findings block a merge until they are fixed or answered.
- Pull requests from forks get no automatic AI review, because GitHub withholds secrets from forks. The owner reads the diff first and then starts a review by hand.

## Working with coding agents

- Each agent works on its own branch in its own git worktree. Never two agents in the same folder.
- `AGENTS.md` is the only rules file. Don't add a `CLAUDE.md`, because Claude Code then stops reading `AGENTS.md`.
- Agents never touch signing keys, releases, rulesets or repository settings.
