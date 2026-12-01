#!/usr/bin/env bash
# Undo scripts/optimize.sh: restore removed apps and default animation speed.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_FILE="$SCRIPT_DIR/removed-packages.log"
PKG_FILE="$SCRIPT_DIR/packages.txt"

command -v adb >/dev/null || { echo "adb not found." >&2; exit 1; }

echo "== Animation speed back to 1x =="
for key in window_animation_scale transition_animation_scale animator_duration_scale; do
  adb shell settings put global "$key" 1
done

# Prefer the log of what was actually removed; fall back to the full list.
if [[ -s $LOG_FILE ]]; then src="$LOG_FILE"; else src="$PKG_FILE"; fi
echo "== Restoring apps listed in $(basename "$src") =="
sed -e 's/#.*//' -e 's/[[:space:]]//g' "$src" | sort -u | while read -r pkg; do
  [[ -z $pkg ]] && continue
  if adb shell cmd package install-existing "$pkg" 2>/dev/null | grep -q "installed for user"; then
    echo "  restored $pkg"
  fi
done
[[ -s $LOG_FILE ]] && mv "$LOG_FILE" "$LOG_FILE.restored"
echo "Done."
