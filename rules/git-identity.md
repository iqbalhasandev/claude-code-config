# Git Identity and GitHub Account — Personal Work

Applies to every project and session, except work for Shomvob.

- GitHub account: `iqbalhasandev` (`gh auth switch --user iqbalhasandev` before any `gh` or push; switch back only if asked).
- Commit author: `IQBAL HASAN`, email `{{PERSONAL_EMAIL}}` (pass `-c user.name=... -c user.email=...` or set it in the repo config).
- Shomvob work is the only exception: it uses `{{WORK_EMAIL}}` and the `iqbal-shomvob` account.
- Releases: publish a proper GitHub release per version (`gh release create vN` with notes and the artifact attached), not only a tag.

Reason: the user was annoyed that a repo was pushed under the wrong account and email.
