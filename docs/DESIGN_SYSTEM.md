# Forest design
Canonical design/tokens.json; CSS reference only, translate to verified native keys. Solid Forest wallpaper, original pot symbol upper right without handwritten text, left app icons, centered stacked hours Cream/minutes Sage/date below, no rectangle or overlap, behind windows and visible on desktop. Flat Olive taskbar 42px target, pot start button, files/browser, Wi-Fi/audio/battery/clock. Titlebar 34px target with visible minus/square/close, no bevels. Start menu work tools first, then browser/files/settings/all apps, lock/restart/shutdown; brand header where native supports. Login Forest with original logo, password and power, preserve authentication. Boot static pot, no delay. Terminal Deep Forest, Cream text, Sage prompt. DejaVu Sans, mono terminal. Recognizable app icons with provenance, monochrome system icons. No compositor, arbitrary gradients, animations or invisible controls. Verify native resolution and contrast.

## v0.7 override
Central clock disabled by maintainer request after failed hardware acceptance. Static branded wallpaper only; native taskbar clock remains. Any future clock must be part of wallpaper, never a window or input target.

## Mandatory workstation geometry — v0.7
Windows 11 desktop interaction at the Lenovo's actual native resolution and equivalent effective scaling is the usability reference, not a requirement to copy Microsoft artwork. The following are Bratatouille design targets at 100% scale, not measured Windows specifications. Test at 1366x768 and 1280x720, with no clipping. Native limitations must be documented, never silently substituted.
| Element | Target |
|---|---|
| Taskbar | bottom, 42 px high (40–44 acceptable), full width |
| Start hit area | 48 x 42 px, original pot centered, 24–28 px artwork |
| Pinned shortcuts | 44–48 px wide, 24 px artwork, no empty buttons |
| Running task | Windows 11-style grouped icon buttons, labels hidden by default; measure equivalent geometry; active sage with deep text |
| Tray | right aligned, 24–32 px per icon, 16–20 px artwork, clock last |
| Titlebar | 34 px high, controls at right, 40–46 px hit width where supported |
| Menu | left anchored above Start, 280–320 px wide, 36–40 px rows, 24 px icons |
| Desktop | 48 px icons, 96 x 88 px grid target, left aligned, 16 px outer margin |
| File manager | left navigation 180–220 px, toolbar 36–40 px, familiar back/up/address controls |
| Run dialog | centered, approximately 420 x 180 px, keyboard focus on input |
| Login | centered authentication panel; logo outside panel with at least 24 px clearance |

### Visual rules
Use tokens exactly: background #202820, surface #303B2E, deep #151A15, accent #899574, primary text #EAE5D9, muted #A5AD94, border #414B36. Active task uses accent with deep text; inactive uses surface with primary text. No white bevels, blue selection, yellow tooltip, empty launcher, gradients or fake Windows logo. Text contrast target 4.5:1. Preserve approved application artwork; system icons use consistent cream monochrome strokes, approximately 1.8 px at 24 px, transparent background. Menu entries must resolve real icons, including nested tools. Do not replace approved assets merely for stylistic variation. Wallpaper: centered small original pot, approximately 80 x 108 px at 1366x768; no desktop clock. Login logo must never sit behind password fields. Volume opens a simple graphical control, not a terminal. Network must preserve working connectivity; diagnose unmanaged interfaces before any change. Battery percentage and clock remain readable. File manager uses Forest selection, familiar navigation, Portuguese labels where supported, hides known internal folders without deleting user data. Preserve Super+E, Super+D, Alt+Tab, Super+R and ordinary mouse workflows.

### Evidence gate
For each change identify actual installed IceWM version and verify native keys against its documentation/source. Capture baseline and candidate at identical resolution, with two windows (active/inactive), open Start and Ferramentas, tooltip, file manager with selected item, and Run dialog. Measure actual taskbar/titlebar bounds and contrast; inspect screenshot pixels and visible controls, not just process success. Login, physical battery, audio and Wi-Fi require separate VM/hardware evidence. Record target versus measured value, screenshot artifact, pass/fail and limitations. Do not publish to v0.7 until relevant lab checks are reviewed. Never claim Windows measurements without source or direct measurement. No new resident service for cosmetic polish.

## Maintainer approval — Windows 11 reference
Measure native resolution and effective scaling on the Lenovo before finalizing geometry. Compare to Windows 11 at equivalent settings, including taskbar grouping, spacing, controls and hit targets. Existing pixel targets are provisional. Preserve Forest identity and approved icons. Suspend on lid close only after successful hardware resume validation. Existing permissions and desktop customization remain unchanged.
