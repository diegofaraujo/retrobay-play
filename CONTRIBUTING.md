# Contributing to RetroBay Play

[Português](CONTRIBUTING.pt-BR.md)

Thank you for wanting to help! RetroBay Play is a small project kept in spare time, so a short,
focused change is the easiest one to accept. Issues and pull requests can be written in English
or Portuguese.

By taking part you agree to follow the [code of conduct](CODE_OF_CONDUCT.md). Security problems
go through the [security policy](SECURITY.md), not public issues.

## Where things go

- The game picker (the `menu/` folder) is [RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion),
  in its own repository: send menu changes there.
- Everything else is here: the case, the board files, the build scripts and the documentation.
- For a bug, open an issue with the steps to make it happen. For a new feature or a bigger
  change, open an issue first, so we can agree on it before you spend time on it.

## Testing

Say in the pull request what you tested and how.

- **Board files and scripts:** if you can, try them on a BeagleBone Black with a fresh card,
  following the [maintenance guide](docs/maintenance.md). The builds run in Docker (see
  "Rebuilding" in the guide), so nothing else needs to be installed on the PC.
- **Case:** change the OpenSCAD source in `case/src/` and run `case/build.sh`, which rebuilds the
  STL files and the previews in Docker. Commit only the STL files of the parts you meant to
  change: the others come out with the same shape but in a different order, which only makes
  the change bigger. If you printed it, a photo helps a lot.

## Documentation

The README and the documents in `docs/` exist in English and Portuguese:

| English | Português |
|---|---|
| `README.md` | `README.pt-BR.md` |
| `docs/user-manual.md` | `docs/manual-de-uso.md` |
| `docs/maintenance.md` | `docs/manutencao.md` |

Update both when you can; if you do not write Portuguese, say so in the pull request and it will
be translated. The user manual is read by families, so keep it free of technical words.

## Commits and pull requests

- Commit messages in English, with a short first line saying what changed.
- One subject per pull request.
- New scripts start with `# SPDX-License-Identifier: GPL-3.0-or-later` after the `#!` line.
- Never add or link game ROMs, BIOS files or other copyrighted games, not even in screenshots or
  test files. The homebrew script only downloads free games from their own authors.

## License

Each part keeps its license (see [Licenses](README.md#licenses)): scripts and settings
GPL-3.0-or-later, case ISC, documentation CC BY 4.0, HDMI overlay GPL-2.0-only. By sending a
contribution you agree that it is published under the license of the part it changes.
