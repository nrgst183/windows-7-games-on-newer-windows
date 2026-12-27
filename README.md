# Windows 7 Games: high refresh rate and display scaling

A small patcher that makes the games from Windows 7 smooth on 120/144/240 Hz displays, opens them at
a sensible size on high-DPI screens, and lets them run on Windows 10 and 11.

**No game files are included.** The games belong to Microsoft. You need your own copy of 64-bit
Windows 7; the patcher changes a copy of your files and never touches the originals.

| Game | Before | After |
|---|---|---|
| Solitaire, FreeCell, Spider Solitaire, Hearts, Minesweeper, Mahjong Titans | 30 fps | Your display's refresh rate |
| Chess Titans | No limit (thousands of fps, tearing) | Your display's refresh rate, with vsync |
| Purble Place | 30 fps | Animations at the refresh rate; the game itself keeps its original speed |

## How to use it

Download this repository (**Code > Download ZIP**), unpack it, and choose one way to supply your original
64-bit games:

- **Drop them in.** Copy the games into the **`Original Games`** folder and double-click **`Patch Games.cmd`**.
- **Drag them on.** Drag the game `.exe` files, or a folder with the games, onto **`Patch Games.cmd`**.
- **Use a disc image.** Drag a 64-bit Windows 7 ISO onto **`Patch Games.cmd`**. This needs
  [7-Zip](https://www.7-zip.org).

It patches the games and then installs them to `C:\Program Files\Microsoft Games`, with shortcuts in the Start
menu's **Games** folder. Windows asks for administrator rights for the installation. If you say no, you can still
play them from the new `Microsoft Games` folder next to the script.

On a Windows 7 PC, the games are in `C:\Program Files\Microsoft Games`. You don't need all of them, but an
`.exe` does not work by itself. Each game also needs its language folder (such as `en-US`) and these files:

| Game | Also needed |
|---|---|
| Solitaire, FreeCell, Spider Solitaire, Hearts | `CardGames.dll`, from `C:\Windows\System32` on Windows 7 |
| Chess Titans | `Chess.dll` |
| Mahjong Titans | `Mahjong.dll` |
| Minesweeper | `MineSweeper.dll` |
| Purble Place | `PurblePlace.dll`, `PurblePlace2.dll` |

To patch without installing, use PowerShell and leave out `-Install`:

```powershell
.\Patch-Win7Games.ps1 "D:\Win7_SP1_x64.iso" -Destination "D:\Games\Microsoft Games"
```

## What it changes

- **Frame rate.** Most of the games advance in fixed steps of 1/30 second. The patch reads the refresh rate
  of the main display at startup (limited to 30-500) and uses it for the clock and for every animation
  constant, so things move at the same speed, only smoother. Restart a game after changing the refresh rate.
- **Window size.** The games ignored display scaling below 200%. A window that still has its default size is
  now scaled to your setting and kept on screen. A size you chose yourself is left alone.
- **Windows 10 and 11.** The games no longer quit when Game Explorer, which newer Windows versions removed,
  is missing. If it is there, the parental controls check still runs. The check of the Windows edition policy
  that turns the games off is skipped.

Every file is checked by SHA-256 before and after patching. An exe that is not the expected original is
skipped, never guessed at. The changes are readable in [`patches`](patches), and the code behind them is in
[`src`](src).

## Good to know

- Only the 64-bit games are supported. The ones used here are version 6.1.7600.16385, from an English
  Windows 7 Ultimate SP1 disc.
- Internet Backgammon, Checkers and Spades are not included, because their servers are gone.
- The patched programs are not signed, so Windows may warn about them.
- Tested on Windows 10 at 144 Hz and 150% scaling: starting, dealing or starting a game, and window sizes.
  Full playthroughs were not tested. Please open an issue if something runs too fast or looks wrong.
- To undo it, delete `C:\Program Files\Microsoft Games` and the **Games** folder in the Start menu. Saved games and statistics are kept in
  `%LOCALAPPDATA%\Microsoft Games`.

## License

The patcher and everything else in this repository is under the [MIT License](LICENSE). That does not cover
the games, before or after patching: they remain Microsoft's, so please do not share the patched files.

Not affiliated with or endorsed by Microsoft. Windows and the names of the games are trademarks of Microsoft.
