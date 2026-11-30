#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode="${1:-run}"
project="whentide/whentide.xcodeproj"
build_dir="$PWD/.build/DerivedData"
app="$build_dir/Build/Products/Debug/whentide.app"
case "$mode" in
  run|--debug|--logs|--telemetry|--verify) ;;
  *) echo "usage: $0 [--debug|--logs|--telemetry|--verify]" >&2; exit 2 ;;
esac
running_build_pids() {
  local pid
  while read -r pid; do
    if [[ "$(ps -p "$pid" -o comm=)" == "$app/Contents/MacOS/whentide" ]]; then
      echo "$pid"
    fi
  done < <(pgrep -x whentide)
}
while read -r pid; do
  kill "$pid" 2>/dev/null || true
done < <(running_build_pids)
xcodebuild -quiet -project "$project" -scheme whentide -configuration Debug \
  -destination "platform=macOS,arch=$(uname -m)" -derivedDataPath "$build_dir" build
if [[ "$mode" == "--debug" ]]; then
  exec lldb -- "$app/Contents/MacOS/whentide"
fi
/usr/bin/open -n "$app"
case "$mode" in
  --logs) exec /usr/bin/log stream --info --style compact --predicate 'process == "whentide"' ;;
  --telemetry) exec /usr/bin/log stream --info --style compact --predicate 'subsystem == "mujhtech.whentide"' ;;
  --verify) sleep 1; [[ -n "$(running_build_pids)" ]]; echo "Whentide is running." ;;
esac
