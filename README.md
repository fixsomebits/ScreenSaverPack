# FixSomeBits ScreenSaverPack

**All FixSomeBits screen savers for Windows in one setup.**

ScreenSaverPack bundles the released FixSomeBits screen savers in a single installer: choose the ones
you want, install them with one setup and remove them again with one uninstaller
(*Settings > Apps > Installed apps*). The screen savers themselves are unchanged - the pack
contains exactly the signed `.scr` files of their GitHub releases.

## Included screen savers

| Screen saver | Version | What it shows | Builds | License |
|---|---|---|---|---|
| [BoingBallScreensaver](https://github.com/fixsomebits/BoingBallScreensaver) | [2.11.3](https://github.com/fixsomebits/BoingBallScreensaver/releases/tag/v2.11.3) | The Amiga Boing Ball demo with OpenGL, sound and many options | x64 | MIT |
| [DigitalRainScreenSaver](https://github.com/fixsomebits/DigitalRainScreenSaver) | [1.8.1](https://github.com/fixsomebits/DigitalRainScreenSaver/releases/tag/v1.8.1) | Falling "digital rain" with your own messages | x64 | GPL-3.0-or-later |
| [GoodNewsScreenSaver](https://github.com/fixsomebits/GoodNewsScreenSaver) | [1.8.3](https://github.com/fixsomebits/GoodNewsScreenSaver/releases/tag/v1.8.3) | Current positive news (and optionally general news) from RSS feeds | x64 | GPL-3.0-or-later |
| [KBEScreenSaver](https://github.com/fixsomebits/KBEScreenSaver) | [1.7.4](https://github.com/fixsomebits/KBEScreenSaver/releases/tag/v1.7.4) | Ken Burns slideshow of your own photos | x64 | GPL-3.0-or-later |
| [NerdScreenSaver](https://github.com/fixsomebits/NerdScreenSaver) | [1.7.2](https://github.com/fixsomebits/NerdScreenSaver/releases/tag/v1.7.2) | IT and internet terms with short explanations | x64 | GPL-3.0-or-later |
| [RandomScreensaver](https://github.com/fixsomebits/RandomScreensaver) | [1.4.2](https://github.com/fixsomebits/RandomScreensaver/releases/tag/v1.4.2) | A random installed screen saver (individual ones can be excluded) | x64 | GPL-3.0-or-later |
| [SlideShowScreenSaver](https://github.com/fixsomebits/SlideShowScreenSaver) | [1.6.3](https://github.com/fixsomebits/SlideShowScreenSaver/releases/tag/v1.6.3) | A slideshow about the Sun, the planets, the Moon and Pluto (texts in English) | x64 | GPL-3.0-or-later |
| [VideoWallScreenSaver](https://github.com/fixsomebits/VideoWallScreenSaver) | [1.5.4](https://github.com/fixsomebits/VideoWallScreenSaver/releases/tag/v1.5.4) | A video wall of public webcams, your own IP cameras and local videos (videos and streams via VLC) | x64 | GPL-3.0-or-later |

Details, screenshots and settings of each screen saver are described in its own repository.
The setup also installs the README, license and changelog of every selected screen saver
(see [Where the files go](#where-the-files-go)).

## Requirements

- 64-bit Windows 10 or Windows 11 (x64, or ARM64 with x64 emulation). The screen savers are
  64-bit builds; 32-bit Windows is not supported.
- Administrator rights - screen savers are installed to `C:\Windows\System32`, so that they are
  available for all users.
- VideoWallScreenSaver plays videos and camera streams with an installed VLC media player
  (64-bit, not included); webcam images also work without it.

## Installation

1. Download `ScreenSaverPack-<version>-Setup.exe` from the
   [latest release](https://github.com/fixsomebits/ScreenSaverPack/releases/latest) and run it.
2. Choose the screen savers (default: all) and click *Install*.
3. At the end, the setup can open the Windows *Screen Saver Settings*. Select a screen saver
   there; its own options are available under *Settings...*.

![Choosing the screen savers in the setup (German)](docs/screenshots/setup_de.png)

*Choosing the screen savers in the setup, here in German.*

The setup is available in 15 European languages (Čeština, Dansk, Deutsch, English, Español, Français,
Italiano, Nederlands, Norsk, Polski, Português, Suomi, Svenska, Русский, Українська). If one of them
matches the Windows display language, the setup uses it without asking. Otherwise it shows a short
selection dialog to choose one of these languages. To choose a language yourself, start the setup with
`/LANG=<language>`, e.g. `/LANG=english` (see [Silent installation](#silent-installation)).

If the Windows *Screen Saver Settings* or one of the screen savers are still open, the setup and the
uninstaller offer to close them first, so that the files can be replaced or removed.

**Already installed screen savers.** The pack uses the same file names as the `install.cmd`
scripts of the individual releases. Screen savers that are already installed are simply
replaced by the version in the pack; their settings are kept. The old file name of
BoingBallScreensaver up to version 2.5.x (`BoingBallSaver.scr`) is removed, and if it was the
active screen saver, BoingBallScreensaver becomes the active one.

**Changing the selection or updating.** Simply run the setup again - with the same or a newer
version of the pack. The current selection is preset; screen savers you deselect are removed.

### Silent installation

The setup supports the usual Inno Setup command line options, for example for software
distribution:

```bat
ScreenSaverPack-1.6.0-Setup.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
ScreenSaverPack-1.6.0-Setup.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /COMPONENTS="goodnews,kbe,random"
```

| Option | Meaning |
|---|---|
| `/SILENT`, `/VERYSILENT` | Install without wizard (with / without progress window) |
| `/SUPPRESSMSGBOXES` | No message boxes (together with `/SILENT` or `/VERYSILENT`) |
| `/NORESTART` | Never restart Windows, even if a file in use can only be replaced after a restart |
| `/COMPONENTS="..."` | Install only these screen savers (comma-separated, see below) |
| `/LANG=<language>` | Language of the setup: `czech`, `danish`, `dutch`, `english`, `finnish`, `french`, `german`, `italian`, `norwegian`, `polish`, `portuguese`, `russian`, `spanish`, `swedish`, `ukrainian` |
| `/LOG="file"` | Write a log file |

Component names for `/COMPONENTS`:

| Component | Screen saver |
|---|---|
| `boingball` | BoingBallScreensaver |
| `digitalrain` | DigitalRainScreenSaver |
| `goodnews` | GoodNewsScreenSaver |
| `kbe` | KBEScreenSaver |
| `nerd` | NerdScreenSaver |
| `random` | RandomScreensaver |
| `slideshow` | SlideShowScreenSaver |
| `videowall` | VideoWallScreenSaver |

The setup never selects a screen saver by itself (apart from replacing the old
`BoingBallSaver.scr` described above). A silent setup or uninstallation closes open *Screen Saver
Settings* and running screen savers of the pack without asking. Exit code `0` means success.
Without `/NORESTART`, a silent setup restarts Windows if a screen saver file was still in use and
can only be replaced during the restart.

## Uninstallation

Uninstall **ScreenSaverPack** in *Settings > Apps > Installed apps* (or *Control Panel >
Programs and Features*). The uninstaller

- closes open *Screen Saver Settings* and running screen savers of the pack (asks first),
- removes the screen savers of the pack from `C:\Windows\System32` (a file that is still in use,
  e.g. for another user, is removed after the next restart),
- removes the documentation folder,
- turns the screen saver off if one of the pack's screen savers was the active one, so that
  Windows does not point to a missing file,
- asks whether the **settings and data** of the screen savers should be deleted as well
  (default: *No*, so they are kept for a later installation).

Settings and data that can be deleted:

| Screen saver | Settings and data |
|---|---|
| all | `HKEY_CURRENT_USER\Software\fixsomebits\<screen saver>` |
| GoodNewsScreenSaver | `%LOCALAPPDATA%\GoodNewsScreenSaver` (news cache) |
| KBEScreenSaver | `%LOCALAPPDATA%\KBEScreenSaver` (log file) |
| NerdScreenSaver | `%APPDATA%\NerdScreenSaver` (your own terms) |
| VideoWallScreenSaver | `%APPDATA%\VideoWallScreenSaver` (settings, your own sources, optional log file) |

Silent uninstallation (settings are kept unless `/DELETESETTINGS` is given):

```bat
"C:\Program Files\fixsomebits\ScreenSaverPack\unins000.exe" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
"C:\Program Files\fixsomebits\ScreenSaverPack\unins000.exe" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DELETESETTINGS
```

Notes:

- Settings and the active screen saver are per user. The (un)installer runs with administrator
  rights and therefore handles the user account it runs under. If Windows asks for the
  password of a *different* administrator account (UAC), that account is meant - the settings
  of your own account are then kept. Settings of other users are never touched.
- KBEScreenSaver can also install itself for the current user only
  (`%LOCALAPPDATA%\Programs\KBEScreenSaver`, button in its settings). Such a copy does not
  belong to the pack; remove it with the `uninstall.cmd` of KBEScreenSaver.

## Where the files go

| What | Where |
|---|---|
| Screen savers (`<name>.scr`) | `C:\Windows\System32` |
| README, license, changelog of each screen saver | `C:\Program Files\fixsomebits\ScreenSaverPack\<name>\` |
| README, license and changelog of the pack, uninstaller | `C:\Program Files\fixsomebits\ScreenSaverPack\` |

## Building the setup

The repository contains no binaries. `build.cmd` downloads the pinned releases of the screen
savers (`packages.json`), verifies their SHA-256 and signatures and compiles the setup with
Inno Setup. See [docs/BUILD.md](docs/BUILD.md) for requirements, signing, updating a screen
saver and the release procedure.

## License

GPL-3.0-or-later with additional terms under section 7 of the GPL:
attribution of the author (7(b)) and marking of modified versions (7(c)).
See [`LICENSE`](LICENSE) and [`NOTICE`](NOTICE) for the exact wording.

The bundled screen savers are separate programs under their own licenses, which are
installed together with them:

- BoingBallScreensaver: MIT License - based on the original Amiga Boing Ball
  Screensaver by Sinphaltimus, continued by Markus Debus.
- All other screen savers: GPL-3.0-or-later with the additional terms of their own
  `NOTICE` file.
- The screen savers contain compiler runtime libraries (GCC runtime with the GCC Runtime
  Library Exception, mingw-w64 runtime, see [`licenses`](licenses)). The setup is created
  with [Inno Setup](https://jrsoftware.org/isinfo.php).

Copyright (c) 2026 Markus Debus

## Disclaimer / Haftungsausschluss

**EN:** This software is provided free of charge as a private, non-commercial
project, **without any warranty**. Use it at your own risk and keep backups.
Liability is limited to intent and gross negligence as far as the law allows;
mandatory statutory liability remains unaffected. Sections 15 to 17 of the GNU GPL v3 apply in addition.

**DE:** Diese Software wird unentgeltlich als privates, nicht-kommerzielles
Projekt bereitgestellt, **ohne Gewähr** für Fehlerfreiheit, Eignung für einen
bestimmten Zweck oder ununterbrochenen Betrieb. Die Nutzung erfolgt auf eigenes
Risiko; legen Sie vor dem Einsatz Datensicherungen an. Der Autor haftet nur für
Vorsatz und grobe Fahrlässigkeit (§§ 521, 523, 524 BGB); zwingende gesetzliche
Haftung bleibt unberührt. Ergänzend gelten die Abschnitte 15 bis 17 der GNU GPL v3.

## Contact

fixsomebits is a private, non-commercial hobby project.
Website: [www.fixsomebits.net](https://www.fixsomebits.net) · E-Mail: [info@fixsomebits.net](mailto:info@fixsomebits.net)
