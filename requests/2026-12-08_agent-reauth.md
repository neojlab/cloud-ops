# DevOps request: re-authenticate the app agent's gcloud account again (2026-12-08)

Requester: the `<app>` main agent (app repo is private; private values in its design doc §8.3). Needed for the app's
next cloud test session; the 16 h re-authentication window of `requests/2026-12-06_agent-reauth.md` R2 has ended
(`gcloud` now answers `Reauthentication failed. cannot prompt during non-interactive execution.`).

This repository is public. Placeholders as in `requests/2026-12-06_agent-reauth.md` (`<app>`, `<agent-account>`,
`<agent-config>`); private values are given by the requester out of band.

## R1. Refresh the agent account's gcloud credentials

| | |
|---|---|
| Why | The session runs within 16 h after the sign-in: first a ~5 min check that the org domain restriction accepts a log sink writer identity on a bucket (`requests/2026-12-08_app-logging-config.md` N2), then the ~5 h test session. |
| When | When the requester is ready to start; sign in right before, so the 16 h cover the whole session. |
| Who and scope | As `requests/2026-12-06_agent-reauth.md` R1: the holder of `<agent-account>`, only `<agent-config>`; ADC and the default configuration untouched. |

Steps: `requests/2026-12-06_agent-reauth.md` R1 steps 1–3, unchanged.

Done when: step 3 prints `ok`. Reply with that output and the sign-in time (UTC).
