# Cross-compiling environment for the BeagleBone Black (Debian 13 trixie, armhf, Cortex-A8 + NEON).
# It uses the same Debian as the board, so the libraries (glibc etc.) match.
FROM debian:trixie

# OpenGL/GLES headers: the N64 core includes them even when it only draws in software.
# The host g++ is needed because PicoDrive generates its 68000 core (Cyclone) with a program
# that runs on the build machine during the build.
RUN dpkg --add-architecture armhf \
 && apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      crossbuild-essential-armhf g++ git make pkg-config ca-certificates file \
      zlib1g-dev:armhf libgl-dev:armhf libgles-dev:armhf libegl-dev:armhf \
 && rm -rf /var/lib/apt/lists/*

ENV CC=arm-linux-gnueabihf-gcc \
    CXX=arm-linux-gnueabihf-g++ \
    AR=arm-linux-gnueabihf-ar \
    STRIP=arm-linux-gnueabihf-strip

# PicoDrive's offset generator calls "readelf" without the cross prefix.
RUN ln -s /usr/bin/arm-linux-gnueabihf-readelf /usr/local/bin/readelf

WORKDIR /work
