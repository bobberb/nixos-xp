# NixOS XP

[Win98](https://github.com/bobberb/nixos-win98) · **XP** · [Win7](https://github.com/bobberb/nixos-win7)

Luna Blue on KDE Plasma 6. A green Start button, a two-column menu and the XP Meadow wallpaper, with a matching Welcome screen and an original NixOS boot animation. No Windows disc required.

![Luna desktop with the Start menu open](screenshots/start.png)

| Boot · Plymouth | Welcome · SDDM |
| --- | --- |
| ![NixOS XP boot](screenshots/boot.png) | ![Welcome screen](screenshots/login.png) |

![XP Meadow desktop](screenshots/desktop.png)

![Dolphin](screenshots/files.png)

![KWrite and KCalc](screenshots/apps.png)

![LibreOffice Writer](screenshots/writer.png)

## Install

Add this input to your NixOS flake:

```nix
inputs.xp.url = "github:bobberb/nixos-xp";
```

With `xp` in scope in `outputs`, add `xp.nixosModules.default` to your system’s `modules` list. Rebuild and reboot. The [module](desktop.nix) enables Plasma 6, SDDM and Plymouth, sets system-wide desktop defaults and installs LibreOffice Qt. Remove competing greeter and boot theme settings first. Home Manager is not required.

**Try a fresh user first.** Existing Plasma settings take precedence over system defaults. To replace a saved layout, back up your Plasma configuration, then open System Settings → Colours & Themes → Global Theme, choose **Luna (XP)** and apply the desktop layout as well as the appearance. This replaces existing panels and widgets.

For the [theme files](luna.nix) alone, without activating anything:

```sh
nix build github:bobberb/nixos-xp
```

## Reproduce the gallery

On x86-64 Linux with KVM available to the Nix builder, run from a checkout:

```sh
nix build .#checks.x86_64-linux.boot-gallery -o result-boot
nix build .#checks.x86_64-linux.gallery -o result-desktop
```

The [boot VM](boot-gallery.nix) holds the splash before starting SDDM. The [desktop VM](gallery.nix) signs in as a disposable user and launches the applications. Auto-login, sample notes and simulated input are confined to the test VM.

## Credits and contributions

The desktop, Start menu, Welcome screen, XP Meadow illustration and themes are from [jeyjey12347/plasma-xp-overlay](https://github.com/jeyjey12347/plasma-xp-overlay). See [upstream credits](https://github.com/jeyjey12347/plasma-xp-overlay/blob/3bdedf5a5e1631abde5b607af9e2a8b4008e125e/CREDITS.md) for the Wine Tahoma replacement, KDE components and individual licences. The artwork is CC BY-SA 4.0; upstream code and fonts retain their respective licences. This repository’s Nix integration and Plymouth theme are [GPL-3.0](LICENSE).

Keep Luna Blue as the default. For changes inspired by other themes, credit the source, include its licence and compare before/after screenshots from the same VM.
