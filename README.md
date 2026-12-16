# RetroBay Play

[Português](README.pt-BR.md)

A retro game console for the family, built on a **BeagleBone Black** from 2013: it boots straight into a big, colourful game picker, plays 8- and 16-bit consoles, Game Boy Advance and arcade games with Bluetooth controllers, and lives in a 3D-printed case with its name on the lid.

| | |
|---|---|
| ![The screen](https://raw.githubusercontent.com/diegofaraujo/retrobay-fusion/main/docs/screenshots/home.png) | ![The case](case/preview-closed.png) |

## What is in it

- **Debian 13** (BeagleBoard.org image) running from a microSD card.
- **RetroArch 1.20** built for the board with **kmsfb**, a video driver written for this project: the BeagleBone's GPU has no usable driver, and Mesa's software OpenGL either freezes the board or runs at 2 frames per second, so kmsfb draws on the CPU straight into the KMS display. The patch is in [`build/patches/`](build/patches/retroarch-kmsfb.patch).
- **Emulators** (libretro cores) cross-compiled with the Cortex-A8/NEON options and ARM assembly CPU cores where they exist.
- **[RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion)**, the kid-friendly screen (in the `menu/` submodule): big cards per console, favorites, recently played, covers, pairing a new controller and turning off from the TV. English, Brazilian Portuguese and Spanish.
- **An HDMI fix** for the BeagleBone Black: a device tree overlay that gives the display a 32-bit format ([`board/overlay/`](board/overlay/)).
- **A 3D-printed case** ([`case/`](case/)), screwless, with "RetroBay Play" engraved on the lid.

## What runs

Speed measured on the board (60 = full speed):

| Console | Frames per second | Emulator |
|---|---|---|
| NES | 176 | FCEUmm |
| Super Nintendo | 119 to 145 | Snes9x 2005 |
| Mega Drive / Master System / Game Gear | 266 | PicoDrive |
| Game Boy / Color | — | Gambatte (Debian package) |
| Game Boy Advance | ~500 | gpSP |
| Atari 5200 | ~450 (without video) | a5200 |
| Arcade Capcom CPS1 / CPS2 | 67 to 90 | MAME 2003 (0.78) |
| Arcade Neo Geo | 35 to 76 (heavy games skip frames) | FinalBurn Neo |
| PlayStation | some games | PCSX ReARMed |
| Nintendo 64 | does not run | — |

## Hardware

- BeagleBone Black (tested on Rev A5C), 512 MB RAM, AM335x 1 GHz, no usable GPU.
- microSD card (32 GB used), 5 V / 2 A power supply with a round plug (centre positive), micro-HDMI cable.
- USB Bluetooth adapter (a CSR8510 "CSR 4.0" dongle works out of the box).
- PS4-style Bluetooth controllers (clones work; see the notes on SSP in the maintenance guide).

## Documentation

- [User manual](docs/user-manual.md): for the family. Turning it on, the buttons, playing, connecting a controller, turning it off.
- [Maintenance guide](docs/maintenance.md): for adults with a computer. Access over USB, copying games, rebuilding, and **installing everything from scratch**.

## Repository layout

| Folder | What it has |
|---|---|
| `menu/` | [RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion), as a git submodule |
| `board/` | Files installed on the board: RetroArch settings, controller profile, services, HDMI overlay, games folder guide, benchmark and controller test |
| `build/` | Docker build environment, source download (pinned commits), build scripts for the cores, RetroArch and the menu, and the kmsfb patch |
| `case/` | The 3D-printed case: STL files, previews and OpenSCAD source |
| `homebrew/` | A script that downloads free homebrew games from their authors, to test without any commercial game |
| `scripts/` | Writing the SD card, and SSH/SCP shortcuts to the board over USB |
| `docs/` | User manual and maintenance guide, in English and Portuguese |

Clone with the submodule:

```bash
git clone --recurse-submodules https://github.com/diegofaraujo/retrobay-play.git
```

## Games

No game comes with this project. Use games you own (from your original cartridges and CDs) or games shared for free by their authors: [`homebrew/fetch-homebrew.sh`](homebrew/) downloads 13 of those, with their [credits and licenses](homebrew/CREDITS.md).

## Licenses

| Part | License |
|---|---|
| Scripts, configuration and build files | [GPL-3.0-or-later](LICENSE) |
| RetroBay Fusion (`menu/`) | GPL-3.0-or-later, in its own repository |
| kmsfb patch for RetroArch | GPL-3.0-or-later (same as RetroArch) |
| HDMI overlay (`board/overlay/`) | GPL-2.0-only (derived from BeagleBoard.org's overlay) |
| Case (`case/`) | [ISC](case/LICENSE) (derived from ShimonBox) |
| Documentation (`docs/`) | [CC BY 4.0](docs/LICENSE) |

RetroBay Play is a personal project. It is not affiliated with BeagleBoard.org, RetroArch/libretro or any console maker.

## Thanks

[BeagleBoard.org](https://www.beagleboard.org/) for the board and its Debian images, the [libretro](https://www.libretro.com/) team for RetroArch and the cores, Clément Bœsch for [ShimonBox](https://github.com/ubitux/shimonbox), the authors of the SN Pro font, and every homebrew author listed in [CREDITS](homebrew/CREDITS.md).
