# Roadmap

Every milestone is something that boots or runs, as
[principle 6](principles.md#6-every-milestone-boots) requires. No milestone is a document.

J0, J1 and J2 are done. J3 is next, and parts of J3 and J4 are already in the image.

The effort ranges assume one person working on and off, and are only indicative. They date
from 2026-08-19 and have not been revised since. The plan was to revise them after J1, the
only milestone whose real cost would be known once it was done.

## J0: the repository exists

Done on 2026-08-19 in an isolated pacman root. The public repository has served packages
since 2026-08-21.

What proves it: from a fresh Arch VM, add `[colony]` to `pacman.conf`, import the key,
and install `colony-mirrorlist` with `pacman -S`.

- `colony-keyring`: the project's signing key and its chain of trust
- `colony-mirrorlist`: the list of mirrors, a minimal package used as the end-to-end test
- `repo/`: building in a clean chroot, signing, publishing
- hosting that serves the repository

It came first because everything else depends on it, and because it is the only milestone
that validates the chain of trust, where a mistake costs every user a reinstall.

Estimated at a few days, with low risk: the mechanism is well documented. Signing and
publishing have since moved to CI ([ADR-0010](decisions/0010-signing-in-ci.md)).

## J1: the smallest ISO that boots

Done on 2026-08-20.

What proves it: an ISO that boots in a VM to a root shell, where `cat /etc/os-release`
says Arch Colony.

- a minimal `archiso` profile in `iso/base/`
- `colony-release`: `/etc/os-release`, the name of the system
- no desktop, no installer, no hardening

This is the milestone that turned the project from an idea into a system. It also showed the
real cost of building an image, which every later estimate depends on. It was estimated at a
few days to a week, with low risk.

Two things planned here were not made. There is no `colony-base` meta-package yet, so the
profile lists its packages itself, and `colony-release` does not ship `/etc/issue`.

## J2: installable to a disk

Done on 2026-08-21.

What proves it: from the ISO, install to a virtual disk, reboot, and log in to the
installed system.

- Calamares with Colony configuration and branding
- the boot chain: `systemd-boot`, with optional LUKS2
- `linux-hardened` installed and booted ([ADR-0004](decisions/0004-linux-hardened-kernel.md))
- an automated test in QEMU: install without interaction, reboot, check the result

Estimated at two to four weeks, with medium risk: Calamares is proven, its configuration is
less so.

### What J2 really cost

Much more than "configure Calamares". Two adversarial reviews found 54 confirmed defects,
and none of them showed at build time: the ISO built green while producing an installation
that could not finish. The most expensive ones, worst first:

- Nothing that was ticked got installed. `mkarchiso` deletes pacman's sync database, and the
  obvious fix depended on a network check that had been removed two commits earlier.
- No desktop reached a graphical session. `archinstall` does not list the greeter in
  `packages`, and Calamares' `displaymanager` module does not enable anything.
- A BIOS installation erased the disk, then died on a `KeyError`. The image now boots on
  UEFI only.
- The installed system had no mirrors at all. The `mirrorlist` it gets has every server
  commented out, and a `reflector` timer is no help for the first synchronisation.
- Calamares substitutes its own variables before the shell sees them, so a `$n` in a log
  message brought the whole installation down.

An ISO that builds proves nothing, and a code review finds what rereading does not. Both
reviews paid for themselves.

### Installing before publishing

`iso-2026.09.05` was the first image installed end to end before it was published, in a VM
with no screen, driven through its keyboard: a Hyprland and SDDM installation up to the
"Finished" page, a boot to SDDM, a Hyprland session, and the firewall active with its rules
seeded. Two defects were found only by that run. The session check was delivered without its
execute bit (`profiledef.sh`), which would have failed the next real installation after the
disk had been formatted. The other was a white frame around the slideshow.

Since 0.1.3, on 2026-10-28, the release workflow does this for every image. It boots the
image, installs it with no network through the installer's own pages, and publishes only if
the firewall runs at the first boot of the installed system. That test stopped 0.1.7: Arch
had replaced the `kpmcore` library Calamares was built with, and the installer no longer
started. The test installs no desktop, so it does not cover graphical sessions.

### Left open by J2

The question of BTF in `linux-hardened`, which the kernel layer of Colony Firewall Control
(CFC) needs, is [settled](decisions/0004-linux-hardened-kernel.md). On the system installed
by the 0.1.8 release test, with kernel 7.3.9, `cfc status` reports the kernel layer as
`pinned - survives this daemon`. Secure Boot has not been tested, and its lockdown mode can
block BPF operations even for root.

LUKS2 is not in place. The installer offers encryption, but its `partition.conf` does not
set `luksGeneration`, and Calamares then creates LUKS1. No test covers an encrypted
installation.

## J3: the desktop and the identity

What proves it: the installed system boots to a Hyprland session with the Colony theme,
and the `colony` launcher running.

The real starting point was measured at J2. The installer already offered 20 desktops (21
today), and Hyprland installed and started, but as upstream ships it, with its autogenerated
configuration. What is missing is the theme and the integration. Two known defects belong
here: the keyboard layout in SDDM, whose Wayland greeter does not read
`/etc/X11/xorg.conf.d/` and needs its own configuration, and the absence of a Colony theme
on both the greeter and the session.

The installer has used the palette since 2026-09-05. Its Calamares stylesheet and slideshow
are resolved from `themes.json` when the ISO is built
([principle 4](principles.md#4-a-colour-is-written-only-once)).

- `colony-desktop-hyprland`, made by packaging `hyprland-colony`
  ([ADR-0007](decisions/0007-configuration-in-packages.md))
- new targets for the `colony-tokens` generator, upstream in Project-Colony-Resources:
  Plymouth, the greeter, the console palette, Hyprland fragments, GTK, Qt
- the Colony programs packaged in `[colony]`. Colony Firewall Control and `colonyctl` are
  there, the launcher and SphereCord are not.

Estimated at three to six weeks, a significant part of it upstream in
Project-Colony-Resources, with medium risk.

## J4: hardening

What proves it: after installation, `aa-status` lists the loaded profiles, CFC runs and
filters in both directions, and the machine still has a network.

- AppArmor as the major LSM, with profiles for the Colony programs
- `colony-hardening-sysctl`: `sysctl` settings and boot parameters
- `colony-hardened`: `auditd`, USBGuard, AIDE, `fapolicyd`, PAM hardening
- CFC integrated into the system: enabled at boot, a first set of rules seeded at
  installation, and a guard against lockout for the inbound policy
- a spare `linux-lts` boot entry, which
  [ADR-0004](decisions/0004-linux-hardened-kernel.md) leaves to this milestone

Of all this, only CFC is done. `colony-firewall-defaults` enables it and seeds its system
rules on every installation, online or offline. Since CFC 0.12.0 a new installation filters
incoming connections too, from the first boot. AppArmor is not active.

### What can silently cost CFC its kernel layer

The CFC project reported this on 2026-08-21. `ProtectKernelTunables` in systemd 261 remounts
`/sys` read-only recursively, which breaks BPF pinning. CFC's most important property rests
on those pins: what it denies in the kernel stays denied when the daemon stops. A process
started after the daemon died gets `EPERM` in 0 ms, measured. The hardening of systemd units
that this milestone wants to generalise is exactly what can take that away.

The loss would be silent: CFC would keep running and filtering, minus the layer that
survives its own death. CFC's unit now leaves `ProtectKernelTunables` off and lists the
read-only paths by hand, and `cfc status` shows the enforcement level. Something
has to check that level before anything that could lower it is introduced, not after.

The same property means that stopping the service no longer turns CFC off. The kernel
denials stay until `rm -rf /sys/fs/bpf/colony-firewall`.

### The delicate part

A fail-closed inbound policy enabled at boot is the surest way to ship an ISO that looks
like a network failure and, on a remote machine, to lock the user out. J4 does not ship
without the guard
([principle 5](principles.md#5-hardening-nobody-can-see-gets-switched-off)). Until 0.12.0
the one CFC had admitted a live session but did not survive a reboot, and inbound filtering
stayed off here. The daemon now switches it on itself, once, at the first start of a new
installation. It stores the rules for SSH first, and leaves incoming connections open, with
the reason in `cfc status`, when it cannot find the port of SSH or a VPN may be the only way
to it. An upgrade switches nothing on or off.

Estimated at four to eight weeks, with high risk: this is the milestone where things break
silently.

## J5: the Plasma edition

What proves it: a second ISO on the same base, with a Plasma session in the Colony theme.

Estimated at two to three weeks if J3 has properly separated what is generic from what is
specific to Hyprland, and much more if it has not. J5 is the test of how good J3 was.

## J6: SELinux as an opt-in

What proves it: after enabling `[colony-selinux]` and relabelling, `sestatus` reports
*enforcing* mode and the machine still boots.

- a separate repository, disabled by default ([ADR-0003](decisions/0003-lsm-in-stages.md),
  [ADR-0002](decisions/0002-no-shadowing.md))
- the base rebuilt, with a CI that rebuilds it at every upstream version
- a reference policy, to be ported if the existing Arch one is abandoned

The effort is unknown, and should not be estimated before checking the real state of SELinux
support on Arch in 2026. The low end is two months. At the high end, the project becomes a
different one.

## Not planned

A kernel package of our own, an installer in Rust and iced, architectures other than x86_64,
and any further desktop edition. Each of them is an ADR to reopen, not a task to add.
