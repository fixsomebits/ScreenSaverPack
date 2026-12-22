One installer for all FixSomeBits screen savers: choose the ones you want, install them with a single setup and remove them again via *Settings > Apps*.

## Included screen savers

| Screen saver | Version | Description | Builds | License |
|---|---|---|---|---|
{{COMPONENT_ROWS}}

The setup installs the 64-bit builds and needs 64-bit Windows 10 or 11 (x64, or ARM64 with x64 emulation).

## Installation

1. Download **{{SETUP_FILE}}** and run it (administrator rights are required, because screen savers are installed to `C:\Windows\System32`).
2. Select the screen savers you want.
3. Choose one in the Windows Screen Saver Settings (the setup can open them at the end).

Silent installation: `{{SETUP_FILE}} /VERYSILENT /SUPPRESSMSGBOXES` - see the README for all options.

The setup is available in 15 European languages. If the Windows Screen Saver Settings or one of the screen savers are still open, it offers to close them first.

Already installed copies of the same screen savers (installed with their own `install.cmd`) are simply replaced.

License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE); the screen savers keep their own licenses, which are installed together with them. The setup, the uninstaller and all screen savers are code-signed.

## SHA-256

```
{{SETUP_SHA256}}  {{SETUP_FILE}}
```

<details>
<summary>Included .scr files</summary>

```
{{SCR_SHA256}}
```

</details>
