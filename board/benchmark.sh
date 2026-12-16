#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Measures the speed of each emulator on the BeagleBone, without sound (and without video unless VIDEO=kmsfb).
# For each game it runs the emulator twice (few frames and many frames) and uses the difference,
# so the time to open the game (long for arcade games) does not count.
# Above 60 FPS = runs at full speed with time to spare for drawing the picture.
# Usage: benchmark.sh <core.so> <game> [<core.so> <game> ...]
#   FRAMES=1200        frames measured
#   OPTIONS=file       core options (retroarch-core-options.cfg format), e.g.: fbneo-cyclone = "enabled"
#   VIDEO=kmsfb        also measures the cost of drawing on screen (needs the RetroArch built here, see RA).
#                      Always use it: with the "null" video driver RetroArch tells the core there is no
#                      video and several cores (FBNeo, for example) stop drawing, which inflates the result.
#   RA=path            RetroArch to use (default: retroarch from PATH)
set -u
FRAMES=${FRAMES:-1200}
BASE=120
CORES=~/.config/retroarch/cores
RA=${RA:-retroarch}
CFG=$(mktemp --suffix=.cfg)
cat > "$CFG" <<EOF
video_driver = "${VIDEO:-null}"
audio_driver = "null"
input_driver = "null"
input_joypad_driver = "null"
menu_driver = "rgui"
video_vsync = "false"
audio_sync = "false"
video_threaded = "false"
config_save_on_exit = "false"
savestate_auto_load = "false"
savestate_auto_save = "false"
history_list_enable = "false"
EOF
if [ -n "${OPTIONS:-}" ]; then
  printf 'global_core_options = "true"\ncore_options_path = "%s"\n' "$OPTIONS" >> "$CFG"
fi

timed() {  # timed <core> <game> <frames> -> seconds in $T, exit code in $RC
  local s e
  s=$(date +%s.%N)
  "$RA" -L "$1" "$2" --max-frames="$3" --appendconfig="$CFG" >/tmp/bench.log 2>&1
  RC=$?
  e=$(date +%s.%N)
  T=$(echo "$e - $s" | bc -l)
}

while [ $# -ge 2 ]; do
  core=$1 rom=$2; shift 2
  [ -f "$core" ] || core="$CORES/$core"
  timed "$core" "$rom" "$BASE"; t1=$T rc1=$RC
  timed "$core" "$rom" $((BASE + FRAMES)); t2=$T rc2=$RC
  fps=$(echo "$FRAMES / ($t2 - $t1)" | bc -l)
  printf "%-26s %-40s %6.1f FPS  (opens in %.1f s)%s\n" "$(basename "$core" _libretro.so)" "$(basename "$rom")" \
    "$fps" "$t1" "$([ $rc1 -ne 0 ] || [ $rc2 -ne 0 ] && echo "  (exited with an error, see /tmp/bench.log)")"
done
rm -f "$CFG"
