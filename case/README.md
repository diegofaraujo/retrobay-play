# RetroBay Play case

[Português](README.pt-BR.md)

![Closed case with the name on the lid](preview-closed.png)

A 3D-printed case for the BeagleBone Black, with **RetroBay Play** engraved on the lid and the POWER and RESET buttons named. No screws: the lid snaps on by friction and holds the board.

## Files to print

They are already in printing position; just open them in your slicer.

| File | Size | What it is |
|---|---|---|
| `case-bottom.stl` | 93.2 x 61.4 x 16.8 mm | Bottom, with the pins that hold the board |
| `case-lid.stl` | 93.2 x 61.4 x 9.9 mm | Lid, printed upside down |
| `case-buttons.stl` | 3 small pins | Press the POWER, RESET and BOOT buttons through the lid |
| `case-lid-label.stl` | 66.6 x 18.7 x 0.6 mm | Only the letters on the lid (optional, for a two-colour lid) |

**The texts on the lid** (the name, and POWER and RESET right above their pins) are engraved 0.6 mm into the top face (SN Pro Black font). The lid prints upside down, so the letters sit on the build plate and need no supports. POWER and RESET are small (2.5 mm tall): they come out sharpest in two colours.

- **One colour:** print `case-lid.stl` only. The texts show as an engraving.
- **Two colours** (a printer with several filaments, such as a Bambu Lab with AMS): open `case-lid.stl` and `case-lid-label.stl` together, accept loading them as a single object with several parts, and pick another filament for the label part.

## Suggested settings

| Setting | Value |
|---|---|
| Material | PETG (handles heat better) or PLA |
| Layer height | 0.2 mm |
| Infill | 20% |
| Walls | 4 to 6 wall loops ("Wall loops" in Bambu Studio; the default is 2), so the 2.4 mm walls come out solid |
| Supports | Not needed |
| Bed | Fits any printer (under 10 x 7 cm) |

## Assembly

1. Fit the board into the bottom: the 4 pins go into the holes at the corners of the board.
2. Put the 3 button pins into the holes of the lid from the inside (wide end inside).
3. Close the lid and press: it locks by friction and holds the board.

The network jack, power jack, USB, HDMI and microSD card stay reachable through the openings. The P8/P9 pin headers are exposed on top.

## Versions

- **Version 2 (current):** 2.4 mm walls (were 1.2) and 1.6 mm bottom and lid (were 1.2). Around the openings under the board (micro-HDMI, microSD and mini-USB) the wall has an outer recess and thins to 1.2 mm, so the plugs go in as far as in version 1. The lid fit and the pins did not change. Name and the POWER/RESET buttons engraved on the lid.
- **Version 1:** thin walls, in `v1-thin-walls/`.

## Rebuilding the files

The source is OpenSCAD, in `src/`. `./build.sh` regenerates the STL files and `preview-closed.png` inside Docker (Debian trixie, OpenSCAD 2021.01 and the SN Pro font). The texts on the lid, with their font, size, position and depth, are set in `src/cases/bbb.scad` (`"labels"`).

## Credits and license

The case is generated with [ShimonBox](https://github.com/ubitux/shimonbox) by Clément Bœsch (commit c644a59, 2019-01-27), whose BeagleBone Black case had already been printed and tested by its author. Our changes are in `src/case.scad` and `src/cases/bbb.scad`, marked with "RetroBay Play" comments.

ISC license: see [LICENSE](LICENSE).
