# Pull request automation

A workflow labels each pull request by size and risk. After the checks pass, an AI reviews it, and merges it when nothing must be fixed. Red changes are reviewed too, but the owner merges them. The workflow is [`pull-request.yml`](../.github/workflows/pull-request.yml).

**Not proven yet.** It has never run on GitHub. The review and the merge start once the secret below exists. So far only this repository calls the workflow. The others follow after it has worked here.

## What happens

1. **CI starts:** the labels are set again from the current changes.
2. **CI passes:** Claude reads the description, the whole diff and the code around it. It can only read.
3. **The review is posted** as a comment, with what must be fixed.
4. **Approved, and green or yellow:** the pull request is squash merged, only at the exact commit that was reviewed. Then the checks run on `main`.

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
- The checks do come from the pull request. That is why files that decide them are red, and never merged automatically. Scripts in `package.json` and the tests themselves are the exception, so the reviewer is told to look at those.
- The job with the Claude token can only read files in its own folder. The job that can merge runs no AI, and no code from the pull request.
- Rules for AI tools that a pull request brings are removed before the review, and count only as part of the diff.
- A commit that once got "changes needed" is never merged automatically, also not after a second review. The review of a newer commit gets the earlier findings, to check that they are fixed.
- Pull requests from forks are neither labelled, reviewed nor merged here. The owner does that by hand.
- Text in a pull request can still try to talk the AI into approving. Red changes are out of its reach, and any other merge can be reverted.

## Known limits

- Updates of pinned tools and actions are red, so the owner merges those too.
- Two pull requests can each pass and still break `main` together. The checks on `main` after each merge show it, but don't prevent it. A merge queue needs a public repository or a paid plan.
- Silo's own setup differs: other AI services comment on its pull requests, and a person merges them.
