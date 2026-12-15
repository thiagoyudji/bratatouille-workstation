# V10 corrective release
Base: master @ ec5e3de8d10f2eecff0177526c5fa3b63bde1bf6
V9 is awaiting hardware approval; rebase/integrate updated master after V9 merge before testing or merging V10. No V10 installation before V9.
- V8: unreadable taskbar text, distorted start icon, volume position and no sound, unmanaged Wi-Fi, battery appearance, visible backups and checkout, blue folder icons and menu selection.
- V9: hardware findings pending.
- 026: normalize taskbar label foreground/background in current theme and preferences; experimental, CI and hardware pending.

## V9 hardware feedback — 2026-12-15
- Clock functional, Portuguese weekday visible; reject crowded single-line layout. Target Windows reference: right-aligned two lines HH:mm and dd/MM/yyyy, padding and spacing, no clipping, preserve timezone.
- Volume UX rejected: right tray speaker, single-click compact slider and mute, advanced pavucontrol only via settings. Verify actual audio and output state; no new resident process without approval. Native IceWM feasibility and resource cost must be verified before choosing implementation.
- V9 sound playback not confirmed by this feedback. V10 fixes pending; no merge authorization.

- Integrated master f3f586519ca1bf151cad9feac23f87b76a246725 after V9 merge; 024 and 025 preserved byte-for-byte. V10 CI and hardware pending.

- 027: explicit PNG icons for Ferramentas; CI pending. 026 treated as potentially installed, immutable. Lenovo reports PulseAudio connection hangs and Firefox session recovery failure; audio diagnosis and remaining corrections pending. V10 not ready.

- Added automated configured taskbar contrast >=4.5:1 check and mandatory actual screenshot inspection gate. Rendered contrast, geometry, audio, full upgrade coverage and hardware evidence remain pending; V10 not ready.
