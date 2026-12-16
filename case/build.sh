#!/usr/bin/env bash
# Rebuilds the printable STL files and the preview images from the OpenSCAD source in src/,
# inside Docker (Debian trixie: OpenSCAD 2021.01 and the SN Pro font used on the lid).
#   case/build.sh            STL files + previews
set -euo pipefail
cd "$(dirname "$0")"
IMG=retrobay-openscad:trixie
docker image inspect $IMG >/dev/null 2>&1 || docker build -t $IMG - <<'DOCKERFILE'
FROM debian:trixie
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      openscad xvfb xauth fonts-sn-pro fontconfig \
 && rm -rf /var/lib/apt/lists/*
DOCKERFILE

run() { docker run --rm --init -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/case" -w /case/src $IMG "$@"; }
scad() { run openscad -q "$@"; }
png() { run xvfb-run -a -s "-screen 0 1280x1024x24" openscad -q --imgsize=1000,750 "$@"; }

for part in bottom top button label; do
  case $part in
    bottom) out=case-bottom ;; top) out=case-lid ;; button) out=case-buttons ;; label) out=case-lid-label ;;
  esac
  echo "== $out.stl"
  scad -D "mode=\"$part\"" -o "/case/$out.stl" cases/bbb.scad
done

echo "== preview"
# Closed case built from the STL files (fast; the full board model is too slow to render
# without a GPU). The bottom sits at z=-6.6 and the lid at z=10.1, as in the "demo" mode.
cat > /tmp/retrobay-preview.scad <<'SCAD'
color("SteelBlue")  translate([0, 0, -6.6]) import("../case-bottom.stl");
color("SteelBlue")  translate([0, 0, 10.1]) rotate([180, 0, 0]) import("../case-lid.stl");
color("Gold")       translate([0, 0, 10.1]) rotate([180, 0, 0]) import("../case-lid-label.stl");
SCAD
cp /tmp/retrobay-preview.scad src/.preview.scad
png --camera=0,0,0,40,0,20,220 --colorscheme=Tomorrow -o /case/preview-closed.png .preview.scad
rm -f src/.preview.scad
