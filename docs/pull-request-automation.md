# Pull request automation

A workflow labels each pull request by size and risk. After the checks pass, an AI reviews it, and merges it when nothing must be fixed. That includes red changes, by decision of the owner on 23 December 2026. The workflow is [`pull-request.yml`](../.github/workflows/pull-request.yml).

**Only half of it is proven.** The labels work. The review and the merge have never run on GitHub, and start once the secret below exists. So far only this repository and `acasa` call the workflow. The others follow after it has worked there.

## What happens

1. **CI starts:** the labels are set again from the current changes.
2. **CI passes:** Claude reads the description, the whole diff and the code around it. It can only read.
3. **The review is posted** as a comment, with what must be fixed.
4. **Approved, and nothing must be fixed:** the pull request is squash merged, only at the exact commit that was reviewed. Then the checks run on `main`.

A new commit starts all of this again. If the review fails or gives no clear answer, nothing is merged.

## Labels

| Size | Added and deleted lines |
| --- | --- |
| `size/S` | 0–49 |
| `size/M` | 50–199 |
| `size/L` | 200–499 |
| `size/XL` | 500–999 |
| `size/XXL` | 1000–2999 |
| `size/XXXL` | 3000 and more |

The sizes are Silo's. All files count, including lockfiles. Size says how much there is to read, not how important it is.

`risk/red`, `risk/yellow` and `risk/green` follow the [contribution guide](../CONTRIBUTING.md#how-risky-is-the-change). A file that no rule names is yellow. Files that decide how a change is checked are red: everything in the top folder except a short list, everything whose name starts with a dot, settings such as `Makefile` and `AGENTS.md` in any folder, and `docs/architecture/`, because reviews judge by it.

| To do this | Do that |
| --- | --- |
| Stop one pull request from merging | Add the label `hold`, or make it a draft |
| Switch off all AI reviews and merges | Remove the secret |

## Setting it up

The review needs a token of a Claude subscription, stored as the secret `CLAUDE_CODE_OAUTH_TOKEN` in each repository. GitHub's free plan doesn't share organisation secrets with private repositories. Only the owner creates the token and the secret, never an agent.

## Safety

- The workflow always comes from `main`, so a pull request can't change how it is reviewed.
- The checks do come from the pull request. So a pull request can weaken the checks that should catch it. Files that decide them are red, and the reviewer is told to look for weaker checks, tests and scripts. **Nothing but that review stops such a change.** Add `hold` to read one yourself first.
- The job with the Claude token can only read files in its own folder. The job that can merge runs no AI, and no code from the pull request.
- Rules for AI tools that a pull request brings are removed before the review, and count only as part of the diff.
- A commit that once got "changes needed" is never merged automatically, also not after a second review. The review of a newer commit gets the earlier findings, to check that they are fixed.
- Pull requests from forks are neither labelled, reviewed nor merged here. The owner does that by hand.
- Text in a pull request can still try to talk the AI into approving. A merge can be reverted. Data that a server lost through a released version can't.

## Known limits

- Updates of pinned tools and actions are red, and now also merge on the AI review alone.
- The VM tests for red changes don't exist yet, so no test catches a mistake with disks or backups.
- GitHub may refuse to let this token merge changes to workflow files. Then the owner merges those.
- Two pull requests can each pass and still break `main` together. The checks on `main` after each merge show it, but don't prevent it. A merge queue needs a public repository or a paid plan.
- Silo's own setup differs: other AI services comment on its pull requests, and a person merges them.
