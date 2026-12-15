# V8 — release branch
Base: master @ 5fcac6d4b885d3a176b2ed1eed42f3575b6f42c3

- Inherited migrations 001–023; 023 visual candidate not hardware accepted.
- V8: corrected visual laboratory shell to fail on migration errors. No new dependency or migration in this commit.
- CI: pending. Hardware installation: not verified. Not ready for deployment.
- Pending: clock/date, Portuguese locale, graphical volume, grouping, login and file manager polish.
- Installation after approval: `git switch master && git pull --ff-only && bash install.sh`.

- V8 branch created from master @ 9fe60d4ab2696d55f6030bb06bf9bb5716f1d7e2. Corrected governance: PR-only workflow, no direct master commits. Checks pending.

- Mandatory Lenovo acceptance and explicit maintainer approval before merge; all release bugs must be resolved on V8 before V9. CI and hardware review pending.
