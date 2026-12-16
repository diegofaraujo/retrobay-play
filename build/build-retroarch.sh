#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds RetroArch 1.20.0 for the BeagleBone Black with the "kmsfb" video driver (drawn on the CPU
# straight to the HDMI screen, no Mesa/OpenGL). Only the RGUI menu, udev controllers and ALSA sound.
# Usage (on the PC): build/build-retroarch.sh      (run build/fetch-sources.sh first)
# It runs itself inside the retrobay-cross-ra:trixie container (Dockerfile.retroarch).
set -euo pipefail

if [ ! -f /.dockerenv ]; then
  cd "$(dirname "$0")"
  docker image inspect retrobay-cross:trixie >/dev/null 2>&1 || docker build -t retrobay-cross:trixie -f Dockerfile .
  docker image inspect retrobay-cross-ra:trixie >/dev/null 2>&1 || docker build -t retrobay-cross-ra:trixie -f Dockerfile.retroarch .
  exec docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/work" retrobay-cross-ra:trixie bash build-retroarch.sh
fi

A8="-marm -mcpu=cortex-a8 -mtune=cortex-a8 -mfpu=neon -mfloat-abi=hard"
SRC=/work/src/RetroArch
OUT=/work/out/retroarch
mkdir -p "$OUT" /work/logs
cd "$SRC"

export CROSS_COMPILE=arm-linux-gnueabihf-
export CC="arm-linux-gnueabihf-gcc" CXX="arm-linux-gnueabihf-g++"
export CFLAGS="$A8 -O2" CXXFLAGS="$A8 -O2" ASFLAGS="$A8"

echo ">> configure"
./configure --host=arm-linux-gnueabihf --prefix=/usr/local \
  --enable-kmsfb --enable-neon --enable-floathard \
  --enable-udev --enable-alsa --enable-threads --enable-zlib --enable-7zip --enable-rgui \
  --disable-kms --disable-egl --disable-opengl --disable-opengl1 --disable-opengl_core --disable-opengles \
  --disable-vulkan --disable-x11 --disable-wayland --disable-sdl --disable-sdl2 --disable-qt \
  --disable-ffmpeg --disable-freetype --disable-pulse --disable-pipewire --disable-jack --disable-oss \
  --disable-v4l2 --disable-materialui --disable-xmb --disable-ozone --disable-gfx_widgets \
  --disable-cheevos --disable-discord --disable-online_updater --disable-update_cores \
  --disable-update_assets --disable-update_core_info --disable-ssl --disable-libusb --disable-hid \
  --disable-caca --disable-sixel --disable-glsl --disable-slang --disable-glslang --disable-spirv_cross \
  --disable-builtinglslang --disable-crtswitchres --disable-translate --disable-accessibility \
  --disable-shaderpipeline --disable-videocore --disable-mali_fbdev --disable-vivante_fbdev \
  --disable-cdrom --disable-microphone --disable-test_drivers --disable-networkgamepad \
  > /work/logs/retroarch-configure.log 2>&1 || { tail -20 /work/logs/retroarch-configure.log; exit 1; }
grep -E "Checking (presence|existence|function)|Notice|Warning" /work/logs/retroarch-configure.log | grep -iE "drm|udev|alsa|zlib|kmsfb|neon|notice|warning" | head -20 || true

echo ">> make"
if make -j"$(nproc)" > /work/logs/retroarch.log 2>&1; then
  arm-linux-gnueabihf-strip -o "$OUT/retroarch" retroarch
  echo "   OK  $(du -h "$OUT/retroarch" | cut -f1)  $(file -b "$OUT/retroarch" | cut -d, -f1-2)"
else
  echo "   FAILED (see logs/retroarch.log)"; grep -E "error|Error" /work/logs/retroarch.log | head -20 | sed 's/^/   | /'
  exit 1
fi
