#!/bin/sh
set -eu

data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
install_dir="$data_dir/orbitconvert/application"
desktop_file="$data_dir/applications/com.orbitconvert.app.desktop"
gnome_extension_id="orbitconvert-donut@https://github.com/Jayant8-crypto/Donuts-Converter/releases"
gnome_extension_dir="$data_dir/gnome-shell/extensions/$gnome_extension_id"
python3 - "$data_dir" "$install_dir" <<'PY'
import pathlib
import sys

root, target = map(pathlib.Path, sys.argv[1:])
expected = root.resolve() / 'orbitconvert' / 'application'
if target.is_symlink() or target.resolve() != expected:
    raise SystemExit('Refusing to remove an installation outside its expected directory.')
if (target / '.orbitconvert-package').read_text(encoding='utf-8').strip() != 'com.orbitconvert.app':
    raise SystemExit('The directory is not an installation created by OrbitConvert.')
PY
"$install_dir/OrbitConvert" --uninstall-cleanup
if [ -f "$gnome_extension_dir/.orbitconvert-package" ] && [ "$(cat "$gnome_extension_dir/.orbitconvert-package")" = 'com.orbitconvert.app' ]; then
    if command -v gnome-extensions >/dev/null 2>&1; then
        gnome-extensions disable "$gnome_extension_id" >/dev/null 2>&1 || true
    fi
    rm -rf -- "$gnome_extension_dir"
fi
if [ -L "$HOME/.local/bin/orbitconvert" ] && [ "$(readlink "$HOME/.local/bin/orbitconvert")" = "$install_dir/orbitconvert-cli" ]; then
    rm -- "$HOME/.local/bin/orbitconvert"
fi
if [ -f "$desktop_file" ] && grep -q '^X-OrbitConvert-Managed=true$' "$desktop_file"; then
    rm -- "$desktop_file"
fi
rm -rf -- "$install_dir"
printf '%s\n' 'OrbitConvert was removed. Your settings and conversion results were kept.'
