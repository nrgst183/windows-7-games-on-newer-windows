# Windows 7 Games on newer Windows

Patches the Windows 7 games to run on Windows 10 and 11, at your display's refresh rate instead of 30 fps,
in a window sized for high-DPI screens.

Works with Solitaire, FreeCell, Spider Solitaire, Hearts, Minesweeper, Mahjong Titans, Chess Titans and
Purble Place. **No game files are included.** You need your own 64-bit Windows 7 copies.

## How to use it

1. Download this repository (**Code > Download ZIP**) and unpack it.
2. Do one of these:
   - Copy your games into **`Original Games`** and double-click **`Patch Games.cmd`**.
   - Drag the games, their folder, or a Windows 7 ISO onto **`Patch Games.cmd`**. An ISO needs
     [7-Zip](https://www.7-zip.org).
3. Accept the administrator prompt. The games are installed with Start menu shortcuts.

On Windows 7, the games are in `C:\Program Files\Microsoft Games`. Keep each game's `.dll` files and language
folder (such as `en-US`) with its `.exe`. Solitaire, FreeCell, Spider Solitaire and Hearts also need
`C:\Windows\System32\CardGames.dll`.

To patch without installing:

```powershell
.\Patch-Win7Games.ps1 "D:\Win7.iso" -Destination "D:\Games"
```

## Good to know

- Games run at normal speed, only smoother. Restart them after changing your refresh rate.
- Purble Place's game logic stays at its original 30 steps per second. Only its animations are faster.
- The patch skips the missing Game Explorer check and the Windows edition policy that turns the games off.
- Your originals are never changed, and files that don't match the expected version are skipped.
- Tested on Windows 10 at 144 Hz, but not with full playthroughs. Please report any problems.
- To uninstall, delete `C:\Program Files\Microsoft Games` and the Start menu's **Games** folder.

The changes are in [`patches`](patches), and the code behind them is in [`src`](src).

## License

[MIT](LICENSE), for the patcher only. The games belong to Microsoft, so please don't share patched files.
Not affiliated with Microsoft.
