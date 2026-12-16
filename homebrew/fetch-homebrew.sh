#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Downloads free homebrew games, made and shared by their own authors, to test the console
# without any commercial game. Each file comes from the author's release page and is checked
# against a SHA-256 before use. Credits and licenses: CREDITS.md.
#
# Usage: homebrew/fetch-homebrew.sh [games-folder]      (default: ./games)
# The result follows RetroBay Fusion's layout (<games-folder>/<console>/<Game>.<ext>); copy it
# to the console's games folder (see docs/maintenance.md).
set -euo pipefail

DEST=${1:-games}
HERE=$(cd "$(dirname "$0")" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# console | file name on the console | URL | SHA-256 | file inside the zip (empty = not a zip)
GAMES=$(cat <<'LIST'
nes|Thwaite.nes|https://github.com/pinobatch/thwaite-nes/releases/download/v0.04/thwaite.nes|a2df24d9c9f72e56c2fdc4c703becc47a5700ad0158da8208247635ebeb3779c|
nes|Concentration Room.nes|https://github.com/pinobatch/croom-nes/releases/download/v0.02a/croom.nes|2ce17df1ad66a8a0533c0a8739f5b5ebe275c264924bbe350c42c5ac0394f20e|
snes|Space Rescue Squad (Demo).sfc|https://github.com/undisbeliever/space-rescue-squad/releases/download/game-jam-v1.1/Space.Rescue.Squad.Demo.v1.1.zip|5bcc8ec49e0686d04fab5576ed5485f4204ab4dbf2cc0367b892f528dfe1f436|Space Rescue Squad Demo v1.1.sfc
snes|Christmas Craze.smc|https://shiru.untergrund.net/files/snes/christmas_craze.zip|3feacb2a2841ac49cb160a976289bd1083280eac7c49e8ca84e7a53b4b88c07d|Christmas_Craze.smc
gameboy|Libbet and the Magic Floor.gb|https://github.com/pinobatch/libbet/releases/download/v0.08/libbet.gb|3607412031c8287cf878299ce96e581e85b852dde703806343b95576fa3ff1a9|
gameboy-color|uCity.gbc|https://github.com/AntonioND/ucity/releases/download/v1.3/ucity.gbc|9422ee2ca7b7ea1d46b58b2a429fff3f354dfd3e732dee1e7ae6220f148ce6e0|
gameboy-color|Waternet.gbc|https://github.com/joyrider3774/waternet/releases/download/v1.0/Waternet.Nintendo.Game.Boy.Color.zip|cc21fccb887849d21fd5ff502a907d81a709589cc67192c158787ceae219f415|waternet.gbc
gba|uCity Advance.gba|https://github.com/AntonioND/ucity-advance/releases/download/v1.0.3/ucity-advance-v1.0.3.gba|069230a67939896c15cba86f0bffe31d12655597e2ac4cfed5b832e216b57bff|
gba|Symbol Merged (Jam Demo).gba|https://github.com/copyrat90/sym_merged/releases/download/Jam-Demo/sym_merged_Jam_Demo.zip|b9f670045ad416191431489f0326f04f4560e8eb79838d4d045579b93d0bd628|sym_merged.gba
megadrive|KleleAtoms.bin|https://github.com/Nightwolf-47/KleleAtoms-MD/releases/download/v1.2.1/kleleatoms-md-121.bin|d0660df5af9d39696272b0c6774f25f296ee38e86eacf8b52645eab3ea8b003a|
megadrive|Retail Clerk 89.bin|https://github.com/huguesjohnson/RetailClerk89/releases/download/v1.0.1/RetailClerk89_2020-09-01.zip|ddd7e93ee52d797c65fdaac3997e8c5868ef9b060c6083aa209c203812ca487b|RetailClerk89_2020-09-01.bin
mastersystem|Duckslayer Adventures.sms|https://github.com/haroldo-ok/duckslayer-adventures/releases/download/v0.6.0/Duckslayer.Adventures.0.6.0.zip|d89db82c13422c61dfbcf2c39193c0d62fb821f2e0171b3cf3427966e171ec6c|duckslayer-adventures.sms
mastersystem|Waternet.sms|https://github.com/joyrider3774/waternet/releases/download/v1.0/Waternet.Sega.Master.System.zip|b0abd1c7ca992709c4a3fcb4fb3e8a0ffaf42aa2fe216784d00d683347ba2581|waternet.sms
LIST
)

ok=0; failed=0
while IFS='|' read -r console name url sha member; do
  [ -n "$console" ] || continue
  out="$DEST/$console/$name"
  if [ -s "$out" ]; then
    echo "already there: $console/$name"; ok=$((ok + 1)); continue
  fi
  dl="$TMP/$(basename "$url")"
  echo "downloading:  $console/$name"
  if ! curl -fsSL --retry 2 -o "$dl" "$url"; then
    echo "  FAILED to download $url" >&2; failed=$((failed + 1)); continue
  fi
  if [ "$(sha256sum "$dl" | cut -d' ' -f1)" != "$sha" ]; then
    echo "  FAILED: checksum does not match (the file changed upstream?): $url" >&2
    failed=$((failed + 1)); continue
  fi
  mkdir -p "$DEST/$console"
  if [ -n "$member" ]; then
    unzip -p "$dl" "$member" > "$out.part"   # only this one file, written to our own path
  else
    cp "$dl" "$out.part"
  fi
  mv "$out.part" "$out"
  ok=$((ok + 1))
done <<< "$GAMES"

cp "$HERE/CREDITS.md" "$DEST/HOMEBREW-CREDITS.md"
echo
echo "$ok games in $DEST/, $failed failed. Credits and licenses: $DEST/HOMEBREW-CREDITS.md"
[ "$failed" -eq 0 ]
