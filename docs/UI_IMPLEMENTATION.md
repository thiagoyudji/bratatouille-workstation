# UI implementation contract
Normative terms MUST, MUST NOT and SHOULD apply to every agent. DESIGN_SYSTEM.md defines geometry and colors. This document defines behavior and evidence. Conflicts: stop and ask maintainer; latest explicit maintainer approval overrides older design prose. Do not change frozen migrations.

## Requirements
| ID | Required behavior | Acceptance |
|---|---|---|
| UI-01 | Bottom full-width taskbar, Start left, pinned files/browser, running tasks, system tray right | Screenshot with two running windows; measure bounds against DESIGN_SYSTEM |
| UI-02 | Active task sage/deep, inactive olive/cream, no blank controls or white bevel | Switch Alt+Tab; verify both states and contrast >=4.5:1 |
| UI-03 | Start menu opens by click and Super; work tools first, Ferramentas with recognizable icons | Open menu and submenu; every entry resolves actual icon and launches intended action |
| UI-04 | Minimize, maximize/restore, close on right; double-click titlebar maximizes/restores | Exercise each control; verify no invisible hit areas |
| UI-05 | Super+E files, Super+D desktop, Alt+Tab switching; Super+R focused graphical run dialog | Test each shortcut; Escape dismisses dialog without running anything |
| UI-06 | PCManFM familiar back/up/address navigation, Forest selection, Portuguese personal folders | Open folder, select item, navigate back; verify existing files preserved |
| UI-07 | Original approved application icons; cream monochrome system artwork | Compare with baseline assets; no substitutions without approval |
| UI-08 | Audio opens graphical volume/mute control; no terminal or new resident service | Test on actual audio device; verify mute and restore |
| UI-09 | Network menu shows actual connectivity; no speculative interface reconfiguration | Read-only diagnosis first; verify connectivity before/after authorized changes |
| UI-10 | Login retains authentication and power controls; logo outside password panel | VM greeter screenshot, successful login and failed-password behavior |
| UI-11 | Small centered original wallpaper symbol, no desktop clock | Screenshot after login and reboot; no overlap or input interception |
| UI-12 | Firefox removes sponsored new-tab content without overwriting profiles | Test disposable existing and fresh profiles; preserve bookmarks and sessions |
| UI-13 | Hide known internal folders without deleting or relocating user data | Verify default file-manager view and repository remains usable |

## Implementation procedure
1. Read mandatory governance and actual affected code. Record installed package version and authoritative native setting names; unsupported settings are not solutions.
2. Write requirement IDs, regression test, expected screenshot and recovery steps before implementation.
3. Use new numbered migration with isolated inputs, backup, idempotence and explicit verification. Preserve authentication, network and existing user files.
4. Test disposable Debian 13 fresh and upgrade paths; run syntax, unit and integration tests. Capture baseline and candidate at identical resolution. Inspect actual screenshots, measure geometry and report discrepancies. A successful screenshot upload is not visual approval.
5. Record each requirement as PASS, FAIL, BLOCKED or NOT RUN, with evidence URL, measured values and reason. Never mark hardware checks passed from Xvfb.
6. Do not promote candidate to v0.7 before relevant laboratory evidence is reviewed. Hardware-only checks remain explicitly pending until real-device acceptance. User stays on existing release branch.

## Open decisions — do not invent policy
- UI-D01: whether taskbar buttons combine multiple windows of same app or show each window separately. Preserve current behavior pending approval.
- UI-D02: whether closing the lid suspends, locks, or does nothing on AC/battery. Preserve current behavior pending approval.
- UI-D03: whether employees may install software or change system settings beyond authenticated administrator access. Preserve existing security model.
- UI-D04: whether to allow desktop shortcuts created by employees or enforce a fixed corporate layout. Preserve user files and existing shortcuts.
- UI-D05: whether actual Windows geometry should be measured from Windows 10 or 11 and at what display scaling. Current design targets are provisional, not verified Microsoft measurements.
Native IceWM limitations must be reported with alternatives and cost; do not replace desktop stack or add resident services without approval.
