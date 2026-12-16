RETROBAY PLAY GAMES FOLDER
==========================

Put each game in its console's folder. .zip files work too (except PS1).
The console's screen (RetroBay Fusion) lists the games by itself: a console shows up on
the home screen as soon as its folder has a game (go back to the home screen to refresh).

Covers (optional): a PNG or JPG image with the same name as the game in a "covers"
folder inside the console's folder. E.g.: snes/covers/My Game.png
Arcade names: cps1/names.txt, cps2/names.txt and neogeo/names.txt
(file<TAB>game name).

Folder           Console                          Files                Emulator
---------------  -------------------------------  -------------------  ----------------
nes/             Nintendo (NES / Famicom)         .nes .fds .zip       FCEUmm
snes/            Super Nintendo                   .sfc .smc .zip       Snes9x 2005 (or 2002)
megadrive/       Mega Drive / Genesis / 32X       .md .bin .gen .32x   PicoDrive
mastersystem/    Master System                    .sms .zip            PicoDrive
gamegear/        Game Gear                        .gg .zip             PicoDrive
gameboy/         Game Boy                         .gb .zip             Gambatte
gameboy-color/   Game Boy Color                   .gbc .zip            Gambatte
gba/             Game Boy Advance                 .gba .zip            gpSP
ps1/             PlayStation                      .cue+.bin .chd .pbp  PCSX ReARMed
atari5200/       Atari 5200                       .a52 .bin            a5200
cps1/            Arcade Capcom CPS1               .zip (closed)        MAME 2003 (0.78)
cps2/            Arcade Capcom CPS2               .zip (closed)        MAME 2003 (0.78)
neogeo/          Arcade Neo Geo                   .zip (closed)        FinalBurn Neo

Arcade: do NOT unzip the .zip files; each one is a whole game. They must match the
emulator's version (CPS1/CPS2 = MAME 0.78; Neo Geo = FinalBurn Neo), or the game will
not open. neogeo.zip (the Neo Geo BIOS) must be in the neogeo/ folder.

Other folders
-------------
bios/        BIOS files (optional; PS1 and Atari 5200 run without them, but some PS1
             games need them)
saves/       saved games (created automatically)
states/      save states
screenshots/ screenshots

Free test games (homebrew, shared by their authors): the project's
homebrew/fetch-homebrew.sh script downloads them into the console folders.
Credits and licenses in HOMEBREW-CREDITS.md.

Only use copies of games you own (original cartridges/CDs) or games distributed
for free by their authors.

The console's screen (RetroBay Fusion)
--------------------------------------
Left/right pick the console, A opens it. In the list: up/down move (hold to go
faster), L/R jump by letter, Y marks a favorite, A plays, B goes back.
During a game: PS button > Quick Menu > Close goes back to the list.
"Controllers" on the home screen connects a new controller (hold SHARE + PS on it).
Full RetroArch (adults): hold L and R together for 3 seconds on the home screen.
