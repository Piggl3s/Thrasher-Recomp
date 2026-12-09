# Thrasher: Skate and Destroy — PS1 static recompilation

<a href="https://recomplauncher.com"><picture><source media="(prefers-color-scheme: dark)" srcset="https://recomplauncher.com/assets/press/launcher/badge-light.svg"><img alt="Get it on RecompLauncher" src="https://recomplauncher.com/assets/press/launcher/badge-dark.svg" height="48"></picture></a>

**Someone needed to recompile Rockstar's greatest game!**

With all the noise about GTA 6, this seemed like the right time to give some
love to the real classic: *Thrasher: Skate and Destroy*. 
This is an unofficial static recompilation of it (USA
disc), built on the [psxrecomp](https://github.com/mstan/psxrecomp) framework
and [recomp-ui](https://github.com/RetroPortingToolKit/recomp-ui).

**It's been played start to finish.** The game runs natively on Windows, the
FMVs work, memory cards save and load, and there's an optional widescreen mod.
Expect some bugs, though: this is a hobby bring-up and it hasn't had much
testing beyond one playthrough.

| | |
|---|---|
| Players | 2 |
| Region | USA |
| Disc serial | SLUS-00935 |
| Boot executable | `SLUS_009.35` |
| Platform | Windows x64 |
| Status | Completed once start to finish; expect some bugs |

## What is this?

An emulator pretends to be a PlayStation and interprets the game's machine code
as it runs. A static recompiler instead translates the game's code to C **ahead
of time**, so it can be compiled into a native Windows program. The result still
needs a small runtime that reproduces the PS1's graphics, sound, CD drive and
controllers, which psxrecomp provides.

**This repository contains no game data.** There is no disc image, no BIOS, no
game code and no assets from the game. Everything is made on your own PC from
your own disc.

## How do I play it?

There are no downloads. You build it yourself, once, from a disc you own. It
takes one command, but the first build is long.

1. Make a dump of your own **Thrasher: Skate and Destroy (USA)** disc as a
   single BIN/CUE image. It must match the digests in `game.toml`. Do **not**
   convert it to a 2048-byte `.iso`: the FMVs and audio need the raw sectors.
2. Install the [prerequisites](#prerequisites) (a few minutes, once).
3. Clone and build:
   ```powershell
   git clone --recurse-submodules https://github.com/Piggl3s/Thrasher-Recomp.git Thrasher
   cd Thrasher
   powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Disc "C:\path\to\Thrasher - Skate and Destroy (USA).cue"
   ```
4. Run `build-release\Thrasher.exe`. On first launch, pick your `.cue` file in
   the launcher.

The runtime uses the bundled MIT-licensed OpenBIOS by default, so you do not
need a retail BIOS.

### Prerequisites

- Git for Windows and Python 3:
  ```powershell
  winget install Git.Git Python.Python.3.12
  ```
- The build toolchain (compiler, CMake, Ninja): download
  `cmake-clang-v1-windows-x64.zip` from the
  [RetroPorting-Toolchains releases](https://github.com/RetroPortingToolKit/RetroPorting-Toolchains/releases/latest)
  and unzip it to `C:\retcomm-toolchain`. If you put it elsewhere, pass
  `-Toolchain <folder>` to `build.ps1`.

### Controls

Keyboard defaults (from `keybinds.ini`; editable in the launcher's Controls
page). Gamepads are set up in the launcher.

**Player 2 uses the same default keys as Player 1**, so set Player 2 to a second
pad or to **None** in the launcher.

## What works right now?

Tested:
- Boots from the disc through OpenBIOS, with sound and music.
- Intro animation and FMVs play, **provided `overlay_cache = false`** (see
  [Known issues](#known-issues-and-workarounds)).
- Menus and levels, with the keyboard and with an Xbox controller.
- **The whole game has been completed **, and it ran well.
- **Memory cards work**: saving and loading.
- **Widescreen (16:9)**, an optional experimental mod (see
  [Widescreen](#widescreen)).

Not tested yet:
- Two-player games, and Player 2 input in general.
- Widescreen in every level and on every screen. Expect edge-of-screen glitches
  in places.

Expect bugs. Thrasher always had a few but If you hit one you think is recomp related, see [How can I help?](#how-can-i-help).

### Widescreen

Open the launcher's **Mods** page and turn on **Widescreen (16:9)**, then start
the game. It is off by default, and with it off the game is the original 4:3.

It widens the 3D view during gameplay and keeps the HUD at its normal
proportions. The BIOS, FMVs and flat 2D screens (menus and so on) stay 4:3 on
purpose. It is **experimental**: it uses the framework's generic method, so
expect some rough edges at the screen sides, such as objects appearing late.
Please report any you find.

## Known issues and workarounds

### 1. FMVs cut out after about a second on every run after the first

**Symptom:** the intro and level-end FMVs play on the first run, then skip after
a second on later runs. Disc reads were clean in the run report
(`silent_reads: 0`), and it was independent of controller choice, multitap,
internal resolution, save data and mods.

**Suspected cause:** with `overlay_cache = true`, the runtime records streamed
overlays into `overlay_captures.json` and compiles them to native code, which
later runs load from `build-release\cache`. A natively compiled copy of some
overlay appears to behave differently from the interpreted original.

**Workaround:** keep `overlay_cache = false` under `[runtime]` in `game.toml`
(and in `build-release\game.toml`). Overlay code then always runs interpreted:
correct but slower. If FMVs break again, delete `build-release\cache` and
`build-release\overlay_captures.json`, then relaunch.

This has not been narrowed to a specific overlay unit or reported upstream yet.

### 2. Framework build fixes (already applied)

Two problems stop the stock `psxrecomp` framework building with the bundled
Windows clang toolchain: the framework's test-registration guard rejects two
test files that upstream master added without registering
(`test_audited_region_cache.py`, `test_debug_transport.py`), and the vendored
fmt 9.1.1 fails with "call to consteval function ... is not a constant
expression" on newer clang and libc++.

This repo pins a fork, [`Piggl3s/psxrecomp`](https://github.com/Piggl3s/psxrecomp)
(branch `thrasher-fixes`), that contains both fixes, so **you do not need to
apply anything by hand**. If you point the submodule back at upstream, you will
hit these two errors again until upstream fixes them.

## How can I help?

- **Test other parts of the game** (two players, saving, later levels) and note
  anything that crashes, hangs or looks wrong.
- **Report issues** with what you did, what you expected, what happened, and your
  `game.toml`. Please do not attach `overlay_captures.json`, `psx_freeze_dump_*`
  files or other files that contain game code or memory.
- **Help narrow the FMV issue** (Known issue 1): finding which overlay unit
  breaks when compiled natively would let the cache stay enabled.

## For developers

`scripts/build.ps1` wraps the steps below. It checks the prerequisites, builds
the emitters, generates the game C from your disc, and builds. Use
`-SkipEmitters` or `-SkipGenerate` to resume after a failure.

To run the steps by hand, in a PowerShell window:

```powershell
$env:PSXRECOMP_TOOLCHAIN_DIR = "C:\retcomm-toolchain"
$env:Path = "C:\retcomm-toolchain\bin;$env:Path"
& "C:\Program Files\Git\bin\bash.exe" psxrecomp/tools/ci/build_emitters.sh
python psxrecomp\psxrecomp_cli.py generate --config game.toml --project-root . --disc "C:\path\to\Thrasher - Skate and Destroy (USA).cue"
python psxrecomp\psxrecomp_cli.py rebuild --config game.toml --project-root . --build-dir build-release --no-pgo
```

Use Git's `bash.exe` explicitly: a plain `bash` can resolve to WSL's, which
fails without a Linux distro. Generation produces about 4.7M lines of C in 129
shards, so the first build takes a while.

### Project settings that matter

- **`game.toml`: `players = 2`** and **`CMakeLists.txt`: `MAX_PLAYERS 2`.** Thrasher
  is a two-player game; the scaffold defaulted both to 1.
- **`game.toml`: `[runtime] overlay_cache = false`.** Deliberate workaround for
  Known issue 1.
- **`game.toml`: `[widescreen]`** (`native_wide = false`, `gte_game_mode = true`,
  `hud_sprt_squash = true`). These only take effect while the Widescreen mod is
  on. `gte_game_mode` is what tells the runtime which frames are 3D gameplay;
  without it every frame stays 4:3.
- `game.toml` contains a `disc = "..."` path from the machine it was generated
  on. Change it to your own, or pass `--disc` on the command line.

### Symbols

`symbols.toml` → `python tools/sync_symbols.py` → `psx_symbols.h` (`PSX_FN_*`).
See `psxrecomp/docs/SYMBOLS.md`.

### Framework pins

The submodule gitlinks are authoritative; bump them deliberately.
`psxrecomp` points at the `Piggl3s/psxrecomp` fork (branch `thrasher-fixes`) and
`recomp-ui` at upstream. When updating `psxrecomp`, merge upstream `master` into
the fork's branch, rebuild, and check whether the two fixes are still needed.

## What is in this repo

| Path | What it is |
|---|---|
| `game.toml`, `game_options.toml` | Game and runtime configuration |
| `CMakeLists.txt`, `codegen_setup.c/.h` | Build definition for the native program |
| `seeds/ghidra_funcs.txt` | Function entry addresses used to seed the recompiler (addresses only) |
| `symbols.toml`, `psx_symbols.h`, `tools/` | Optional symbol names for recompiled functions |
| `catalog_identity.json`, `disc_probe.json`, `.recomp.json` | Disc fingerprints and project metadata (hashes, no game data) |
| `LICENSE` | PolyForm Noncommercial 1.0.0 |
| `scripts/`, `packaging/` | Release packaging helpers from the project scaffold |
| `mods/preloaded/` | The Widescreen mod (manifest only) |
| `thrasher_plugins.c` | Small plugin that selects the 16:9 view when the Widescreen mod is on |
| `assets/`, `launcher_assets/img/` | App icon and launcher box art (see `BOXART_SOURCE.txt`) |
| `psxrecomp/`, `recomp-ui/` | Framework (a fork with build fixes) and launcher UI (git submodules) |

Made on your PC and **never committed**: the disc image (`*.bin`, `*.cue`,
`disc/`), BIOS dumps, memory cards (`saves/`, `*.mcd`), `generated/` (C
translated from the game's executable), `build-release/` and its
`overlay_captures.json` and `cache/`, freeze dumps and run reports, and local
settings such as `settings.toml` and `input.ini`.

## License

This project's own files are licensed under the **PolyForm Noncommercial License
1.0.0**; see [`LICENSE`](LICENSE). In short, you may use and modify it for
noncommercial purposes. The license covers only the files in this repository: it
does not grant any rights to the game itself, which remains the property of its
owners.

## Legal and credits

*Thrasher Presents Skate and Destroy* was developed by Z-Axis and published by
Rockstar Games (1999). This is an unofficial fan project, not affiliated with or
endorsed by the original developers or publishers. All game names and
trademarks belong to their respective owners. You must own a legal copy of the game; this repository does
not contain or distribute it.

The framework, [psxrecomp](https://github.com/mstan/psxrecomp) by Matthew Stanley
and the RetroPortingToolKit team, is also licensed under PolyForm Noncommercial
1.0.0, which is why this project uses the same licence. The bundled OpenBIOS
is from [PCSX-Redux](https://github.com/grumpycoders/pcsx-redux) under the MIT
licence. See `psxrecomp/LICENSE` and `psxrecomp/THIRD_PARTY_ATTRIBUTION.md`.
