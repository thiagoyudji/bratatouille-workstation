#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -s "$ice/theme"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/forest-interface.XXXXXX")
for p in "$ice/theme" "$ice/preferences" "$ice/prefoverride" "$ice/themes/BratatouilleUnified" "$HOME/.config/gtk-3.0/gtk.css"; do
 [[ ! -e "$p" ]] || cp -a --parents "$p" "$backup"
done
python3 - "$ice" <<'PY'
from pathlib import Path
import re,sys,shutil
ice=Path(sys.argv[1])
source=ice/'themes/BratatouilleOlive'
if not source.is_dir(): source=ice/'themes/BratatouilleForest'
target=ice/'themes/BratatouilleUnified'
shutil.copytree(source,target,dirs_exist_ok=True)
def update(p,values):
    old=p.read_text().splitlines() if p.exists() else []
    old=[l for l in old if not any(re.match(r'^\s*'+re.escape(k)+r'\s*=',l) for k in values)]
    p.write_text('\n'.join(old+[f'{k}={v}' for k,v in values.items()])+'\n')
colors={'ColorDefaultTaskBar':'#303B2E','ColorNormalTaskBarApp':'#303B2E','ColorNormalTaskBarAppText':'#EAE5D9','ColorActiveTaskBarApp':'#899574','ColorActiveTaskBarAppText':'#151A15','ColorMinimizedTaskBarApp':'#202820','ColorMinimizedTaskBarAppText':'#EAE5D9','ColorNormalMenu':'#202820','ColorNormalMenuItemText':'#EAE5D9','ColorActiveMenuItem':'#899574','ColorActiveMenuItemText':'#151A15','ColorToolTip':'#303B2E','ColorToolTipText':'#EAE5D9'}
opts={k:f'"{v}"' for k,v in colors.items()}
opts['Look']='flat'
update(target/'default.theme',opts)
update(ice/'prefoverride',{**opts,'TaskBarShowShowDesktopButton':'0'})
update(ice/'preferences',{'TaskBarShowShowDesktopButton':'0'})
(ice/'theme').write_text('Theme="BratatouilleUnified/default.theme"\n')
p=Path.home()/'.config/gtk-3.0/gtk.css'
p.parent.mkdir(parents=True,exist_ok=True)
old=p.read_text() if p.exists() else ''
old=re.sub(r'/\* Bratatouille 023 begin \*/.*?/\* Bratatouille 023 end \*/','',old,flags=re.S)
p.write_text(old.rstrip()+'''
/* Bratatouille 023 begin */
@define-color theme_bg_color #303B2E;
@define-color theme_fg_color #EAE5D9;
@define-color theme_base_color #202820;
@define-color theme_text_color #EAE5D9;
@define-color theme_selected_bg_color #899574;
@define-color theme_selected_fg_color #151A15;
@define-color borders #414B36;
window, .background { background-color: #303B2E; color: #EAE5D9; }
treeview.view, iconview.view { background-color: #202820; color: #EAE5D9; }
treeview.view:selected, iconview.view:selected { background-color: #899574; color: #151A15; }
tooltip { background-color: #303B2E; color: #EAE5D9; }
/* Bratatouille 023 end */
''')
PY
echo "Backup: $backup"
