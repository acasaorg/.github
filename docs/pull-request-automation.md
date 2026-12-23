# Pull request automation

Every pull request gets a size and a risk label. After its checks pass, an AI reviews it, and merges it when nothing must be fixed. The workflow is [`pull-request.yml`](../.github/workflows/pull-request.yml).

**Working today:** the labels. **Not proven yet:** the AI review and the merge. They start once the secret below exists.

## What happens

1. **CI starts:** the labels are set again from the current changes.
2. **CI passes:** Claude reads the description, the whole diff and the code around it. It can only read.
3. **The review is posted** as a comment, with what must be fixed.
4. **Approved, and nothing must be fixed:** the pull request is squash merged, only at the exact commit that was reviewed.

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

`risk/red`, `risk/yellow` and `risk/green` follow the [contribution guide](../CONTRIBUTING.md#how-risky-is-the-change).

| To do this | Do that |
| --- | --- |
| Stop one pull request from merging | Add the label `hold`, or make it a draft |
| Review again without a new commit | Run CI again |
| Switch off all AI reviews and merges | Remove the secret |

## Setting it up

The review needs a token of a Claude subscription, stored as the secret `CLAUDE_CODE_OAUTH_TOKEN` in each repository. GitHub's free plan doesn't share organisation secrets with private repositories. Only the owner creates the token and the secret, never an agent.

## Safety

- The workflow always comes from `main`, so a pull request can't change how it is reviewed.
- The job with the Claude token can only read. The job that can merge runs no AI, and no code from the pull request.
- Pull requests from forks are neither labelled, reviewed nor merged here. The owner does that by hand.
- Text in a pull request can still try to talk the AI into approving. The limits above keep the damage to that one merge, which can be reverted.

## Known limits

- A merge by this workflow doesn't start CI on `main`, because GitHub ignores events caused by its own token. The checks ran on the pull request, and run on `main` every week.
- GitHub doesn't let this token change workflow files. We expect it to refuse merging those pull requests, which leaves them to the owner.
- Silo's own setup differs: other AI services comment on its pull requests, and a person merges them.
