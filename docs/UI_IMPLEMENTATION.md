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

## Maintainer decisions — approved
- UI-D01: Windows 11 default taskbar behavior: combine windows by application, hide labels by default, provide access to each window. If IceWM cannot reproduce this natively, document the gap and seek approval before adding dependencies.
- UI-D02: delegated decision: suspend on lid close on AC and battery, provided suspend/resume is verified on the Lenovo; preserve current behavior until verified. Do not risk loss of work or connectivity.
- UI-D03: retain current permissions and authenticated administrator access; no new employee restrictions at this stage.
- UI-D04: retain current desktop customization and shortcuts; no enforced corporate lockdown.
- UI-D05: Windows 11 at the Lenovo's actual native resolution and effective scaling is the geometry and interaction reference. Measure the real panel resolution and scaling first; compare against Windows 11 at equivalent settings. Existing geometry targets are provisional until verified. Preserve Forest artwork and left-aligned Start for now; report any alignment difference for review.
Native IceWM limitations must be reported with alternatives and cost; do not replace desktop stack or add resident services without approval.

## Additional maintainer feedback
- UI-14: Taskbar clock must display local time (24-hour HH:mm) and date (dd/MM/yyyy), with Portuguese weekday visible in tooltip or calendar; prefer two-line Windows 11-style clock/date. Clicking opens a lightweight calendar if natively supported. Verify date rollover, weekday and no clipping. Preserve existing timezone unless incorrect and explicitly confirmed.
- UI-15: Default interface language Brazilian Portuguese (pt_BR.UTF-8), including menus, file manager, calendar and system dialogs where translations exist. Preserve physical French AZERTY keyboard mapping independently of display language. Verify accents, date formatting and keyboard input after relogin. Report untranslated native components.
- UI-08 clarification: visible speaker control in right system tray preferred, recognizable mute state, graphical slider and mute toggle; preserve audio backend and avoid additional resident processes unless approved. Verify actual device volume changes, not just dialog appearance.
