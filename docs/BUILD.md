# Building and releasing FixSomeBits ScreenSaverPack

## Requirements

- Windows 10 or 11 with Windows PowerShell 5.1 (or PowerShell 7)
- [Inno Setup](https://jrsoftware.org/isdl.php) 6.5 or later
  (`winget install JRSoftware.InnoSetup`). `ISCC.exe` is found automatically in the default
  installation folders, in `PATH`, via the environment variable `ISCC` or with `-ISCC <path>`.
- For signed builds: `signtool.exe` from the Windows SDK (found automatically) and a code
  signing certificate - or your own signing tool via `-SignCommand`.
- Internet access to `github.com` (download of the screen saver releases).

## Project layout

| Path | Purpose |
|---|---|
| `packages.json` | The screen savers of the pack: repository, release tag, ZIP asset(s) with SHA-256, path of the 64-bit `.scr` and the documentation files inside the ZIP, description in all languages of the setup, per-user data folders. Also `packVersion`, the version of the pack. |
| `installer\ScreenSaverPack.iss` | Inno Setup script (UTF-8 with BOM). Components, files and texts of the screen savers are generated from `packages.json`. |
| `installer\messages.iss` | Own texts of the setup in all languages (UTF-8 with BOM) |
| `tools\Fetch-Payload.ps1` | Downloads and verifies the releases and fills `payload\` |
| `tools\Build.ps1` | Fetch + compile + checksum + release notes |
| `build.cmd` | Starts `tools\Build.ps1` (passes all parameters) |
| `docs\release-notes-template.md` | Template for the GitHub release text |
| `downloads\`, `payload\`, `dist\` | Generated, not in git |

## Building

```bat
build.cmd
```

creates an **unsigned** test build:

1. `tools\Fetch-Payload.ps1` downloads the release ZIPs listed in `packages.json` to
   `downloads\` (existing files with the right SHA-256 are reused), checks the SHA-256 of
   every ZIP, extracts the `.scr` files and documentation to `payload\<name>\`, checks that
   each `.scr` is a PE file for the expected CPU and that its Authenticode signature is
   valid, and generates `payload\packages.iss`, `payload\descriptions.iss` and
   `payload\payload.json`.
2. Inno Setup compiles `installer\ScreenSaverPack.iss`.
3. The script prints the SHA-256 of the setup and writes the release text.

Result in `dist\`:

- `ScreenSaverPack-<version>-Setup.exe`
- `ScreenSaverPack-<version>-release-notes.md` - release text for GitHub, incl. the table
  of screen savers and the SHA-256 checksums

If a SHA-256 or a signature does not match, the build stops - nothing is packed that was not
checked.

## Signing

```bat
build.cmd -Sign
build.cmd -Sign -CertThumbprint 0123456789ABCDEF0123456789ABCDEF01234567
```

Inno Setup signs the setup **and the uninstaller** during compilation (an uninstaller signed
afterwards is not possible, because it is embedded in the setup). The default command is

```
signtool.exe sign /fd sha256 /tr http://time.certum.pl /td sha256 /sha1 <thumbprint> /d ScreenSaverPack <file>
```

(`/a` instead of `/sha1 ...` without `-CertThumbprint`). With SimplySign Desktop, log in
first so that the certificate is available in the certificate store. `-TimestampUrl`
changes the time stamp server.

Any other signing tool can be used with `-SignCommand`. In the command, `$f` is replaced by
the quoted file name and `$q` by a double quote; the tool must return exit code 0 only if the
file has been signed (Inno Setup checks the signature afterwards):

```bat
build.cmd -Sign -SignCommand "$qC:\Tools\MySigner.exe$q $f"
```

After a signed build, `Build.ps1` checks the signature of the setup.

### Signing the uninstaller separately

If the signing tool cannot be called during compilation (e.g. because the setup is built on
another computer), the uninstaller can be signed in a separate step:

1. `build.cmd -PresignedUninstaller` stops and leaves
   `signed-uninstaller\uninst-<Inno Setup version>-<hash>.exe`.
2. Sign this file (keep its name) with any tool.
3. Run `build.cmd -PresignedUninstaller` again - the signed uninstaller is embedded.
4. Sign `dist\ScreenSaverPack-<version>-Setup.exe` and replace the SHA-256 in the release
   notes (`Get-FileHash dist\*.exe`), because signing changes it.

The uninstaller contains the version and copyright of the pack and depends on the Inno Setup
version, so it has to be signed again for **every** release.

## Release checklist

1. Set `packVersion` in `packages.json` and add an entry to `CHANGELOG.md`.
2. Update the table in `README.md` if screen savers or versions changed.
3. `build.cmd -Sign`
4. Test the setup on Windows 11 (install, select a screen saver, change the selection,
   uninstall).
5. Create the GitHub release `v<version>`: upload only `ScreenSaverPack-<version>-Setup.exe`
   and use `dist\ScreenSaverPack-<version>-release-notes.md` as the release text (it
   already contains the checksums).

## Updating a screen saver

1. In `packages.json`, change `version`, `tag`, the asset name(s) and the paths inside the
   ZIP (`scr`, `docs`) of the screen saver.
2. Run

   ```bat
   powershell -ExecutionPolicy Bypass -File tools\Fetch-Payload.ps1 -UpdateHashes
   ```

   This downloads the new release and writes its SHA-256 into `packages.json`.
   Check the signer printed by the script and review the change in `packages.json`.
3. Update the table in `README.md`, raise `packVersion`, add a `CHANGELOG.md` entry, build.

## Adding a screen saver

Add an entry to `packages.json` - the installer script needs no change:

| Field | Meaning |
|---|---|
| `id` | File name without `.scr` (also used for the documentation folder and `HKCU\Software\fixsomebits\<id>`) |
| `component` | Component name for the setup (`/COMPONENTS=`), lower case letters/digits, never change it later |
| `repo`, `version`, `tag` | GitHub repository and release |
| `license` | License of the screen saver (for the release notes) |
| `description` | Short description in every language of the setup (`en`, `de`, `cs`, ...), one line each |
| `userData` | Per-user data folders deleted on request when uninstalling, as Inno Setup constants (`{localappdata}\...`, `{userappdata}\...`) |
| `assets` | Release ZIP(s) with SHA-256 (use `-UpdateHashes`) |
| `scr` | `x64`: ZIP asset and path of the 64-bit `.scr` (the releases are 64-bit only) |
| `docs` | Files copied to the documentation folder (README, LICENSE, NOTICE, ...) |

Then update `README.md` (table, component names, settings table) and `NOTICE`.

## Adding a language

The language must be included in Inno Setup (`Languages\*.isl`).

1. Add it to `[Languages]` in `installer\ScreenSaverPack.iss` and to `$Languages` in
   `tools\Fetch-Payload.ps1` (code = name in the installer script).
2. Add its texts to `installer\messages.iss` and a `description` for every screen saver in
   `packages.json`.
3. Update the language list in `README.md`.

## Notes

- Never change the `AppId` in the installer script - it connects updates and the uninstaller
  with existing installations.
- The order of the entries in `packages.json` is the order in the setup.
