#!/usr/bin/env bash
# Test the shipped binary with real X11 events, isolated from the desktop.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
work="$(mktemp -d "$PWD/logs/smoke.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
if [[ -x logs/x11/usr/bin/Xvfb ]]; then
  export PATH="$PWD/logs/x11/usr/bin:$PATH"
  export LD_LIBRARY_PATH="$PWD/logs/x11/usr/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH:-}"
fi
tar -xzf ../../The-Ossuary-Line-Linux-x86_64.tar.gz -C "$work"
cd "$work/The-Ossuary-Line"
sha256sum -c SHA256SUMS
export XDG_DATA_HOME="$work/player" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"
export LIBGL_ALWAYS_SOFTWARE=1
export XMODIFIERS=@im=none
unset WAYLAND_DISPLAY
mkdir -p "$XDG_DATA_HOME/The Ossuary Line"
printf '[line]\nquality=0\n' >"$XDG_DATA_HOME/The Ossuary Line/settings.cfg"
timeout 290 xvfb-run -a -s '-screen 0 1024x768x24' bash -euo pipefail <<'SESSION'
save="$XDG_DATA_HOME/The Ossuary Line/journey.dat"
key() {
  xdotool key --delay 110 "$1"
  sleep 1.35
}
wait_for_save() {
  for ((i=0;i<${2:-70};i++)); do
    if [[ -s "$save" ]] && tail -1 "$save" | jq -e "$1" >/dev/null; then return; fi
    sleep .27
  done
  echo "FAIL player file never matched $1"
  exit 1
}
start() {
  ./The-Ossuary-Line.x86_64 --display-driver x11 --audio-driver Dummy --resolution 480x270 --fixed-fps 10 >"../game$1.log" 2>&1 &
  pid=$!
  wid="$(timeout 23 xdotool search --onlyvisible --sync --name 'The Ossuary Line' | head -1)"
  xdotool windowfocus --sync "$wid"
  xdotool mousemove --window "$wid" 412 210
  sleep 6
  cat "../game$1.log"
  kill -0 "$pid"
}
save_exit() {
  key Escape
  sleep .55
  key Up
  key Return
  timeout 20 tail --pid="$pid" -f /dev/null
  wait "$pid"
  cat "../game$1.log"
  if grep -E 'ERROR|WARNING' "../game$1.log" | grep -vE 'wd.xic|V-Sync mode'; then exit 1; fi
}
start 1
key Return
wait_for_save '.phase == "ride" and .distance == -192'
wait_for_save '.tide > 0.004'
echo 'PASS fresh archive starts a new journey'
key e
wait_for_save '.distance > -188 and .phase == "ride"'
echo 'PASS key input moves the draisine'
save_exit 1
where="$(tail -1 "$save" | jq .distance)"
printf 'PASS clean shutdown after saving at %.2f m\n' "$where"
start 2
epoch="$(stat -c %y "$save")"
xdotool mousemove --window "$wid" 58 152 click 1
for ((n=0;n<62;n++)); do
  [[ "$(stat -c %y "$save")" != "$epoch" ]] && break
  sleep .32
done
test "$(stat -c %y "$save")" != "$epoch"
sleep 3
wait_for_save ".distance == $where"
echo 'PASS mouse Continue restores the previous journey in a new process'
key e
wait_for_save ".distance > $where + 1"
wait_for_save '.phase == "dock" and .stage == 0' 560
echo 'PASS automatic braking at Cistern'
sleep 2.2
key e
wait_for_save '.walking == true'
echo 'PASS disembark'
xdotool keydown d
wait_for_save '.position[0] > 2.7'
xdotool keyup d
echo 'PASS WASD movement'
xdotool click 1
wait_for_save '.mag == 5'
echo 'PASS first-person mouse attack'
save_exit 2
echo 'PASS resumed travel and second clean shutdown'
SESSION
