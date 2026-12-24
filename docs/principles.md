# Principles

What Arch Colony refuses to touch, and why. How it is assembled is in
[model.md](model.md).

Maintenance debt kills a distribution, more than any single bad technical choice, and it
starts the day someone finds an exception reasonable. The six principles below are there to
make those exceptions expensive to argue for.

## 1. We build on Arch, we do not fork it

Arch Colony is Arch Linux plus one layer. `[core]`, `[extra]` and `[multilib]` still point
at Arch's mirrors, with nothing of ours in between. Running `pacman -Syu` on Arch Colony
brings Arch's packages, signed by Arch's keys, as soon as Arch publishes them.

SphereCord has the same relationship with Equibop: it follows upstream and adds on top,
without rewriting what is underneath.

Any proposal that starts with "we only need to rebuild `systemd` with..." is therefore
rejected by default. It may well be technically right, but it hands us the maintenance of
`systemd` for good.

## 2. The overlay never shadows an Arch package

This is the no-shadowing rule, the only one with no exception in the main repository.
`[colony]` contains only packages that do not exist upstream, and none of them has the name
of a package in `[core]`, `[extra]` or `[multilib]`.

The day the overlay shadows a base package, we have to rebuild at every Arch update, we
introduce the failures that come with partial upgrades, and we become responsible for that
package's security holes between Arch's fix and our rebuild. Those costs are permanent, and
it takes several months to notice them.

The rule is also what makes SELinux expensive, because SELinux requires shadowing the base.
Going there in stages, as [ADR-0003](decisions/0003-lsm-in-stages.md) decides, follows from
this rule.

## 3. All configuration is a package

There is no `install.sh`, and no script drops files into `/etc` without `pacman` knowing
about them. Configuration shipped by Arch Colony is a package with a `backup=` array, a
clean uninstall and an upgrade path.

An install script leaves orphan files: the package manager does not know they exist, so it
never updates or removes them, and the next run of the script overwrites them silently. On
a personal machine that is an annoyance. In a distribution it is a design flaw that can no
longer be corrected once people have installed it.

`hyprland-colony` ships an `install.sh` today. It will become a package,
`colony-desktop-hyprland`. The original repository stays usable as it is outside Arch
Colony: only our packaging changes, not its code.

## 4. A colour is written only once

[Project-Colony-Resources](https://github.com/Project-Colony/Project-Colony-Resources) set
the rule for applications: colours live in `tokens/`, and every program reads a generated
artefact. Arch Colony extends it to the system. Plymouth, the greeter, GTK, Qt, the console
palette and the Hyprland configuration are to be targets of the generator, never files
written by hand.

Hard-coding a hex value in a Plymouth theme would recreate the problem
Project-Colony-Resources was created to solve, when SphereCord was downloading Colony's
`theme.rs` and parsing it with a regular expression.

Adding a target to the `colony-tokens` generator is work to do upstream, in
Project-Colony-Resources. That is intended.

The installer follows the rule by another route, without a generator target. Its Calamares
branding and its syslinux boot menu are templates (`branding.desc.in`, `stylesheet.qss.in`,
`show.qml.in`, `archiso_head.cfg.in`) in which every colour is the name of a field of
`generated/themes.json`, written `@bg_primary@` or `@accent_blue@`. `iso/build.sh` resolves
them with `tools/resolve-theme.py` when it builds the image. A name that is not in the
palette fails the build, where Qt would have ignored the rule without a word. Setting
`COLONY_THEME=family/variant` changes the palette without editing a file, and the default
is `stellar_blade/lily`. Nobody sees the syslinux menu today, because the image boots on
UEFI only, with `systemd-boot`.

## 5. Hardening nobody can see gets switched off

Every protection enabled by default has to be observable and reversible. The user must be
able to find out that it is active, see what it blocked, and lift it without reinstalling.
A protection that breaks something silently only teaches people to switch security off
wholesale, which is worse than having shipped nothing.

The hardening guide of Colony Firewall Control (CFC) works the same way. When something
stops working, it says to pause the firewall for 15 minutes with
`sudo cfc pause --for 15m`, then to reproduce the failure with `cfc live` open, which shows
what is denied, instead of guessing.

So no policy is on by default without a command to diagnose it, and nothing fails closed
without a guard against lockout.

## 6. Every milestone boots

A milestone of Arch Colony is something that boots or runs. A document, a diagram or a
policy that was written but never loaded does not count. The [roadmap](roadmap.md) contains
only artefacts that can be checked on a machine or in a VM.

Milestone J1, for example, was the smallest ISO that boots and identifies itself as Arch
Colony. "The architecture of the repository" would not have been a milestone.

## What Arch Colony is not

It is not a "secure" distribution in the marketing sense. It ships specific, documented
mechanisms, and says what they do not cover.

It is not a preconfigured Arch with a wallpaper either. The work is in the system layer:
the application firewall and the boot chain today, then inbound filtering and an LSM policy
at [J4](roadmap.md#j4-hardening).

And it does not try to cover every desktop. There are to be two editions, Hyprland and
Plasma, properly maintained. The other desktops the installer offers are Arch's packages,
unchanged.
