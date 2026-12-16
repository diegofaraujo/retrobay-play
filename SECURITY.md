# Security policy

[Português](SECURITY.pt-BR.md)

RetroBay Play is a hobby project kept by one person. Only the latest commit on `main` gets fixes:
there are no releases or older versions to patch.

## Reporting a vulnerability

Please report it privately: open the
[Security tab](https://github.com/diegofaraujo/retrobay-play/security) and choose
**Report a vulnerability**. Do not open a public issue for it.

Problems in the game picker (the `menu/` folder) belong to
[RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion/security); if you are not sure
where something belongs, report it here.

Say what is affected, how to reproduce it and what an attacker gains. I answer as soon as I can,
but this is done in spare time, so it may take a few days. When a fix is out, the advisory is
published with credit to you, if you want it.

## In scope

- The scripts in `scripts/`, `build/` and `homebrew/`, the board settings in `board/` and the
  steps in the maintenance guide, when they leave the board or the PC less safe than they should:
  for example, files left writable by anyone, or `scripts/flash-sd.sh` writing to a disk other
  than the one chosen.
- The kmsfb video driver patch for RetroArch (`build/patches/retroarch-kmsfb.patch`).

## Not in scope

- RetroArch itself, the libretro cores, BlueZ, the Linux kernel, Debian and the BeagleBoard.org
  image: please report to those projects.
- Anyone who can touch the console can play, pair a controller, turn it off or take out the
  microSD card: it is a family console that sits next to the TV.
- Bluetooth choices made so that cheap controllers work, explained in `board/`: Secure Simple
  Pairing stays off outside the pairing screen, so clone PS4 controllers reconnect with the PS
  button, and `JustWorksRepairing = always` lets a controller that was already paired pair again
  without a confirmation.
