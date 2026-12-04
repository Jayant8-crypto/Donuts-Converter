#!/bin/sh
set -eu

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
install_dir="$HOME/Applications/OrbitConvert.app"
bin_dir="$HOME/.local/bin"
if [ -e "$install_dir" ] || [ -L "$install_dir" ]; then
    printf '%s\n' "An installation already exists at $install_dir. Run uninstall.sh first."
    exit 1
fi
# A orbitconvert link left by an earlier OrbitConvert whose app is gone (moved to the Trash instead of uninstall.sh) is replaced.
# Anything else at that path isn't ours and stays.
stale_link=false
if [ -L "$bin_dir/orbitconvert" ] && [ ! -e "$bin_dir/orbitconvert" ]; then
    case $(readlink "$bin_dir/orbitconvert") in
        */OrbitConvert.app/Contents/MacOS/orbitconvert-cli) stale_link=true ;;
    esac
fi
if [ "$stale_link" = false ] && { [ -e "$bin_dir/orbitconvert" ] || [ -L "$bin_dir/orbitconvert" ]; }; then
    printf '%s\n' "$bin_dir/orbitconvert already exists. Remove or rename it before installing OrbitConvert."
    exit 1
fi
test -x "$source_dir/OrbitConvert.app/Contents/MacOS/OrbitConvert"
mkdir -p "$HOME/Applications" "$bin_dir"
/usr/bin/ditto "$source_dir/OrbitConvert.app" "$install_dir"
# ditto keeps the download's quarantine flag: macOS would then start OrbitConvert from a translocated copy and could stop
# the orbitconvert command without a word (#316).
/usr/bin/xattr -dr com.apple.quarantine "$install_dir" 2>/dev/null || true
if [ "$stale_link" = true ]; then
    rm -f -- "$bin_dir/orbitconvert"
    printf '%s\n' "Replaced the orbitconvert link left by an earlier installation."
fi
ln -s "$install_dir/Contents/MacOS/orbitconvert-cli" "$bin_dir/orbitconvert"
printf '%s\n' "Installed $install_dir" "CLI: $bin_dir/orbitconvert (add $bin_dir to PATH if needed)."
printf '%s\n' 'Open OrbitConvert from Applications. Grant Accessibility and Finder Automation access when requested.'
printf '%s\n' 'If OrbitConvert is already listed and switched on under Accessibility, remove it with the - button and add it again with +.'
