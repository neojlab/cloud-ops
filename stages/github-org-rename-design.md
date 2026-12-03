# GitHub Org Rename — Design

Status: confirmed by the user 2026-12-03.
Requirements: [github-org-rename-requirements.md](github-org-rename-requirements.md).

## 1. One PR, opened before the rename

- Commit (a) docs: requirements, design, tasks and the R9-1 exception.
- Commit (b): `.github/CODEOWNERS` → `@neojlab/iac-reviewers`.
- GitHub picks code owners from the CODEOWNERS file of the **base** branch. The PR is therefore
  opened and approved by the current `@boguan-eng/iac-reviewers` before the rename, and
  merged right after the rename. The window without a CODEOWNERS gate (R2 risk) is only
  the time between the rename and the merge.

## 2. Cloud Build (R3)

- `github_repo_uri` lives in the git-ignored stage 0 tfvars and is changed locally.
- An admin logs in locally and runs `tofu plan` in stage 0. The main agent reviews the plan
  for replaced resources (`google_cloudbuildv2_repository`, triggers) before the admin applies.
  The main agent does not use admin credentials. Admin credentials are revoked afterwards.

## 3. Acceptance through the public GitHub API

The repo is public, so `curl` without auth is enough (`gh` is not installed):

| Check | Endpoint |
|---|---|
| Org exists under the new name | `users/neojlab` → 200 |
| Code owners requested | `repos/neojlab/cloud-ops/pulls/<n>/requested_reviewers` → team `iac-reviewers` |
| Merge blocked without approval | `repos/neojlab/cloud-ops/pulls/<n>` → `mergeable_state` = `blocked` |
| Cloud Build plan check ran | `repos/neojlab/cloud-ops/commits/<sha>/check-runs` |

The test PR changes only a comment under `stages/` and is closed without merge.
