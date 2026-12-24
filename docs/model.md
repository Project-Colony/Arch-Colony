# The model

How Arch Colony is assembled. The reasons are in [principles.md](principles.md).

## Four layers

```
┌──────────────────────────────────────────────────────────────────┐
│  4. IMAGES        archiso profiles, one bootable ISO each        │
│                   iso/base, iso/install                          │
├──────────────────────────────────────────────────────────────────┤
│  3. PROFILES      meta-packages: what gets installed together    │
│                   colony-base  colony-desktop-*  colony-hardened │
├──────────────────────────────────────────────────────────────────┤
│  2. OVERLAY       the [colony] repository                        │
│                   only what does not exist upstream              │
├──────────────────────────────────────────────────────────────────┤
│  1. BASE          [core] [extra] [multilib], from Arch's mirrors │
│                   used as is, never rebuilt                      │
└──────────────────────────────────────────────────────────────────┘
```

Each layer depends only on the ones below it. An image is made of profiles, a profile is
made of packages, and a package comes from the overlay or from the base.

Layer 3 is still a plan: none of its meta-packages exists yet. Until they do, the images
list their packages one by one in `packages.x86_64`, and the installer adds the firewall
itself.

### Layer 1: the base

Arch's mirrors, unmodified. An installed system keeps the `/etc/pacman.conf` that Arch's
`pacman` package ships, with `archlinux-keyring` as the root of trust, and the installer
only adds the `[colony]` section to it. There is no priority, no `IgnorePkg` and no version
pinning. `[multilib]` is commented out by default, as it is on Arch.

### Layer 2: the `[colony]` overlay

One repository. The two image profiles declare it before `[core]`, and the installer
appends it to the end of `/etc/pacman.conf`, after Arch's repositories. The position shadows
nothing, since the [no-shadowing rule](principles.md#2-the-overlay-never-shadows-an-arch-package)
forbids a shared name. It would only matter if a name existed on both sides by accident:
pacman takes the first repository that has it, which is `[colony]` while an image is built
and Arch on an installed system.

What the overlay contains, family by family, is listed in
[packages/README.md](../packages/README.md#families).

### Layer 3: the profiles

A profile is a meta-package with no content of its own. Installing Arch Colony will mean
installing `colony-base` and one desktop edition, plus `colony-hardened` for those who want
it.

```
colony-base
├── colony-keyring, colony-mirrorlist
├── linux-hardened, linux-hardened-headers
├── colony-hardening-sysctl
└── colony-firewall-control

colony-desktop-hyprland          colony-desktop-plasma
├── colony-base                  ├── colony-base
├── hyprland, waybar, ...        ├── plasma-meta, ...
├── colony-theme-hyprland        ├── colony-theme-plasma
└── colony                       └── colony

colony-hardened   (optional, opt-in)
├── auditd, usbguard, aide, fapolicyd
└── colony-hardening-profiles
```

### Layer 4: the images

`iso/base` is the smallest image that boots, and `iso/install` is the installer people
download. The two editions of [ADR-0005](decisions/0005-two-editions.md), Hyprland and
Plasma, will be two more `archiso` profiles that share everything they can. An image
should add nothing that is not packaged: it chooses packages, with a minimal `airootfs` for
the live session. The installer
[does not fully meet that yet](../iso/README.md#what-a-profile-may-contain).

## Following upstream

Arch sends us two things, packages and decisions, and they must not be confused.

Packages arrive on their own, all the time: Arch's mirrors serve users directly. We have
nothing to do, which is what the no-shadowing rule buys.

Decisions have to be looked for. Arch sometimes changes something that concerns us without
touching a package we ship: a `mkinitcpio` default, a move to `dracut`, a change in the boot
chain, a replacement for `netctl`. The goal is a periodic job that reads Arch's
announcements and opens an issue when an upstream decision invalidates one of ours. It does
not exist yet, and until it does the watching is done by hand.

The decisions are the part that gets forgotten, and the part that breaks derivatives.

## The way out for SELinux

The no-shadowing rule forbids shadowing the base, and SELinux requires it. The two are kept
apart instead of making an exception:

```
[colony]           never shadows the base, for everyone
[colony-selinux]   shadows the base, explicit opt-in
```

A user who enables `[colony-selinux]` explicitly agrees to leave the guarantee behind. They
get `systemd`, `coreutils`, `pam`, `shadow` and `util-linux` rebuilt by us, and so they get
security fixes at our pace instead of Arch's. The repository is to be disabled by default,
and enabling it a deliberate act, documented with what it costs. It does not exist yet: it is
[milestone J6](roadmap.md#j6-selinux-as-an-opt-in).

This makes it possible to start on SELinux without putting the main distribution's
stability at stake, and to drop it without breaking anything if the cost turns out to be
unbearable. See [ADR-0003](decisions/0003-lsm-in-stages.md).

## The boundary with the other Colony repositories

Arch Colony packages the Colony programs and does not modify them. A fix in Colony Firewall
Control (CFC) is made in CFC. What is written here is the `PKGBUILD`, the systemd units that
integrate the program, and the default configuration.

The contract with each program has three points: an artefact that can be installed, a
stable interface (paths, units, sockets), and a `colony.json` manifest that follows the
schema of Project-Colony-Resources. What is behind that interface is not our business.

CFC is therefore a black box. The integration is designed against its interface, which is
a package, units and a socket, and not against its source code, which moves.

## Repository layout

```
docs/            principles, model, decisions, roadmap
docs/decisions/  one ADR per structural choice, never rewritten, only superseded
packages/        one directory per [colony] package: PKGBUILD and files
iso/             archiso profiles and the scripts that build an image
repo/            local package builds, and the offline key generator
tools/           development tools, run by hand and by CI
.github/         CI, and the workflow that builds, signs and publishes releases
```
