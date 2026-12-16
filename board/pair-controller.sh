#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Looks for a Bluetooth controller in pairing mode, pairs it, marks it as trusted and connects it.
# (RetroBay Fusion's Controllers card does the same from the TV; this is the command-line way.)
# Usage: sudo pair-controller.sh [seconds]   (default 300)
# Before running it, put the controller in pairing mode (light blinking fast).
set -u
LIMIT=${1:-300}
LOG=$(mktemp /tmp/pair.XXXXXX)
: > "$LOG"
[ "$(id -u)" -eq 0 ] || { echo "Run it with sudo (pairing needs to turn SSP on for a moment)."; exit 1; }
bluetoothctl power on >/dev/null
bluetoothctl pairable on >/dev/null
# The controller only pairs with SSP on; once paired, SSP is turned off again so it can
# reconnect by itself when PS is pressed (see bluetooth-ssp-off.service).
echo | timeout 5 btmgmt ssp on >/dev/null
known=$(bluetoothctl devices Paired | awk '{print $2}')
bluetoothctl --timeout "$LIMIT" scan on >/dev/null 2>&1 &
SCAN=$!
trap 'kill $SCAN 2>/dev/null; rm -f "$LOG"; bluetoothctl pairable off >/dev/null; echo | timeout 5 btmgmt ssp off >/dev/null' EXIT
echo "Looking for controllers for up to $LIMIT s..."
found=
end=$((SECONDS + LIMIT))
while [ $SECONDS -lt $end ] && [ -z "$found" ]; do
  sleep 2
  for mac in $(bluetoothctl devices | awk '{print $2}'); do
    [ -n "$known" ] && grep -q "$mac" <<<"$known" && continue
    info=$(bluetoothctl info "$mac")
    name=$(sed -n 's/^\s*Name: //p' <<<"$info")
    icon=$(sed -n 's/^\s*Icon: //p' <<<"$info")
    class=$(sed -n 's/^\s*Class: //p' <<<"$info")
    line="$mac name=[$name] icon=[$icon] class=[$class]"
    grep -qF "$line" "$LOG" || echo "$line" >> "$LOG"
    if [ "$icon" = input-gaming ] || [ "$icon" = input-joystick ] \
       || grep -qiE 'controller|gamepad|game ?pad|joy|redfin' <<<"$name"; then
      found=$mac; break
    fi
  done
done
kill $SCAN 2>/dev/null; wait $SCAN 2>/dev/null
if [ -z "$found" ]; then echo "No controller found in $LIMIT s. Devices seen:"; cat "$LOG"; exit 1; fi
echo "Found: $(grep "^$found" "$LOG" | tail -1)"
bluetoothctl --timeout 40 --agent NoInputNoOutput pair "$found"
bluetoothctl trust "$found"
bluetoothctl --timeout 20 connect "$found"
sleep 3
bluetoothctl info "$found"
