# DevOps request: app non-prod project and verification cleanup (2026-12-03)

Requester: the `<app>` main agent (app repo is private; see its design doc §8.3). Needed before the app's
first cloud test. Items are independent unless stated.

This repository is public. The private values below are given by the requester out of band
(the app repo's design §8.3 table), never written here:

| Placeholder | Meaning |
|---|---|
| `<app>` | app key (short name) |
| `<verification-project>` | ID of the app's finished verification project |
| `<agent-account>` | account the app's agent uses with gcloud |

Roles follow the `cloud-ops` operating model: **Admin** (`gcp-admins`: Cloud Identity groups,
tfvars), **DevOps** (opens `cloud-ops` PRs), **Reviewer** (`iac-reviewers`, not the PR author).
Other `<...>` values (`<prefix>`, `<domain>`, `<STATE_BUCKET>`) are the usual stage values.

## R1. Delete the app's verification project

**Status (2026-12-05): closed without deletion.** No known account can access the project, and it
is not linked to the org billing account (read from the billing side by an admin). It is outside
the organization and costs the organization nothing, so it is left as is.

| | |
|---|---|
| Why | The app's CDN / player verification is finished; all its resources were deleted on 2026-12-02. Only the empty project remains. |
| Project ID | `<verification-project>` |
| Who | Any account with `resourcemanager.projects.delete` on it (its owner) |

Steps:
1. Confirm it is the right project and empty of billable resources:
   `gcloud projects describe <verification-project>` (expect `lifecycleState: ACTIVE`), then
   Console → select the project → **Billing** → **Reports**: no cost after 2026-12-03.
2. Delete: `gcloud projects delete <verification-project>` → answer `Y`.
   (Console alternative: **IAM & Admin** → **Settings** → **Shut down** → type the project ID.)
3. Verify: `gcloud projects describe <verification-project> --format='value(lifecycleState)'`
   prints `DELETE_REQUESTED` (the project is removed permanently after 30 days; no charges meanwhile).

Done when: step 3 output is `DELETE_REQUESTED`. Reply with that output.

## R2. Create the app non-prod project (`cloud-ops` stage 2 `app_projects`)

| | |
|---|---|
| Why | Non-prod infrastructure of the app is applied directly (no PR) by a deployer group with roles on this project only (app design §8.3). |
| Code | `cloud-ops` branch `feat/app-projects` (pushed, 1 commit, no conflict with `main`) |
| Result | Project `<prefix>-<app>-nonprod` under the `nonprod` folder |

Steps (in this order; the PR plan reads tfvars from the state bucket, so step 2 comes before step 3):

1. **Admin — Cloud Identity group.** Admin console → **Directory** → **Groups** → **Create group**:
   name `gcp-<app>-deployers`, email `gcp-<app>-deployers@<domain>`, access type
   *Restricted* (only managers add members). **Add members** → the agent account
   `<agent-account>`.
2. **Admin — tfvars.** Download, edit, upload the stage 2 tfvars:
   ```bash
   gcloud storage cp gs://<STATE_BUCKET>/tfvars/2-environments/terraform.tfvars .
   # append the block below, then:
   gcloud storage cp terraform.tfvars gs://<STATE_BUCKET>/tfvars/2-environments/terraform.tfvars
   rm terraform.tfvars
   ```
   ```hcl
   app_projects = {
     <app> = {
       env            = "nonprod"
       deployer_group = "gcp-<app>-deployers@<domain>"
       deployer_roles = [
         "roles/container.admin", "roles/compute.admin", "roles/cloudsql.admin",
         "roles/servicenetworking.networksAdmin", "roles/artifactregistry.admin",
         "roles/secretmanager.admin", "roles/certificatemanager.owner", "roles/storage.admin",
         "roles/iam.serviceAccountAdmin", "roles/iam.serviceAccountUser",
         "roles/resourcemanager.projectIamAdmin", "roles/serviceusage.serviceUsageAdmin",
         "roles/logging.viewer", "roles/monitoring.viewer",
       ]
       services = [
         "container.googleapis.com", "compute.googleapis.com", "sqladmin.googleapis.com",
         "servicenetworking.googleapis.com", "artifactregistry.googleapis.com",
         "secretmanager.googleapis.com", "certificatemanager.googleapis.com", "iam.googleapis.com",
         "iamcredentials.googleapis.com", "cloudresourcemanager.googleapis.com",
         "storage.googleapis.com",
       ]
     }
   }
   ```
   Until step 5, the daily `2-environments-check` on `main` may warn about the undeclared
   variable `app_projects`; that is expected.
3. **DevOps — open the PR** (runbook `cloud-ops/runbooks/ops/change-via-pr.md` §2): GitHub →
   `cloud-ops` → **Pull requests** → **New pull request** → base `main`, compare
   `feat/app-projects` → title `feat(stage2): add per-app projects with a deployer group` →
   description: what/why from the commit message and
   `Expected plan: 29 to add, 0 to change, 0 to destroy`
   (1 project, 13 services, 14 IAM members, 1 owner removal) → **Create pull request**.
   Run the public-exposure check of that runbook on the PR's check runs.
4. **Reviewer — review.** Read the diff and the `2-environments-plan` log in Cloud Build; the plan
   must match the expected line → **Approve**.
5. **Merge** (create a merge commit) → wait for `2-environments-apply` **Success** → run
   `2-environments-check` (runbook `run-checks.md`): no diff.
6. **Verify** (any devops member):
   ```bash
   gcloud projects describe <prefix>-<app>-nonprod --format='value(parent.id,lifecycleState)'
   gcloud projects get-iam-policy <prefix>-<app>-nonprod \
     --flatten='bindings[].members' --filter='bindings.members:gcp-<app>-deployers' \
     --format='value(bindings.role)' | wc -l        # expect 14
   ```

Done when: step 6 shows the `nonprod` folder ID, `ACTIVE`, and 14. Reply with the project ID.

## Not requested from DevOps

The app's DNS-provider token is not a GCP item: the app owner creates it and hands it to the app's
agent, which stores it in Secret Manager of the new project with the deployer group's roles.
