# GitHub Org Rename — Tasks

Design: [github-org-rename-design.md](github-org-rename-design.md).

| # | Owner | Task | Acceptance | Result |
|---|---|---|---|---|
| T1 | Main agent | Branch `chore/github-org-rename` from `origin/main` (separate worktree); docs, R9-1 exception, CODEOWNERS; pre-commit check; commit and push | Diff has only these 5 files; pre-commit check passes | PASS 2026-12-03: 5 files (+88/−2), commits 448de95 (docs) and 1f5cbc0 (CODEOWNERS), noreply author email, pre-commit check passed |
| T2 | User | Open the PR in the GitHub UI; another `iac-reviewers` member approves; do not merge yet | API shows the approval | PASS: PR #31 approved by a reviewer other than the author on the head commit; `mergeable_state` = `clean` before the rename |
| T3 | User | Rename the org to `neojlab`, then merge the PR right away | `users/neojlab` → 200; PR merged | PASS: `users/neojlab` 200, old name 404; PR #31 merged (a80e113); `main` CODEOWNERS = `@neojlab/iac-reviewers`; old repo URL redirects (301) |
| T4 | Main agent | Local git remotes of `cloud-ops` and `nex-stream` → new URL (R5) | `git remote -v` | PASS after review fix: both the fetch URL and the separate push URL (`pushurl`) of both repos point to `neojlab`; `cloud-ops` reachable over HTTPS and SSH. `nex-stream` has no copy on GitHub reachable from this machine (old and new URL both "not found", never fetched), so only the URL change is checked |
| T5 | Main agent → user | Change `github_repo_uri` in the stage 0 tfvars; admin runs plan; main agent reviews; admin applies; revoke admin credentials | No unexpected replacement; apply succeeds | PASS: plan replaced only `google_cloudbuildv2_repository` (`remote_uri` forces replacement); the 12 triggers changed only their repository reference; apply "1 added, 0 changed, 1 destroyed"; re-plan "No changes"; admin credentials revoked on the local machine afterwards |
| T6 | Main agent → user | Push a test branch that changes only a comment under `stages/`; user opens the PR | `iac-reviewers` requested, `mergeable_state` = `blocked`, Cloud Build plan check ran; PR closed without merge | PASS: PR #32 requested team `iac-reviewers`; Cloud Build `1-org-plan` succeeded. Anonymous API showed `clean`, so the UI is the evidence: org member (author) sees "Merging is blocked — Waiting on code owner review", merge button disabled, no bypass; org owner sees the designed bypass. PR closed without merge, branch deleted |
| T7 | Main agent | `review-agent-neon` reviews the result against the requirements | Review result | PASS after fix: 1 blocker (old push URL, fixed in T4); should-fix items recorded here; 2 nits not changed (no effect on correctness) |

Known fact found during T6: Cloud Build check-run names on public PRs include the seed project ID.
This existed before the rename and is not handled here.
