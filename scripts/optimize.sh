#!/usr/bin/env bash
# Performance tune-up for a Samsung Galaxy Tab A11+ over ADB.
#
# Usage:
#   ./scripts/optimize.sh            # dry run: shows what it would do, changes nothing
#   ./scripts/optimize.sh --apply    # makes the changes
#
# Everything here can be undone with ./scripts/restore.sh.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PKG_FILE="$SCRIPT_DIR/packages.txt"
LOG_FILE="$SCRIPT_DIR/removed-packages.log"
ANIM_SCALE="0.5"

APPLY=0
case "${1:-}" in
  --apply) APPLY=1 ;;
  "") ;;
  *) echo "Usage: $0 [--apply]" >&2; exit 2 ;;
esac

run() {
  if [[ $APPLY -eq 1 ]]; then
    adb shell "$@"
  else
    echo "  [dry run] adb shell $*"
  fi
}

command -v adb >/dev/null || { echo "adb not found. Install Android platform-tools first (see README)." >&2; exit 1; }

devices=$(adb devices | awk 'NR>1 && $2=="device"' | wc -l)
if [[ $devices -ne 1 ]]; then
  echo "Expected exactly 1 authorized device, found $devices." >&2
  echo "Plug the tablet in, enable USB debugging, and accept the prompt on screen." >&2
  exit 1
fi

model=$(adb shell getprop ro.product.model | tr -d '\r')
android=$(adb shell getprop ro.build.version.release | tr -d '\r')
echo "Connected: $model (Android $android)"
if [[ $model != SM-X23* ]]; then
  echo "Warning: $model doesn't look like a Galaxy Tab A11+ (SM-X23x). Review packages.txt before applying." >&2
fi
[[ $APPLY -eq 1 ]] || echo "DRY RUN: nothing will change. Re-run with --apply to make these changes."

echo
echo "== 1. Faster animations (scale $ANIM_SCALE) =="
for key in window_animation_scale transition_animation_scale animator_duration_scale; do
  run settings put global "$key" "$ANIM_SCALE"
done

echo
echo "== 2. Remove preinstalled bloat (for the main user only) =="
installed=$(adb shell pm list packages | tr -d '\r' | sed 's/^package://')
removed=0
while read -r pkg; do
  [[ -z $pkg ]] && continue
  if grep -qxF "$pkg" <<<"$installed"; then
    if [[ $APPLY -eq 1 ]]; then
      if adb shell pm uninstall --user 0 "$pkg" | grep -q Success; then
        echo "  removed $pkg"
        echo "$pkg" >> "$LOG_FILE"
        removed=$((removed + 1))
      else
        echo "  could not remove $pkg (skipped)"
      fi
    else
      echo "  [dry run] would remove $pkg"
    fi
  fi
done < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' "$PKG_FILE")
[[ $APPLY -eq 1 ]] && echo "  $removed package(s) removed; list saved to $LOG_FILE"

echo
echo "== 3. Precompile apps (can take 5-15 minutes) =="
run cmd package bg-dexopt-job

echo
echo "Done. Restart the tablet, then follow the on-device steps in README.md."
