# V9
Base: master @ ec5e3de8d10f2eecff0177526c5fa3b63bde1bf6
- 024_native_clock.sh: native clock/date and tooltip; backups and native key preflight. No new dependencies.
- Visual lab executes 024 twice before candidate screenshots.
- V8 hardware review pending by maintainer exception; any reported regression blocks V9 merge.
- Pending: CI, screenshot review, Lenovo review, Portuguese locale, two-line clock, volume, grouping and login. Not ready for installation.
- After authorization: git switch V9 && git pull --ff-only && bash install.sh

- 025_graphical_volume.sh: graphical mixer, dependency pavucontrol, backup and repeatability check. Requires working Pulse-compatible audio server.
- 024 commit CI passed: quality 49501788422, visual 49501788487; 025 CI pending.
- V8 hardware feedback: unreadable taskbar text, distorted start icon, volume left and no sound, unmanaged Wi-Fi, visible backups/repo, blue folder icons and network menu selection, battery styling. V10 corrective scope per maintainer; V9 merge still requires explicit approval.
