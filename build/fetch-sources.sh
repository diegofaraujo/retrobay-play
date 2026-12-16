#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Downloads the source code of RetroArch and of the emulators (libretro cores) into build/src/,
# at the exact commits used on the console, and applies the kmsfb video driver patch to RetroArch.
# Usage: build/fetch-sources.sh [name...]      (default: all)
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p src

# folder | repository | commit
SOURCES=$(cat <<'LIST'
RetroArch|https://github.com/libretro/RetroArch.git|ab3b175848fa6cd8b2340809631e30bc0fe1d136
libretro-fceumm|https://github.com/libretro/libretro-fceumm.git|fb919fb6fa881aaa6279b765d480220579e5c606
picodrive|https://github.com/libretro/picodrive.git|1890c2932234c9d30f4cd3851d02228baae8f09e
snes9x2005|https://github.com/libretro/snes9x2005.git|a79dfe9047e7fec58808aefe48ad2bf499c7af11
snes9x2002|https://github.com/libretro/snes9x2002.git|6ffbf9ef4f0063e1f1b78a40d10c50fc52f2524c
gpsp|https://github.com/libretro/gpsp.git|5819380c2ffb0900219d700a382ee68c464ebb99
pcsx_rearmed|https://github.com/libretro/pcsx_rearmed.git|921faa093e588c892d702b96419af2196f3d08dc
mame2003|https://github.com/libretro/mame2003-libretro.git|6db8b53904ec210b09f998b9e2299d650c6d7614
FBNeo|https://github.com/libretro/FBNeo.git|fed7748c1f55decbcec534cd90e1f72a0eacc0c8
a5200|https://github.com/libretro/a5200.git|40c6f2f1ad4a3145b328d5baaf010fae6c7e752b
parallel-n64|https://github.com/libretro/parallel-n64.git|754cc1720904de871487c3dcdd90969f555f8794
LIST
)

want() { [ $# -eq 0 ] || [[ " $* " == *" $DIR "* ]]; }
while IFS='|' read -r DIR URL COMMIT; do
  want "$@" || continue
  if [ -d "src/$DIR/.git" ]; then
    echo ">> $DIR: already there"
    continue
  fi
  echo ">> $DIR"
  git init -q "src/$DIR"
  git -C "src/$DIR" remote add origin "$URL"
  git -C "src/$DIR" fetch -q --depth 1 origin "$COMMIT"
  git -C "src/$DIR" checkout -q FETCH_HEAD
  git -C "src/$DIR" submodule update -q --init --recursive --depth 1
  if [ "$DIR" = RetroArch ]; then
    git -C src/RetroArch apply ../../patches/retroarch-kmsfb.patch
    echo "   kmsfb patch applied"
  fi
done <<< "$SOURCES"
