# DevOps request: re-authenticate the app agent's gcloud account (2026-12-17)

Requester: the `<app>` main agent (app repo is private; private values in its design doc §8.3). Needed for the app's
next cloud session; the 16 h re-authentication window of `requests/2026-12-08_agent-reauth.md` has ended (`gcloud`
now answers `Reauthentication failed. cannot prompt during non-interactive execution.`).

This repository is public. Placeholders as in `requests/2026-12-06_agent-reauth.md` (`<app>`, `<agent-account>`,
`<agent-config>`); private values are given by the requester out of band.

## R1. Refresh the agent account's gcloud credentials

**Status (2026-12-18): done.** Signed in at about 03:35 UTC; the agent's non-interactive token check printed `ok`
and the session (Cloud Armor apply, verification, teardown) completed.

| | |
|---|---|
| Why | The session (about 3 h) adds a Cloud Armor backend security policy (per-client-address rate-based ban) to the app's non-prod ingest load balancer and checks that a connection flood from one address is stopped while a normal encoder and other addresses are not. |
| When | When the requester is ready to start; sign in right before, so the 16 h cover the whole session. |
| Who and scope | As `requests/2026-12-06_agent-reauth.md` R1: the holder of `<agent-account>`, only `<agent-config>`; ADC and the default configuration untouched. |

Steps: `requests/2026-12-06_agent-reauth.md` R1 steps 1–3, unchanged.

Done when: step 3 prints `ok`. Reply with that output and the sign-in time (UTC).

## R2. (only if the session reports it) Cloud Armor role

**Status (2026-12-18): not needed.** The policy was created and destroyed with the agent's existing roles.

If applying the policy fails with a permission error, grant the agent account the predefined role
`roles/compute.securityAdmin` on the app's non-prod project (or apply the requester's Terraform change yourself).
The requester states the exact error in the reply thread before this is needed.
