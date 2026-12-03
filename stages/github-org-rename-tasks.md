# GitHub Org Rename — Tasks

Design: [github-org-rename-design.md](github-org-rename-design.md).

| # | Owner | Task | Acceptance | Result |
|---|---|---|---|---|
| T1 | Main agent | Branch `chore/github-org-rename` from `origin/main` (separate worktree); docs, R9-1 exception, CODEOWNERS; pre-commit check; commit and push | Diff has only these 5 files; pre-commit check passes | |
| T2 | User | Open the PR in the GitHub UI; another `iac-reviewers` member approves; do not merge yet | API shows the approval | |
| T3 | User | Rename the org to `neojlab`, then merge the PR right away | `users/neojlab` → 200; PR merged | |
| T4 | Main agent | Local git remotes of `cloud-ops` and `nex-stream` → new URL (R5) | `git remote -v` | |
| T5 | Main agent → user | Change `github_repo_uri` in the stage 0 tfvars; admin runs plan; main agent reviews; admin applies; revoke admin credentials | No unexpected replacement; apply succeeds | |
| T6 | Main agent → user | Push a test branch that changes only a comment under `stages/`; user opens the PR | `iac-reviewers` requested, `mergeable_state` = `blocked`, Cloud Build plan check ran; PR closed without merge | |
| T7 | Main agent | `review-agent-neon` reviews the result against the requirements | Review result | |
