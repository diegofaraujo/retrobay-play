# RetroBay Play user manual

[Português](manual-de-uso.md)

A quick guide for the whole family: turning it on, picking a game, connecting a controller and turning it off.

---

## 1. Turning it on

1. Check that the power supply (5 V, round plug) and the HDMI cable are plugged into the box and the TV.
2. Press the box's **POWER** button (the little pin with "POWER" written above it on the lid).
3. Wait for the **"Let's play!"** screen. First the Beagle logo and some Linux text show up; that is normal and takes about a minute. Right before it, the name **RetroBay Play** shows up big for a moment.
4. Press the **PS** button in the middle of the controller to connect it. The controller's light stays on, steady, when it is connected.

> At the bottom, the home screen shows a coloured dot for each connected controller, in the same colour as its light: blue = player 1, red = player 2. If there are none, it says "No controllers".

---

## 2. The controller buttons

The screen uses letters (A, B, Y), but the controller has symbols. This is how they match:

| On screen | On the controller | What it does |
|---|---|---|
| **A** (green) | **✕** (bottom button) | Open, play, confirm |
| **B** (red) | **○** (right button) | Go back |
| **Y** (yellow) | **△** (top button) | Mark or unmark a favorite |
| **L / R** | **L1 / R1** (top bumpers) | Jump to the next letter in the list |
| arrows | D-pad or left stick | Move around the menus |
| — | **OPTIONS** | Same as A |
| — | **PS** (middle button) | Turn the controller on and, during a game, open the menu |

---

## 3. Home screen: picking a console

The cards sit side by side. Use **left/right** to choose and **✕** to open.

| Card | What it does |
|---|---|
| **Recently played** | The last 15 games opened, newest first |
| **Favorites** | The games marked with △ |
| **NES, Super Nintendo, Mega Drive, Game Boy Advance, Atari 5200, Arcade...** | Each console's list of games |
| **Controllers** | Connects a new controller (see section 6) |
| **Turn off** | Turns the console off (see section 7) |

A console only shows up if its folder has at least one game. **Arcade** groups the arcade games (Capcom CPS1, CPS2 and Neo Geo).

The console remembers the last console and the last game chosen, even after being turned off.

---

## 4. Game list

| To do this | Do this |
|---|---|
| Move through the list | **up/down**. Hold to go faster: the longer you hold, the faster it goes. |
| Jump letter by letter | **L1** (previous letter) and **R1** (next letter). A big bubble shows the letter. |
| Play | **✕** |
| Mark as favorite | **△**. Pressing it again removes it from the favorites. A star shows next to the name. |
| Go back to the home screen | **○** |

The game's cover shows on the right, if there is one (see section 9). In "Recently played" and "Favorites", each game also shows a tag with its console.

---

## 5. During a game

Press **PS** to open RetroArch's **Quick Menu**:

| Option | What it does |
|---|---|
| **Resume** | Back to the game |
| **Restart** | Starts the game from the beginning |
| **Save State** | Saves the exact moment of the game (a "save state") |
| **Load State** | Goes back to the moment saved with "Save State" |
| **Close Content** | Leaves the game and goes back to the game list |

Games with their own save (for example, the cartridge "battery" of RPGs) save by themselves, like on the real console. The console writes that save every minute and when the game is closed.

If a game does not start, the screen says "This game didn't start. Try another one!" and goes back to the list.

The Quick Menu shows in the same language as the screen.

---

## 6. Connecting a new controller

You only need to do this **once per controller**. After that, pressing **PS** is enough for it to connect by itself.

1. On the home screen, choose **Controllers** and press **✕**.
2. On the new controller, **hold SHARE and PS together** until the light blinks fast (two quick blinks in a row), then let go.
3. The screen shows "Looking for the controller...", then "Found it! Connecting..." and, at last, **"Controller connected!"**.
4. The controller's light colour shows the player number.

If it says "I couldn't find any controller" or "That didn't work this time", press **✕** to try again, with the controller blinking fast. To give up, press **○** (Cancel).

The same steps work for a controller that was connected before and stopped working: the console forgets the old pairing and pairs it again.

---

## 7. Turning it off

**From the menu:** choose the **Turn off** card and press **✕**. At the question "Turn off RetroBay Play?", move to **Yes** (right arrow) and press **✕** again. The screen says "See you next time!" and goes dark.

**With the button:** press **POWER** once (quickly). It does the same.

Only unplug the power supply **after** the screen goes dark and the board's little blue lights stop blinking. Unplugging it while the console is on can damage the memory card.

> **Note:** if the board is also connected to a computer by USB, it turns itself back on right after turning off, because the USB cable also powers it. In normal use, with the power supply only, it stays off until someone presses **POWER** again.

---

## 8. For adults: the full RetroArch

The kids' screen hides the settings. To change them (video, sound, emulator options, etc.):

1. On the home screen, **hold L1 and R1 together for 3 seconds**.
2. "Opening the full RetroArch..." shows up and RetroArch's grey menu opens.
3. To go back to the kids' screen: **Main Menu > Quit RetroArch**.

Changes made there apply to every game. If something looks wrong, see the [maintenance guide](maintenance.md).

---

## 9. Adding games and covers

The games live on the memory card, in the `games` folder, with a subfolder for each console (`nes`, `snes`, `megadrive`, `gba`...). The `README.txt` file in that folder has the full table of folders and file types.

- **New games** show up by themselves: copy them to the right folder and go back to the home screen.
- **Covers** are optional: a PNG or JPG image **with the same name as the game** in a `covers` folder inside the console's folder. Example: `snes/covers/My Game.png`.
- **Arcade:** the arcade `.zip` files must not be unzipped, and they must match the emulator's version. The name shown on screen comes from the `names.txt` file in each folder.

How to copy files from a computer is explained in the [maintenance guide](maintenance.md#copying-games).

Only use games you own (original cartridges/CDs) or games distributed for free by their authors.

---

## 10. If something goes wrong

| Problem | What to do |
|---|---|
| The controller does not turn on or connect | Press **PS**. If that does not work, charge the controller with the USB cable and try again. If it still fails, connect it again from the **Controllers** card. |
| The game froze | Press **PS** and choose **Close Content**. If not even the menu opens, press **POWER** once and wait for it to turn off. |
| The screen went black and nothing responds | Hold **POWER** for about 8 seconds to force it off, wait 10 seconds and turn it on again. |
| A console disappeared from the home screen | Its folder is empty, or the memory card has a problem. |
| Nothing shows on the TV | Check the HDMI cable and the TV input. Turn it off and on again with the HDMI already plugged in. |
| The console's clock is wrong | That is normal: the board has no clock battery. It does not affect the games. |
| No sound | Check the TV volume. The sound comes through HDMI. |
