#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Writes the BeagleBone Black system image to a microSD card and verifies what was written.
#
# Usage:
#   scripts/flash-sd.sh --list          only shows the cards found (no sudo needed)
#   sudo scripts/flash-sd.sh [image]    picks the card, writes and verifies
#
# Without [image], it uses the .img.xz (or .img) image in the project's images/ folder; if there
# is more than one, it asks which. If <image>.sha256sum (or .sha256) exists next to it, the image
# is checked first.
#
# Safety: only removable disks (USB reader or SD reader), of card size and with no system
# partition mounted, are offered. Before erasing, you must type the chosen device's name.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MAX_SIZE=$((2 * 1000 * 1000 * 1000 * 1000))   # 2 TB: the largest possible SDXC card
BIG_WARNING=$((128 * 1000 * 1000 * 1000))     # above this, warn that it is a big card

fail() { echo "ERROR: $*" >&2; exit 1; }

# ---------- finding the cards ----------

# System partitions that must never be on the chosen disk.
system_mounted() {  # system_mounted <disk>: succeeds if the disk has something of the system mounted
  lsblk -nlo MOUNTPOINTS "$1" 2>/dev/null \
    | grep -qE '^(/|/boot(/.*)?|/home|/usr|/var|/opt|/srv|/recovery|\[SWAP\])$'
}

connection() {  # connection <disk>: how the card is attached
  local tran
  tran=$(lsblk -dno TRAN "$1" | tr -d ' ')
  case "$tran:$1" in
    usb:*) echo "USB reader" ;;
    mmc:* | *:/dev/mmcblk*) echo "SD reader" ;;
    *) echo "${tran:-?}" ;;
  esac
}

CARDS=()
SKIPPED=()
find_cards() {
  local d type rm hp tran size
  while read -r d; do
    type=$(lsblk -dno TYPE "$d" | tr -d ' ')
    [ "$type" = disk ] || continue
    rm=$(lsblk -dno RM "$d" | tr -d ' ')
    hp=$(lsblk -dno HOTPLUG "$d" | tr -d ' ')
    tran=$(lsblk -dno TRAN "$d" | tr -d ' ')
    case "$d" in /dev/zram* | /dev/loop* | /dev/nvme* | /dev/md* | /dev/dm-*) continue ;; esac
    # Removable, attached by USB or in an SD reader.
    if [ "$rm" != 1 ] && [ "$hp" != 1 ] && [ "$tran" != usb ] && [[ "$d" != /dev/mmcblk* ]]; then
      continue
    fi
    size=$(lsblk -dbno SIZE "$d" | tr -d ' ')
    if [ -z "$size" ] || [ "$size" -eq 0 ]; then
      continue   # reader without a card
    fi
    if system_mounted "$d"; then
      SKIPPED+=("$d (has system partitions mounted)")
    elif [ "$size" -gt "$MAX_SIZE" ]; then
      SKIPPED+=("$d (too big to be a card)")
    else
      CARDS+=("$d")
    fi
  done < <(lsblk -dnpo NAME)
}

show() {
  local i=1 d model
  if [ ${#CARDS[@]} -eq 0 ]; then
    echo "No card found. Put the card in the reader and run this again."
  else
    echo "Cards found:"
    for d in "${CARDS[@]}"; do
      model=$(lsblk -dno VENDOR,MODEL "$d" | sed 's/  */ /g; s/^ //; s/ $//')
      printf '\n  %d) %s   %s   %s   %s\n' "$i" "$d" "$(lsblk -dno SIZE "$d" | tr -d ' ')" \
        "$(connection "$d")" "${model:-no name}"
      # Partitions: name, label, type, size and where they are mounted.
      lsblk -nlpo NAME,LABEL,FSTYPE,SIZE,MOUNTPOINTS "$d" | tail -n +2 | sed 's/^/       /'
      [ "$(lsblk -nlpo NAME "$d" | wc -l)" -gt 1 ] || echo "       (no partitions)"
      i=$((i + 1))
    done
  fi
  if [ ${#SKIPPED[@]} -gt 0 ]; then
    echo
    echo "Skipped for safety:"
    printf '  %s\n' "${SKIPPED[@]}"
  fi
}

find_cards

if [ "${1:-}" = "--list" ]; then
  show
  exit 0
fi

if [ "$(id -u)" -ne 0 ]; then
  show
  echo
  echo "To write, run it with sudo: sudo $0 ${*:-}"
  exit 1
fi
[ -t 0 ] || fail "this script needs confirmation from the keyboard."

# ---------- choosing the image ----------

if [ -n "${1:-}" ]; then
  IMG=$1
else
  mapfile -t IMAGES < <(ls -1t "$ROOT"/images/*.img.xz "$ROOT"/images/*.img 2>/dev/null || true)
  [ ${#IMAGES[@]} -gt 0 ] || fail "no .img.xz or .img image in $ROOT/images/."
  if [ ${#IMAGES[@]} -eq 1 ]; then
    IMG=${IMAGES[0]}
  else
    echo "Images found (newest first):"
    for i in "${!IMAGES[@]}"; do printf '  %d) %s\n' $((i + 1)) "$(basename "${IMAGES[$i]}")"; done
    read -rp "Which image? [1] " n
    n=${n:-1}
    [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le ${#IMAGES[@]} ] || fail "invalid choice."
    IMG=${IMAGES[$((n - 1))]}
  fi
fi
[ -f "$IMG" ] || fail "image not found: $IMG"
echo "Image: $IMG"

if [ -f "$IMG.sha256sum" ] || [ -f "$IMG.sha256" ]; then
  sum=$([ -f "$IMG.sha256sum" ] && echo "$IMG.sha256sum" || echo "$IMG.sha256")
  echo ">> Checking the downloaded image (SHA-256)..."
  (cd "$(dirname "$IMG")" && sha256sum -c --quiet "$(basename "$sum")") \
    || fail "the image does not match $sum. Download it again."
  echo "   image OK"
fi

case "$IMG" in
  *.xz)
    open_image() { xz -dc "$IMG"; }
    IMG_SIZE=$(xz -l --robot "$IMG" | awk '/^totals/ {print $5}')
    ;;
  *)
    open_image() { cat "$IMG"; }
    IMG_SIZE=$(stat -c %s "$IMG")
    ;;
esac

# ---------- choosing the card ----------

echo
show
[ ${#CARDS[@]} -gt 0 ] || exit 1
echo
if [ ${#CARDS[@]} -eq 1 ]; then
  DEV=${CARDS[0]}
else
  read -rp "Which card to write? (number) " n
  [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le ${#CARDS[@]} ] || fail "invalid choice."
  DEV=${CARDS[$((n - 1))]}
fi

DEV_SIZE=$(lsblk -dbno SIZE "$DEV" | tr -d ' ')
[ "$IMG_SIZE" -le "$DEV_SIZE" ] || fail "the image ($IMG_SIZE bytes) does not fit on $DEV ($DEV_SIZE bytes)."
if [ "$DEV_SIZE" -gt "$BIG_WARNING" ]; then
  echo "Warning: $DEV is $(lsblk -dno SIZE "$DEV" | tr -d ' '), bigger than a usual card. Make sure it really is the card."
fi

name=$(basename "$DEV")
echo "EVERYTHING on $DEV ($(lsblk -dno SIZE "$DEV" | tr -d ' '), $(connection "$DEV")) will be erased."
read -rp "To confirm, type the device name ($name): " answer
[ "$answer" = "$name" ] || fail "confirmation did not match. Nothing was written."

# The card may have changed while we waited for the answer.
system_mounted "$DEV" && fail "$DEV now has system partitions mounted. Nothing was written."
[ "$(lsblk -dbno SIZE "$DEV" | tr -d ' ')" = "$DEV_SIZE" ] || fail "$DEV changed. Nothing was written."

# ---------- writing and verifying ----------

for p in $(lsblk -nlpo NAME "$DEV" | tail -n +2); do
  umount "$p" 2>/dev/null || true
done

echo
echo ">> Writing (takes a few minutes)..."
# oflag=direct: writes straight to the card, without piling up in the PC's cache; errors show at once.
open_image | dd of="$DEV" bs=4M iflag=fullblock oflag=direct conv=fsync status=progress
sync

echo
echo ">> Verifying (reading the card back)..."
blocks=$(((IMG_SIZE + 4194303) / 4194304))
# iflag=direct: reads the real card, not the PC's cache.
if cmp -n "$IMG_SIZE" <(open_image) <(dd if="$DEV" bs=4M count="$blocks" iflag=direct status=progress); then
  echo "Write verified: OK"
else
  fail "the card's content does not match the image. The card (or the reader) may be faulty."
fi

partprobe "$DEV" 2>/dev/null || blockdev --rereadpt "$DEV" 2>/dev/null || true
echo
echo "Done. You can take the card out and put it in the BeagleBone."
