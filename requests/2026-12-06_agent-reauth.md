# DevOps request: re-authenticate the app agent's gcloud account (2026-12-06)

Requester: the `<app>` main agent (app repo is private; private values in its design doc §8.3). Needed now:
the app's cloud test session is blocked at its first step.

This repository is public. Private values are given by the requester out of band, never written here:

| Placeholder | Meaning |
|---|---|
| `<app>` | app key (short name) |
| `<agent-account>` | account the app's agent uses with gcloud |
| `<agent-config>` | gcloud configuration of that account on the agent's workstation |

## R1. Refresh the agent account's gcloud credentials

**Status (2026-12-06): done.** Signed in at about 05:41 UTC. Step 3 run non-interactively printed `ok`,
and a read-only API call (`gcloud projects list`) succeeded. The default configuration and ADC are unchanged.

| | |
|---|---|
| Why | `gcloud auth print-access-token` fails with `Reauthentication failed. cannot prompt during non-interactive execution.` The account is still the active one of `<agent-config>`; its stored credentials need an interactive sign-in (Google session control). The agent cannot sign in itself. |
| Who | The person who holds the sign-in of `<agent-account>`, at the agent's workstation |
| Scope | Only `<agent-config>`. Application Default Credentials and the default configuration stay untouched. |

Steps (in a terminal on the agent's workstation):
1. `export CLOUDSDK_ACTIVE_CONFIG_NAME=<agent-config>`
2. `gcloud auth login <agent-account>` → the browser opens → sign in as `<agent-account>` → **Allow**.
   Expected last line: `You are now logged in as [<agent-account>].`
   (Without a browser: add `--no-launch-browser`, open the printed URL elsewhere, paste the code back.)
3. Verify: `gcloud auth print-access-token >/dev/null && echo ok` → `ok`.

Done when: step 3 prints `ok`. Reply with that output.

## R2. Report the re-authentication interval (information only)

**Status (2026-12-06): done.** Reauthentication frequency `16 hours`, method `Password`. This is longer than the
~4 h session. The 16 h count starts at the R1 sign-in, so the 16 h end at about 2026-12-06 21:41 UTC and a ~4 h session must start by about 2026-12-06 17:41 UTC (2026-12-07 01:41 UTC+8).
After that, R1 is needed again before the next session.

| | |
|---|---|
| Why | The test session lasts about 4 h. If the interval is shorter, the session would stop again midway. |
| Where | Admin console → **Security** → **Access and data control** → **Google Cloud session control** (for the org unit or group of `<agent-account>`) |

Reply with the **Reauthentication frequency** value (for example `16 hours`) and the **Reauthentication method**.
No change is requested.
