---
title: Install ADD Light
description: Download ADD Light for Windows 11, macOS or Linux, install it, and open your photo library.
order: 10
verified: 0.7.1
---

Download the file for your system from the [latest release](https://github.com/DanielPierre2023/add-light/releases/latest) and install it. In the file names, `<version>` stands for the version number, for example `0.7.1`.

## Windows 11

1. Open the [latest release](https://github.com/DanielPierre2023/add-light/releases/latest).
2. Download `add-light-<version>-windows-x64.msi`. It fits most PCs (Intel and AMD, 64-bit).
3. Run the file. The first page asks who to install ADD Light for. **Only for me** is the default: it needs no administrator permission and installs to `%LOCALAPPDATA%\Programs\ADD\ADD Light`. **Everyone on this computer** asks for an administrator and installs to `C:\Program Files\ADD\ADD Light` (`Program Files (x86)` for the 32-bit build). Upgrades stay in the folder you chose.
4. At the end, choose the option to start ADD Light.

For a Snapdragon or other Arm PC, download `add-light-<version>-windows-arm64.msi` instead. For a 32-bit Windows, download `add-light-<version>-windows-x86.msi`.

Upgrading from an installer older than 0.6.0 also keeps ADD Light in the folder it was installed in. An upgrade uses the folder that the earlier install recorded and does not check that it still exists, so if you deleted that folder, the upgrade creates it again.

To run it without installing, download `add-light-<version>-windows-x64-portable.zip`. Portable builds for `arm64` and `x86` are on the release page too.

## macOS

1. Download `add-light-<version>-macos-universal.dmg`. It works on Apple silicon and Intel Macs, and is signed and notarized.
2. Open the file and install ADD Light.

## Linux

The release has these files for `x86_64` and `aarch64` (Arm). Replace `x86_64` with `aarch64` on Arm.

| File                                         | Notes                                                    |
|----------------------------------------------|----------------------------------------------------------|
| `add-light-<version>-linux-x86_64.AppImage` | Runs anywhere.                                           |
| `add-light-<version>-linux-x86_64.flatpak`  | Sandboxed. Install with `flatpak install --user <file>`. |
| `add-light-<version>-linux-x86_64.deb`      | For Debian and Ubuntu.                                   |
| `add-light-<version>-linux-x86_64.rpm`      | For Fedora, RHEL and openSUSE.                           |
| `add-light-<version>-linux-x86_64.tar.gz`   | Unpack anywhere.                                         |

RISC-V and FreeBSD builds are on the release page too. On a Wayland desktop, ADD Light runs through XWayland when it is available, because only X11 gives it file drag-and-drop.

## Install with ADD Launcher

[ADD Launcher](https://github.com/DanielPierre2023/craft-launcher) lists ADD Light and can install and update it for you. On Windows it installs the release `.msi`.

## In a web browser

The release also has `add-light-web-<version>.zip`, a static site that runs ADD Light in a modern browser. Host it on any static web server.

## First run

1. Start ADD Light. It opens your library at `~/Pictures/ADD Light Library`. A new library starts with demo photos.
2. To bring in your own photos, see [Import photos](../guides/import-photos.md).

## Still stuck?

Open an issue in the [issue tracker](https://github.com/DanielPierre2023/add-light/issues).
