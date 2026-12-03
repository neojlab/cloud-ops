# GitHub Org Rename — Requirements

Status: confirmed by the user 2026-12-03.
Related: [identity-migration-requirements.md](identity-migration-requirements.md) (R9, R10).

## Goal

Rename the GitHub organization `boguan-eng` to `neojlab` without losing the review gate
(R10: CODEOWNERS review on `main`) or the Cloud Build pipeline. The reason is not data leakage.

## Decision

Option A (user, 2026-12-03): use `neojlab`. The org name then shows the Cloud Identity domain
and part of the project prefix. This is accepted. Access is still protected by 2SV and IAM,
public buckets and public Cloud SQL IPs are blocked by org policy, and R9-1 is amended (R4).

## Requirements

| # | Requirement | Acceptance |
|---|---|---|
| R1 | The GitHub org is renamed from `boguan-eng` to `neojlab` (the user does this in the GitHub UI) | `api.github.com/users/neojlab` returns 200 |
| R2 | `.github/CODEOWNERS` refers to `@neojlab/iac-reviewers`, merged through a reviewed PR on the day of the rename | A test PR that changes `stages/` requests a review from `iac-reviewers` and cannot be merged without its approval |
| R3 | Stage 0 `github_repo_uri` (git-ignored tfvars) points to the new URL; an admin runs plan locally, the plan is reviewed, then applied | The plan is reviewed for replaced resources before apply; after apply, the Cloud Build plan check runs on a PR that changes `stages/` |
| R4 | R9-1 in identity-migration-requirements.md is amended: the GitHub org name may show the domain and part of the prefix, with the decision, date and reason | Doc diff |
| R5 | Local git remotes of `cloud-ops` and `nex-stream` use the new URL | `git remote -v` |

Out of scope: rewriting history (old commits keep `boguan-eng`).

## Known risks

- Between the rename and the CODEOWNERS merge, the old team reference is invalid and ignored,
  so only "1 approval" is enforced. Keep this window short and merge no other PR during it.
- A changed `remote_uri` may replace the Cloud Build repository and triggers (not verified;
  the plan shows it). It is also not verified whether Cloud Build keeps working through
  GitHub's redirect before R3 is done.
- R3 needs an admin login on the local machine. The admin credentials are revoked again afterwards.
