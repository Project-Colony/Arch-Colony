<div align="center">

<img src="assets/banner.webp" width="880" alt="Arch Colony: Arch Linux, plus one signed repository. Behind the name, a space colony of armoured rings around a blue planet">

A distribution based on Arch Linux, for desktop users who want to choose which
programs reach the network. The firewall is on from the first boot.

[![Latest release](https://img.shields.io/github/v/release/Project-Colony/Arch-Colony?label=release&color=a1662f)](https://github.com/Project-Colony/Arch-Colony/releases/latest)
[![CI](https://github.com/Project-Colony/Arch-Colony/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Project-Colony/Arch-Colony/actions/workflows/ci.yml)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-a1662f)](LICENSE)
[![Platform: x86_64](https://img.shields.io/badge/platform-x86__64-a1662f)](#install)

[Install](#install) | [Documentation](docs/README.md) | [Privacy](#privacy) | [Releases](https://github.com/Project-Colony/Arch-Colony/releases)

</div>

Arch Colony is Arch Linux, with the same repositories, mirrors, `pacman` and
keys, plus one signed repository, `[colony]`, for packages Arch does not have,
such as the [Project Colony](https://github.com/Project-Colony) programs. It is
not a fork: Arch's packages are never rebuilt, and `pacman -Syu` brings them
from Arch's mirrors. No package in `[colony]` may have the name of one of Arch's
([the no-shadowing rule](docs/decisions/0002-no-shadowing.md)).

> [!NOTE]
> Status: early (0.1.x), with three of the seven [milestones](docs/roadmap.md)
> done. The image installs a working system, with a console or one of 21
> desktops in their stock configuration. The Hyprland and Plasma editions with
> the Colony look do not exist yet, nor does the rest of the hardening
> (AppArmor, auditd, SELinux). Before it is published, each release is installed
> offline in a virtual machine and must boot with the firewall running. No
> desktop is tested that way.

## What it adds

| | |
|---|---|
| Firewall | [Colony Firewall Control](https://github.com/Project-Colony/Colony-Firewall-Control), which filters before the network comes up. DNS, DHCP, NTP, `pacman` and `ssh` are allowed from the start, other programs wait for your answer. On a new installation other machines cannot connect to yours either, except to SSH if it runs and for `.local` names, until you allow a program or a port. An update of an older installation leaves incoming connections as they were. |
| Kernel | `linux-hardened`, Arch's own package |
| Installer | Calamares, with every package of `[core]` and `[extra]` on offer |
| `colonyctl` | `status` shows what runs and what protects the machine, `update` is `pacman -Syu` |

## Install

Download the image (about 1.9 GB), its `.sig` and `.sha256` files and
`colony.gpg` from the
[latest release](https://github.com/Project-Colony/Arch-Colony/releases/latest),
then check them:

```sh
# must show 5CD2 FCA1 3E69 1C65 A354  780D 80C1 18F7 74E6 C43F
gpg --show-keys --with-fingerprint colony.gpg
gpg --import colony.gpg
gpg --verify archcolony-YYYY.MM.DD-x86_64.iso.sig archcolony-YYYY.MM.DD-x86_64.iso
sha256sum -c archcolony-YYYY.MM.DD-x86_64.iso.sha256
```

Write the image to a USB stick with `dd`, or Rufus in DD mode (Ventoy and Rufus'
ISO mode do not work), and boot it on a UEFI machine with Secure Boot off. It
asks, in French, whether to turn the network on (`o` or `y` for yes, off by
default), then opens the installer. Desktops are downloaded, so an offline
install gives a console system. No disk layout is preselected; "Erase disk"
wipes the whole disk you pick.

## Documentation

| | |
|---|---|
| [Principles](docs/principles.md) | what Arch Colony refuses to touch, and why |
| [Model](docs/model.md) | the four layers, and how Arch's changes are followed |
| [Roadmap](docs/roadmap.md) | milestones J0 to J6, and how each one is checked |
| [Decisions](docs/decisions/README.md) | one record per structural choice |

The [index](docs/README.md) lists every page.

## Code signing policy

Images, their checksum files, `[colony]` packages and the repository databases
are signed with the project's OpenPGP key. The commands above check an image,
and `pacman` checks the rest itself. The release workflow holds only a signing
subkey; the primary key stays with the maintainer. Fingerprints and details:
[docs/signing.md](docs/signing.md).

## Privacy

Arch Colony sends no telemetry and has no server of its own. The live image
contacts nothing until you turn its network on. From then on it uses time and
DNS servers, `archlinux.org`, Arch's mirrors and GitHub, as an installed system
does. GitHub serves `[colony]` and sees the IP address of every download. Every
host, and why: [docs/privacy.md](docs/privacy.md).

## License

GPL-3.0-or-later, see [LICENSE](LICENSE), except
[`tools/gen-netinstall.py`](tools/gen-netinstall.py) and the package tree it
generates for the installer. Their desktop, greeter and driver tables come from
[archinstall](https://github.com/archlinux/archinstall), so they are
GPL-3.0-only.
