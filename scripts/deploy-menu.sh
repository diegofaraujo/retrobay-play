#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds the kids' screen (RetroBay Fusion, menu/) for the board and installs it there over USB:
# the program, its data, the pairing helper, the systemd files, and this board's drop-in.
# Usage: scripts/deploy-menu.sh            (asks for the board's sudo password)
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

build/build-menu.sh

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
# CC=false: the armhf binary was just built; never let make rebuild it with the PC's compiler.
make -s -C menu BUILD=build/armhf CC=false DESTDIR="$STAGE/root" install
install -Dm644 board/retrobay-fusion.service.d/retrobay-play.conf \
  "$STAGE/root/etc/systemd/system/retrobay-fusion.service.d/retrobay-play.conf"
tar -C "$STAGE/root" --owner=0 --group=0 --mode=u+rwX,go+rX,go-w -czf "$STAGE/retrobay-fusion.tar.gz" .

scripts/bscp "$STAGE/retrobay-fusion.tar.gz" /tmp/
scripts/bssh -t 'set -e
  sudo tar -C / --no-overwrite-dir -xzf /tmp/retrobay-fusion.tar.gz
  rm -f /tmp/retrobay-fusion.tar.gz
  sudo systemd-tmpfiles --create /etc/tmpfiles.d/retrobay-fusion.conf
  sudo systemctl daemon-reload
  sudo systemctl enable retrobay-fusion-pair.path retrobay-fusion-poweroff.path retrobay-fusion.service
  sudo systemctl restart retrobay-fusion-pair.path retrobay-fusion-poweroff.path retrobay-fusion.service
  systemctl --no-pager --lines=0 status retrobay-fusion.service'
