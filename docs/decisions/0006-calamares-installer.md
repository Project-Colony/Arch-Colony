# ADR-0006 - Installer: Calamares with Colony branding

**Status**: accepted - 2026-08-19

## Context

An installer has to handle partitioning, LUKS2, the installation of the boot loader,
users, locales, time zone, keyboard and the generation of the initramfs, then survive
every hardware configuration we have not tested.

The Colony ecosystem is written in Rust with `iced`, and an installer of our own built
on `colony-ui` would be a perfect visual match.

## Decision

Calamares, with Colony branding and configuration modules. This is the model used by
EndeavourOS and Garuda.

## Consequences

We write QML and configuration, not an installer. Partitioning and encryption are
problems already solved and proven on real hardware we do not have. A first
installable ISO comes within reach quickly, which satisfies
[principle 6](../principles.md#6-every-milestone-boots).

In return, the installer will never quite look like the rest of the ecosystem:
Calamares uses Qt, `colony-ui` uses `iced`. The Plasma edition's Qt theme narrows the
gap on the Plasma side; on the Hyprland side the installer will stay visually foreign.
We accept that.

Calamares will also have to carry the setup steps specific to Arch Colony: seeding the
firewall's initial rule set, enabling system units and, if stage 2 of
[ADR-0003](0003-lsm-in-stages.md) happens, triggering an SELinux relabel.

## Amendment of 2026-08-20: the real cost, verified

The original text said "we write QML and configuration, not an installer". That was
incomplete.

**Calamares is not in Arch's repositories.** Verified: absent from `core`, `extra` and
`multilib`, and absent from `chaotic-aur` too. It exists only in the AUR (3.4.2, last
updated 2026-03-23, 6 votes, a sign that derivatives each maintain their own).

Choosing Calamares therefore means becoming its **packager**. The cost is bounded: its
eleven build and run-time dependencies are **all** in the official repositories:

```
kcoreaddons  kpmcore  libpwquality  qt6-declarative  qt6-svg  yaml-cpp
extra-cmake-modules  libglvnd  ninja  qt6-tools  qt6-translations
```

So it is a single `PKGBUILD` in `[colony]`, with no AUR chain behind it. And since
`calamares` does not exist upstream, it does not violate
[ADR-0002](0002-no-shadowing.md).

The recurring obligation, however, is real: Calamares is a Qt6/KF6 application, and
Qt and KDE Frameworks version bumps in Arch will break it periodically. Each breakage
is a rebuild on our side, between the moment Arch publishes and the moment our ISO can
be built again. That price is paid at every Qt cycle, not once.

The decision stands: this cost is still lower than that of writing an installer, and it
is exactly what EndeavourOS and Garuda do.

## Rejected alternatives

- A Colony installer of our own in Rust/iced would match the ecosystem visually in full,
  but reimplementing partitioning, encryption and boot loader installation is an entire
  project, systematically underestimated, whose failures show up at the user's end on
  unknown hardware. To be reconsidered once the distribution is stable, never before.
- `archinstall` with a Colony profile is the quickest to ship, but it is a TUI
  experience for a distribution that defines itself partly by its visual care.
