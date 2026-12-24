# ADR-0003 - LSM hardening in stages, with SELinux as the target

**Status**: accepted - 2026-08-19

## Context

The original request was for "all the protections of SELinux, Rocky, etc." The
intent is clear: a level of hardening in the RHEL family, not an Arch with three
`sysctl` settings.

The problem is that Arch does not officially support SELinux. Enabling it means
rebuilding and continuously maintaining some fifteen base packages (`systemd`,
`coreutils`, `pam`, `shadow`, `util-linux`, `sudo`, `cronie`, `openssh`, `dbus`,
plus the `libselinux`/`libsemanage`/`libsepol`/`policycoreutils` stack) and carrying
a reference policy. That is directly contrary to [ADR-0002](0002-no-shadowing.md).

Besides, "the protections of Rocky" are more than SELinux. Most of what makes a RHEL
machine defensible (`auditd`, `fapolicyd`, USBGuard, AIDE, PAM hardening, the
confinement of systemd units) does not depend on the major LSM and works on Arch
without recompiling anything.

## Decision

Hardening happens in two stages.

Stage 1 is everything that requires no shadowing. AppArmor is the major LSM (Arch
supports it natively and it is in the kernel), with Landlock and lockdown alongside
it, plus the controls from the RHEL family that work as they are: `auditd`,
USBGuard, AIDE, `fapolicyd`, PAM hardening, systemd confinement of services, and CFC
for the network layer.

Stage 2 is SELinux as a dedicated profile, in a separate `[colony-selinux]`
repository that is disabled by default, once the `[colony]` repository and its
rebuild CI work. A user who enables it explicitly agrees to leave the guarantee of
the no-shadowing rule.

## One major LSM at a time

This point was verified on 2026-08-19, and it makes the switch between the two
stages much cheaper than it looks.

The kernel allows only **one "major" LSM** to be active: SELinux *or* AppArmor,
never both. The kernel documentation is explicit: on top of capabilities, which are
always present, come any number of minor modules and *at most one* major module. The
minor modules (Landlock, lockdown, Yama, bpf) stack freely with whichever one is
chosen.

Both are **already compiled** into Arch's kernels, `linux` and `linux-hardened`
alike. There is nothing to enable on the kernel side, only a choice to make at boot.
Measured on `linux` 7.1.8-arch1-3:

```
CONFIG_SECURITY_SELINUX=y   CONFIG_SECURITY_APPARMOR=y
CONFIG_LSM="landlock,lockdown,yama,integrity,bpf"
```

The last line shows that Arch enables **neither** of them by default. An Arch
machine today has no mandatory access control at all. Stage 1 therefore does not
replace SELinux with something lesser: it brings confinement where there is none.

For the plan, this means that going from stage 1 to stage 2 is a change of boot
parameter plus a change of repository, not a rewrite. The real work of stage 2 stays
entirely in user space.

## Consequences

The first bootable ISO arrives without waiting for the base to be rebuilt. The
hardening shipped in stage 1 is real: it covers most of what a plain Arch is
criticised for.

In return, stage 1 does not reach the granularity of a targeted SELinux policy, and
AppArmor confines by path instead of by label, which makes it more fragile against
symbolic links and mounts.

To verify before stage 2: the actual state, in 2026, of the AUR `selinux` group and
of the reference policy for Arch. If they are abandoned, stage 2 changes in nature.
A policy would have to be ported from Fedora, which is a project in its own right and
would justify reopening this ADR.

## Rejected alternatives

- SELinux from the start is faithful to the original request, but it postpones the
  first ISO indefinitely and imposes a rebuild at every Arch update that touches the
  base.
- AppArmor as the permanent foundation removes the debt but gives up the requested
  target. Rejected because stage 2 is still the goal, not an abandoned option.
