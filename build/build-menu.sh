#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds the console's screen, RetroBay Fusion (the menu/ submodule), with its own Docker build.
# Results in menu/build/armhf/ (for the board) and menu/build/native/ (preview for the PC).
set -euo pipefail
cd "$(dirname "$0")/../menu"
[ -f build-docker.sh ] || { echo "menu/ is empty: run  git submodule update --init" >&2; exit 1; }
exec ./build-docker.sh
