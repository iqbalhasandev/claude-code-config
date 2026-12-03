# Git Identity and GitHub Account

Applies to every project and session, except work for {{WORK_ORG}}.

- GitHub account: `{{PERSONAL_GH}}` (`gh auth switch --user {{PERSONAL_GH}}` before any `gh` or push; switch back only if asked).
- Commit author: `{{GIT_NAME}}`, email `{{PERSONAL_EMAIL}}` (pass `-c user.name=... -c user.email=...` or set it in the repo config).
- {{WORK_ORG}} work is the only exception: it uses `{{WORK_EMAIL}}` and the `{{WORK_GH}}` account.
- Releases: publish a proper GitHub release per version (`gh release create vN` with notes and the artifact attached), not only a tag.
- A line whose placeholder is still unfilled (no work account, for example) does not apply.

Reason: the user was annoyed that a repo was pushed under the wrong account and email.
