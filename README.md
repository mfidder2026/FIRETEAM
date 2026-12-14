<p align="center"><img src="plaatjes/logo.png" alt="FIRETEAM" width="720"></p>

An original top-down action game for the Commodore 64, written in Kick Assembler. You lead a team of three soldiers
across a scrolling battlefield. Everything is original work: the name, graphics, maps, texts and music.

This is the English version. A Dutch version is built from the same source (see [`LEESMIJ.md`](LEESMIJ.md), in Dutch).

**Download:** [`fireteam_en.d64`](https://github.com/mfidder2026/FIRETEAM/releases/latest/download/fireteam_en.d64)
(English) or [`fireteam.d64`](https://github.com/mfidder2026/FIRETEAM/releases/latest/download/fireteam.d64) (Dutch),
from the [latest release](https://github.com/mfidder2026/FIRETEAM/releases/latest).

## Screenshots

| | | |
|:---:|:---:|:---:|
| <img src="plaatjes/heli_vlucht.png" width="300" alt="Intro: the helicopter flies in over the jungle"> | <img src="plaatjes/heli_landing.png" width="300" alt="It lands and drops off the team"> | <img src="plaatjes/en_intro.png" width="300" alt="Title picture, scroller and parade march"> |
| Intro: the helicopter flies in over the jungle | It lands and drops off the team | Title picture, scroller and parade march |
| <img src="plaatjes/en_titel.png" width="300" alt="Title screen with attack march"> | <img src="plaatjes/en_briefing.png" width="300" alt="Briefing: the mission and your team"> | <img src="plaatjes/en_missie1.png" width="300" alt="Mission 1: the training ground"> |
| Title screen with attack march | Briefing: the mission and your team | Mission 1: the training ground |
| <img src="plaatjes/en_missie2.png" width="300" alt="Mission 2: the river"> | <img src="plaatjes/en_missie3.png" width="300" alt="Mission 3: the enemy camp"> | <img src="plaatjes/en_uitslag.png" width="300" alt="Debriefing: kills, stars and ranks"> |
| Mission 2: the river | Mission 3: the enemy camp | Debriefing: kills, stars and ranks |
| <img src="plaatjes/en_missie4.png" width="300" alt="Mission 4: the hostages, the freed pilots follow the team"> | <img src="plaatjes/en_missie5.png" width="300" alt="Mission 5: capture the flag"> | <img src="plaatjes/en_missie6.png" width="300" alt="Mission 6: the airfield"> |
| Mission 4: the hostages, the freed pilots follow the team | Mission 5: capture the flag | Mission 6: the airfield |
| <img src="plaatjes/en_missie7.png" width="300" alt="Mission 7: Hamburger Hill, hold the hilltop"> | <img src="plaatjes/en_missie8.png" width="300" alt="Mission 8: Operation Desert Storm"> | <img src="plaatjes/en_missie9.png" width="300" alt="Mission 9: Operation Polar Bear, by the frozen lake"> |
| Mission 7: Hamburger Hill, hold the hilltop | Mission 8: Operation Desert Storm | Mission 9: Operation Polar Bear, by the frozen lake |
| <img src="plaatjes/en_briefing10.png" width="300" alt="Briefing for mission 10"> | <img src="plaatjes/en_missie10.png" width="300" alt="Mission 10: the ruins, a hand grenade explodes"> | <img src="plaatjes/en_missie17.png" width="300" alt="Mission 17: the red planet, space suits and lasers on Mars"> |
| Briefing for mission 10 | Mission 10: the ruins, a hand grenade explodes | Mission 17: the red planet, space suits and lasers on Mars |
| <img src="plaatjes/en_missie11.png" width="300" alt="Mission 11: Operation Whirlwind, the airfield with the caged pilots"> | <img src="plaatjes/en_missie12.png" width="300" alt="Mission 12: Green Hell, a depot blows up across the river"> | <img src="plaatjes/en_missie13.png" width="300" alt="Mission 13: the island, the enemy fort"> |
| Mission 11: Operation Whirlwind, the airfield with the caged pilots | Mission 12: Green Hell, a depot blows up across the river | Mission 13: the island, the enemy fort |
| <img src="plaatjes/en_missie14.png" width="300" alt="Mission 14: the trenches"> | <img src="plaatjes/en_missie15.png" width="300" alt="Mission 15: the bunker"> | <img src="plaatjes/en_missie16.png" width="300" alt="Mission 16: the rail yard"> |
| Mission 14: the trenches | Mission 15: the bunker | Mission 16: the rail yard |

## Playing

Put `fireteam_en.d64` in drive 8 (in VICE: drag it onto the window), then type:

```
LOAD"FIRETEAM",8
RUN
```

1. **Intro**: a helicopter flies in over the jungle, lands in a clearing and drops off the team (fire or space skips
   it). Then the picture, title, scroller and a parade march. Press fire (joystick port 2) or space to load the game.
2. **Title screen**: logo, attack march and marching soldiers. Press fire to begin.
3. **Briefing**: the mission and your team.
4. **Mission**: the battlefield scrolls with your team. Move the crosshair with the joystick or W A S D.
   - **Tap fire** or **RETURN**: the team moves to the crosshair.
   - **Hold fire** or **RETURN** (a little longer than a tap): the team fires yellow tracers at the crosshair.
   - **SPACE**: the leader lobs a hand grenade at the crosshair, over walls. It explodes where it lands: nearby enemies
     go down and targets (a sniper nest, a tank, a radar dish) take heavy damage. Six grenades per mission (the green
     icon in the status bar); it does not hurt your own team.
5. **Debriefing**: fallen soldiers are replaced from a pool of 30 recruits. Every completed mission brings two new recruits as reinforcements. No recruits left: game over.

Seventeen missions, each with its own objective:

| # | Mission | Objective |
|---|---|---|
| 1 | Training ground | take out all enemy scouts |
| 2 | The river | cross the bridge and clear the north bank |
| 3 | The camp | clear the enemy camp |
| 4 | The hostages | open the cage in the prison camp; the two freed pilots follow your team back to the landing zone |
| 5 | Capture the flag | grab the enemy flag across the river and bring it back to your own base |
| 6 | The airfield | shoot up three parked planes and two fuel tanks (each takes several hits) |
| 7 | Hamburger Hill | take the bombed hilltop and hold it for 30 seconds while the enemy keeps coming |
| 8 | Operation Desert Storm | in the desert: take out the guards, then capture the oil well |
| 9 | Operation Polar Bear | in the snow, in white-grey camouflage: blow up both radar dishes and the fuel tanks |
| 10 | The ruins | in a bombed-out city: take out the snipers in their nests; they shoot from afar and accurately, walls give cover |
| 11 | Operation Whirlwind | at an airfield: free two pilots from a cage and bring them to the helicopter |
| 12 | Green Hell | deep in the jungle, across the river: blow up three ammunition depots |
| 13 | The Island | a tropical island with a fort: grab the enemy flag and bring it back to the landing boats |
| 14 | The Trenches | no man's land with trenches and barbed wire: silence three machine-gun nests that fire like snipers |
| 15 | The Bunker | an underground bunker complex: free the prisoners from their cell and take them up the stairs |
| 16 | The Rail Yard | a station with a marshalling yard full of wagons: clear it and seize the locomotive |
| 17 | The Red Planet | on Mars, in space suits with lasers: blow up the three transmitter dishes the enemy uses to call for backup |

From mission 11 on, every objective also requires all enemies to be taken out.

The status bar shows what is left: enemies, targets or seconds. Soldiers earn a star for every three kills and rise from
private to corporal, sergeant and lieutenant.

## Building

### What you need

| Tool | What for | Where to get it |
|---|---|---|
| zsh | the build scripts | standard on macOS; on Linux: `sudo apt install zsh` |
| Python 3 with [Pillow](https://pypi.org/project/pillow/) | graphics, maps, helicopter scene and music (`tools/*.py`) | `pip3 install pillow` |
| Java 8 or newer | runs Kick Assembler | macOS: `brew install openjdk` |
| [Kick Assembler](http://theweb.dk/KickAssembler/) 5.x | assembles the game and the intro | download `KickAss.jar` and set `KICKASS_JAR` |
| [VICE](https://vice-emu.sourceforge.io/) | `c1541` writes the `.d64` disks; `x64sc` plays them | macOS: `brew install --cask vice` |

The build was tested with Kick Assembler 5.14, OpenJDK 27, Python 3 and VICE 3.10 on macOS.

### Build

```bash
export KICKASS_JAR=/path/to/KickAss.jar
./bouw.sh
```

This regenerates the graphics, maps and music data, assembles the game and the intro in both languages and writes
`fireteam.d64` (Dutch) and `fireteam_en.d64` (English). If `c1541` is not on your `PATH`, set
`C1541=/path/to/c1541`.

### Build on Windows

`bouw.ps1` does the same as `bouw.sh` in PowerShell, without zsh. You need Python 3 with Pillow, Java, `KickAss.jar`
and VICE (the Windows GTK3 build, for `c1541.exe`).

```powershell
$env:KICKASS_JAR = 'C:\path\to\KickAss.jar'
$env:C1541 = 'C:\path\to\vice\bin\c1541.exe'   # if c1541 is not on your PATH
.\bouw.ps1          # everything, plus fireteam.d64 and fireteam_en.d64
.\bouw.ps1 test     # also game\build\test.prg: the game with the auto-player
```

If PowerShell refuses to run scripts: `powershell -ExecutionPolicy Bypass -File bouw.ps1`. The result is
byte-identical to the macOS build (tested with Kick Assembler 5.25, Python 3.13, Pillow 13, Temurin Java 21 and
VICE 3.10 on Windows 11).

Only the English game: `cd game && ./build.sh main.asm -define ENGLISH`. The English texts are in
`game/teksten_en.asm`; mission names and briefings are generated by `tools/maps.py` (the `en=` entries).

Two parts are not rebuilt from scratch, their results are in the repository:

- the title picture (`intro/plaatje.kla`), made once with an image generator;
- the music (`game/muziek.asm` and `intro/muziek.asm`): `bouw.sh` converts `muziek/mars.mid` (title: an attack march)
  and `muziek/parade.mid` (intro: a parade march) only when the author's `muziek.py` converter is present
  (`C64_SKILL=/path/to/folder`); otherwise it keeps the versions in the repository.

### Project layout

| Folder | Contents |
|---|---|
| `game/` | the game: `main.asm` (start-up, raster IRQ, flow), `spel.asm` (the mission), `doel.asm` (mission objectives), `schermen.asm` (menus), `teksten*.asm` (texts) |
| `intro/` | the intro: `heli.asm` (helicopter scene), `intro_laad.asm` (picture, scroller and loader) |
| `tools/` | Python generators for the graphics, maps, helicopter scene and music |
| `muziek/` | the music as MIDI |
| `plaatjes/` | the screenshots on this page |

The design notes (memory map, rules, graphics) are in [`ONTWERP.md`](ONTWERP.md), in Dutch.
