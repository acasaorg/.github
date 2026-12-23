# Issues

How work is described, sorted and chosen, for everybody who reports something or builds something.

## How important is it?

Every issue gets one priority. The form asks about the damage, and the label follows from the answer.

| Label | Meaning | Goal |
| --- | --- | --- |
| `P0` | Data loss, a security hole, or servers that don't start | Work stops until it is fixed. Bad versions are withdrawn the same day |
| `P1` | A main feature is broken with no way around it | Next release |
| `P2` | Broken, but there is a way around it | Planned |
| `P3` | Small or cosmetic | When someone is in that area |

**Area labels** match the folders in `acasa`: `storage`, `files`, `apps`, `backup`, `remote`, `accounts`, `web`, `updates`.

## Which form?

There are no blank issues. The forms are bug report, app request, app update problem and feature. The bug form asks for the output of `acasa diag`, which removes private details.

- **Ideas go to Discussions.** An idea becomes an issue only when the owner labels it `accepted`.
- **Security problems** are reported privately through GitHub's security tab, never as a public issue. See the [security policy](../SECURITY.md).

## From idea to code

People and agents build features in the same way:

1. **One issue per feature,** on the feature form: the goal, what is out of scope, how it can fail and how we know it works.
2. **The owner labels it `accepted`.** For risky areas, such as disks, backups, accounts and updates, a full design is written in `docs/design/` and agreed before any code.
3. **Small pull requests** build it, and change the architecture doc at the same time.
4. **Another AI run reviews them** than the one that wrote them.

Don't write detailed designs for features that come much later. They go stale, and agents follow them even when they are wrong.

## Not yet

- Labels are set by hand.
- Discussions are off.
- **One project board** for all repositories: Inbox, Accepted, In progress, Review, Done. At most three items in progress.
- **An agent that sorts the inbox daily.** It suggests labels, finds duplicates and asks for missing details. It has no right to close anything or change code.
