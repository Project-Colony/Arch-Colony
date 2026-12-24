# ADR-0005 - Two editions: Hyprland and KDE Plasma

**Status**: accepted - 2026-08-19

## Context

The Colony ecosystem already has `hyprland-colony`, a complete Hyprland configuration
with its installation script. It is the project's natural visual identity. But
Hyprland assumes a user who is comfortable with a tiling window manager configured
through files, which narrows the audience a lot.

## Decision

Two editions, producing two ISOs from `archiso` profiles that share everything they
can:

- Hyprland, the identity edition, derived from `hyprland-colony`.
- KDE Plasma, the full edition, which can be themed cleanly through Qt.

Both install the same `colony-base` and differ only in their desktop meta-package.

## Consequences

The theme pipeline has to aim at two targets instead of one: Hyprland and waybar
configuration fragments on one side, Qt and Plasma themes on the other. In line with
[principle 4](../principles.md#4-a-colour-is-written-only-once), both are outputs of
the `Project-Colony-Resources` generator, not files written by hand.

The real cost is testing both ISOs, not building them. Every system feature that
touches the session has to be validated twice.

`hyprland-colony` becomes `colony-desktop-hyprland`, a package, in line with
[ADR-0007](0007-configuration-in-packages.md). The original repository stays usable
outside Arch Colony; only the packaging changes.

## Open point: Colony Shell

The Project-Colony organisation keeps `noctalia-shell-archive` ("base of the future
Colony Shell") and `noctalia-qs-archive`, its fork of Quickshell. If a Colony Shell is
ever built on that base, the Hyprland edition should target it instead of a
waybar/rofi assembly that would be replaced later.

Deferred on 2026-08-19: it is too early, Colony Shell has no shape yet. For J3, this
means giving the edition a structure without locking it in. The session configuration
stays a package that can be separated from `colony-desktop-hyprland`, so that
replacing the bar and the launcher does not require taking the rest of the edition
apart.

## Rejected alternatives

- Hyprland alone is the cheapest option. Rejected because it reduces the distribution
  to people who could already build it themselves.
- Plasma alone does not use the existing work and erases the visual identity.
- GNOME is the hardest to theme cleanly and the furthest from the ecosystem's
  conventions.
