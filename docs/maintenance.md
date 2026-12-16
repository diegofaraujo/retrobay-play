# RetroBay Play maintenance guide

[Português](manutencao.md)

For whoever looks after the console from a computer: reaching the board, copying games, rebuilding, installing everything from scratch and finding problems.

Paths like `scripts/` or `build/` are relative to this repository on the PC. Paths like `~/games` are on the board (user `beagle`).

---

## Reaching the board

### Over the USB cable

The mini-USB cable between the board and the PC makes a small network between the two:

| Machine | Address |
|---|---|
| Board (BeagleBone) | `192.168.7.2` |
| PC | `192.168.7.1` |

The project's shortcuts use the key `~/.ssh/beaglebone_ed25519` and keep the board's host key in `.known_hosts_beagle` at the repository root (`BEAGLE_HOST` and `BEAGLE_KEY` change them):

```bash
scripts/bssh                                    # opens a shell on the board (user beagle)
scripts/bssh 'systemctl status retrobay-fusion' # runs a command and comes back
scripts/bssh -t 'sudo ...'                      # with a terminal, for commands that ask for the sudo password
scripts/bscp game.sfc games/snes/               # copies from the PC to the board
```

The `beagle` password is the one chosen at install time. It is not stored anywhere in the project and is only asked for `sudo` commands.

### Internet on the board without a network cable

The board has no Wi-Fi. If the network jack is not used either, the board can reach the internet through the PC with a reverse SSH tunnel (a SOCKS proxy on the board's port 1080):

```bash
ssh -i ~/.ssh/beaglebone_ed25519 -o IdentitiesOnly=yes \
    -o UserKnownHostsFile=$PWD/.known_hosts_beagle -N -R 127.0.0.1:1080 beagle@192.168.7.2
```

While that command runs, `apt` on the board works if it is told to use the proxy, for example with a file `/etc/apt/apt.conf.d/80proxy-pc-tunnel` containing `Acquire::http::Proxy "socks5h://127.0.0.1:1080"; Acquire::https::Proxy "socks5h://127.0.0.1:1080";`. Delete that file once the board has its own network.

---

## Where things are on the board

| Path | What it is |
|---|---|
| `~/games/<console>/` | Games. The screen reads them from here. `README.txt` / `LEIA-ME.txt` have the folder table. |
| `~/games/<console>/covers/` | Covers (PNG/JPG with the same name as the game) |
| `~/games/{cps1,cps2,neogeo}/names.txt` | The name of each arcade game (`file<TAB>name`) |
| `~/games/saves/`, `~/games/states/` | Battery saves and save states |
| `~/games/bios/` | Optional BIOS files (PS1 runs without, but some games need them) |
| `~/.config/retrobay-fusion/` | Favorites, recently played and the last console/game chosen (`favorites.txt`, `recent.txt`, `state.txt`); the screen's language and the console's name in `config.txt` (`language=pt-BR`, `name=RetroBay Play`) |
| `~/.config/retroarch/retroarch.cfg` | RetroArch settings |
| `~/.config/retroarch/cores/` | Emulators (libretro cores) built on the PC |
| `~/.config/retroarch/autoconfig/` | Controller profile (`Wireless Controller (PS4).cfg`) |
| `/usr/local/bin/retrobay-fusion` | The kids' screen |
| `/usr/local/bin/retroarch` | RetroArch 1.20 built with the `kmsfb` video driver |
| `/usr/local/share/retrobay-fusion/` | The screen's fonts, `lang/` (texts) and `retroarch-game.cfg` (RetroArch settings when opened by the screen) |
| `/usr/local/sbin/retrobay-fusion-pair` | Pairing helper used by the Controllers card (runs as root) |
| `~/bin/pair-controller.sh` | Pairing from the terminal (`sudo ~/bin/pair-controller.sh`) |
| `/etc/systemd/system/` | Services (see below) |
| `/boot/uEnv.txt` | Boot settings (HDMI overlay, resolution) |

---

## Services

| Service | State | What it does |
|---|---|---|
| `retrobay-fusion.service` | enabled | Opens the kids' screen on tty1 at boot. Restarts by itself if it closes. Board-specific lines in `retrobay-fusion.service.d/retrobay-play.conf`. |
| `retroarch.service` | **disabled** (kept) | Opens the full RetroArch directly, without the kids' screen |
| `retrobay-fusion-pair.path` + `.service` | enabled | When the screen creates `/run/retrobay-fusion/pair`, runs the pairing as root |
| `retrobay-fusion-poweroff.path` + `.service` | enabled | When the screen creates `/run/retrobay-fusion/poweroff`, turns the board off |
| `bluetooth-ssp-off.service` | enabled | Turns Bluetooth SSP off at boot, so the controllers reconnect with PS |

The two `.path` units bridge the screen (which runs as user `beagle`, without root rights) and the only two actions that need root. `/run/retrobay-fusion` (owned by `beagle`) and `/run/retrobay-fusion-state` (owned by root, where the pairing writes its progress) are created at boot by `/etc/tmpfiles.d/retrobay-fusion.conf`.

Useful commands:

```bash
systemctl status retrobay-fusion             # is the screen running?
journalctl -u retrobay-fusion -b             # the screen's messages since boot
journalctl -u retrobay-fusion-pair -b        # what happened in the last pairing
sudo systemctl restart retrobay-fusion       # restarts the screen
```

### Opening the full RetroArch directly, without the kids' screen

```bash
sudo systemctl disable --now retrobay-fusion
sudo systemctl enable --now retroarch
```

And back to the kids' screen:

```bash
sudo systemctl disable --now retroarch
sudo systemctl enable --now retrobay-fusion
```

---

## Copying games

From the PC, with the board connected by USB:

```bash
scripts/bscp "New Game.sfc" games/snes/
scripts/bscp cover.png "games/snes/covers/New Game.png"
```

For many files, `rsync` is better (it resumes where it stopped):

```bash
rsync -av --progress -e "ssh -i $HOME/.ssh/beaglebone_ed25519 -o IdentitiesOnly=yes \
  -o UserKnownHostsFile=$PWD/.known_hosts_beagle" my-games/snes/ beagle@192.168.7.2:games/snes/
```

The screen reads the folders again when you go back to the home screen. No restart needed.

You can also take the microSD card out (with the board off) and copy on the PC: the games are on the bigger partition, in `/home/beagle/games`.

To test without any commercial game, `homebrew/fetch-homebrew.sh my-games` downloads 13 free homebrew games into `my-games/<console>/`.

---

## Rebuilding

Everything is built on the PC, inside Docker, with Debian 13 armhf (the same libraries as the board) and the board's processor options (`-mcpu=cortex-a8 -mfpu=neon -mfloat-abi=hard`). Nothing needs to be installed on the PC besides Docker and git.

| Step | Command | Result |
|---|---|---|
| 1. Download the sources (pinned commits; applies the kmsfb patch) | `build/fetch-sources.sh [name...]` | `build/src/` |
| 2. Emulators | `build/build-cores.sh [core...]` | `build/out/*_libretro.so` |
| 3. RetroArch | `build/build-retroarch.sh` | `build/out/retroarch/retroarch` |
| 4. The screen (RetroBay Fusion) | `build/build-menu.sh` | `menu/build/armhf/retrobay-fusion` and the previews |

The Docker images (`retrobay-cross:trixie`, `retrobay-cross-ra:trixie`, `retrobay-fusion-build:trixie`) are created the first time. Build logs go to `build/logs/`.

### Installing a new build on the board

The screen: `scripts/deploy-menu.sh` builds it, copies it over USB and installs it on the board (program, data, pairing helper, systemd files and this board's drop-in), then restarts it. It asks for the board's `sudo` password.

RetroArch and the cores: `retroarch` goes to `/usr/local/bin/` (with `sudo install -m 755`), the `.so` files to `~/.config/retroarch/cores/` (no `sudo`).

### Testing the screen on the PC, without the board

`retrobay-fusion-preview` draws the screens into PNG files, following a list of buttons:

```bash
mkdir -p /tmp/shots /tmp/rbf-config
RETROBAY_FUSION_GAMES=my-games RETROBAY_FUSION_DATA=menu/data RETROBAY_FUSION_CONFIG=/tmp/rbf-config \
  menu/build/native/retrobay-fusion-preview /tmp/shots right right shot:home ok down*5 shot:list
```

Use `RETROBAY_FUSION_LANG=en` (or `pt-BR`, `es`) to see the screens in another language. The steps are listed in the [RetroBay Fusion README](https://github.com/diegofaraujo/retrobay-fusion#preview-tool): `up down left right ok back fav pgup pgdown home`, `name*N` (repeat), `shot:<name>`, `wait:<ms>`, `controllers:<n>`, `pair:<state>[:<name>]` and `bench:<n>`.

### The screen's language

The texts are in `menu/data/lang/` (installed in `/usr/local/share/retrobay-fusion/lang/`): `pt-BR.txt`, `en.txt` and `es.txt`. The language comes, in this order, from `RETROBAY_FUSION_LANG`, from the `language=` line in `~/.config/retrobay-fusion/config.txt`, or from the system language (`LANG`). On our board, `config.txt` sets `language=pt-BR` and `name=RetroBay Play` (the name shown when the console turns on, at the top of the home screen and when turning off).

The PS menu during a game follows the same language: the screen writes `~/.config/retrobay-fusion/retroarch-lang.cfg` with RetroArch's `user_language` and passes it along with `retroarch-game.cfg`.

To add a language, see the [RetroBay Fusion README](https://github.com/diegofaraujo/retrobay-fusion#adding-a-translation).

### Measuring performance on the board

| Variable | Where | What it shows |
|---|---|---|
| `RETROBAY_FUSION_STATS=1` | screen | drawing and sending time of each frame |
| `RETROBAY_FUSION_DEMO="right*3 ok down*40 pause*1500"` | screen | presses buttons by itself (to measure without a controller) |
| `KMSFB_STATS=1` | RetroArch | the driver's drawing time and frames per second |

To measure, stop the service first (`sudo systemctl stop retrobay-fusion`) and run the program from the terminal. `board/benchmark.sh` measures the emulators (see the comments at its top).

---

## Installing from scratch

What it takes to bring up a new card (or a new board).

### 1. Write the card

1. Download the BeagleBoard.org Debian 13 image for the AM335x (the "base" one, about 4 GB, `am335x-debian-13.x-base-...-armhf-...img.xz`) and its `.sha256sum` into `images/`.
2. `sudo scripts/flash-sd.sh` checks the image, lists the cards it finds (only removable disks, never one with system partitions mounted), writes the chosen one and reads it back to verify. `scripts/flash-sd.sh --list` only lists them.
3. Before the first boot, open the card's small partition (`BOOT`) on the PC and fill in `sysconf.txt`: user `beagle`, the password, the time zone (e.g. `America/Sao_Paulo`) and the Wi-Fi region (e.g. `wifi_regdom=BR`). On the first boot the system creates the user and grows the partition by itself.

### 2. Boot from the card

A board with a system on its internal eMMC only boots from the card when the **BOOT** (S2) button is held while powering on. To make it always boot from the card, the start of the eMMC can be erased once, from the system running on the card:

```bash
lsblk                                    # the eMMC is the ~2 GB (or 4 GB) mmcblk disk that is NOT the card
sudo dd if=/dev/zero of=/dev/mmcblk1 bs=1M count=8   # ONLY if mmcblk1 is the eMMC: this erases its boot loader
```

This destroys the system on the eMMC. Skip it if you want to keep that system and just hold BOOT.

### 3. SSH access from the PC

```bash
ssh-keygen -t ed25519 -f ~/.ssh/beaglebone_ed25519
ssh-copy-id -i ~/.ssh/beaglebone_ed25519 -o UserKnownHostsFile=$PWD/.known_hosts_beagle beagle@192.168.7.2
```

### 4. HDMI with a 32-bit format

On the board, with `board/overlay/BB-HDMI-TDA998x-RGB-00A0.dts` copied over:

```bash
sudo apt install device-tree-compiler
dtc -q -I dts -O dtb -o BB-HDMI-TDA998x-RGB-00A0.dtbo BB-HDMI-TDA998x-RGB-00A0.dts
sudo cp BB-HDMI-TDA998x-RGB-00A0.dtbo /lib/firmware/
```

In `/boot/uEnv.txt` (keep a copy of the original):

```
uboot_overlay_addr4=BB-HDMI-TDA998x-RGB-00A0.dtbo
disable_uboot_overlay_video=1
cmdline=... video=HDMI-A-1:1280x720-32@60
```

Add `video=HDMI-A-1:1280x720-32@60` to the end of the existing `cmdline=` line. The AM335x display controller goes up to 1280x720, even when the TV offers 1080p.

### 5. Packages

```bash
sudo apt install retroarch libretro-gambatte bluez
```

Debian's `retroarch` brings the libraries the project's RetroArch needs and the core info files (`/usr/share/libretro/info`); `libretro-gambatte` is the Game Boy emulator. The project's RetroArch replaces Debian's on the screen because it is in `/usr/local/bin`.

### 6. RetroArch and emulators

Build them (see [Rebuilding](#rebuilding)), then copy:

| From the PC | To the board |
|---|---|
| `build/out/retroarch/retroarch` | `/usr/local/bin/retroarch` (`sudo install -m 755`) |
| `build/out/*_libretro.so` | `~/.config/retroarch/cores/` |
| `board/retroarch.cfg` | `~/.config/retroarch/retroarch.cfg` |
| `board/autoconfig/` | `~/.config/retroarch/autoconfig/` |

### 7. Bluetooth

1. Apply the changes in `board/bluetooth/main.conf.changes` to `/etc/bluetooth/main.conf`.
2. Install `board/bluetooth-ssp-off.service` in `/etc/systemd/system/` and `sudo systemctl enable bluetooth-ssp-off`.
3. Optional: `board/pair-controller.sh` in `~/bin/`, for pairing from the terminal.

PS4-style clone controllers ask for the controller channel before the link is encrypted; with SSP on, Linux refuses and they do not reconnect when PS is pressed. With SSP off after pairing, reconnecting works (the link stays encrypted). Pairing from the screen turns SSP on only while pairing.

### 8. The kids' screen

`scripts/deploy-menu.sh` installs and enables it (see [Installing a new build on the board](#installing-a-new-build-on-the-board)). Then set the screen's language and the console's name:

```bash
mkdir -p ~/.config/retrobay-fusion
printf 'language=pt-BR\nname=RetroBay Play\n' > ~/.config/retrobay-fusion/config.txt
sudo systemctl restart retrobay-fusion
```

### 9. Games

Create `~/games/` with `board/games/README.txt` and `LEIA-ME.txt`, and copy the games as in [Copying games](#copying-games).

---

## Known limitations

- **Clock:** the board has no clock battery and no network of its own, so its time is behind by however long it was off. To set it from the PC: `scripts/bssh -t "sudo date -u -s @$(date +%s)"`.
- **Turning off with the PC's USB connected:** with the computer's USB cable plugged in, the board turns back on after turning off, because the power chip sees the USB voltage. With the power supply only, it stays off and turns on again with the POWER button.
- **Heavy games:** Neo Geo arcade (for example, KOF 98) and some PS1 games are at the processor's limit. FBNeo skips frames by itself to keep the sound right.
- **Nintendo 64 does not run:** the board has no usable GPU, and N64 drawn on the processor does not reach even 1 frame per second.
- **PS4 clone controllers:** they only reconnect with PS because of the SSP setting. If someone turns SSP on again (for example, running `btmgmt ssp on` and forgetting to turn it off), they stop reconnecting until the next boot.
