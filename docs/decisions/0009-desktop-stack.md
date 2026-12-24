# ADR-0009 - Desktop stack: what we reuse, what we write

**Status**: accepted - 2026-08-20

## Context

The question "should we make a Colony desktop environment?" hides costs that vary by a
factor of a hundred depending on where the boundary is drawn. A Wayland compositor
written from scratch (input, multiple monitors, HiDPI, fractional scaling, VRR, screen
capture, XWayland, session locking, then the long tail of hardware bugs) is years of
work, and that is where desktop projects die.

The rest can be reused, and two of the components that would be worth writing are
exactly what the Colony ecosystem already knows how to do: an `iced` application, and a
visual identity system already generated from tokens.

## Decision

We write **nothing** that already exists and works. The stack of the Hyprland edition:

| Layer | Choice | Origin |
|---|---|---|
| Protocol | Wayland | upstream |
| Compositor | `hyprland` | upstream, never forked |
| Shell | `noctalia` (transitional) | upstream, archived in the organisation |
| Portals | `xdg-desktop-portal` + `-hyprland` + `-gtk` | upstream, **both backends required** |
| Polkit agent | `hyprpolkitagent` (Hyprland edition), `polkit-kde-agent` (Plasma edition) | upstream |
| Session | `systemd-logind` | upstream |
| Greeter | `sddm` | upstream |
| Theme | `stellar_blade` / `lily` | Project-Colony-Resources |
| Settings | deferred | to be written later |

## Portals, because they are counter-intuitive

`xdg-desktop-portal` **is not a Wayland component**. It is a D-Bus interface through
which a confined application asks the desktop for what it cannot take itself: a file
chooser, a screenshot, screen sharing, opening a URL. It works under X11 too.

It matters more under Wayland because screen capture **has to** go through it. There is
no equivalent of X11's "just read the framebuffer".

For packaging, the trap is that the generic portal does nothing alone: it delegates to a
**backend**. Two are needed, for different reasons:

- `xdg-desktop-portal-hyprland`, for screen capture and screen sharing
- `xdg-desktop-portal-gtk`, for the file chooser, which the Hyprland backend does not
  implement

Without the second, saving a file from a confined application fails with no clear
message. Without the first, screen sharing breaks in SphereCord. Both failures are
silent, so both backends are explicit dependencies of the edition's meta-package, never
optional ones.

## Consequences

The desktop of the Hyprland edition is almost entirely made of Arch packages, assembled
by a meta-package. What is left to us is the configuration, the theme and later Colony
Shell, then the settings application.

**Noctalia is explicitly transitional.** It is adopted because it works, not because it
is final; see the open point of [ADR-0005](0005-two-editions.md#open-point-colony-shell).
The practical consequence stays the same: the session configuration has to be a separable
package, so that replacing it is a change of dependency and not a redesign.

**Arch Colony must never depend on Colony Shell to exist.** Tying the two together gives
a distribution that waits for a shell, and a shell rushed to meet an ISO date. Separate
repository, separate schedule.

## Rejected alternatives

- Writing a compositor would take years, to reproduce what Hyprland already does.
- A complete desktop environment (file manager, control centre, application suite) is a
  multi-year maintenance commitment against a moving Wayland ecosystem. The name matters:
  "Colony Shell" promises a bar and an identity, "Colony Desktop Environment" promises
  ten years of upkeep.
