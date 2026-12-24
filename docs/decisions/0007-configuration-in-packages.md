# ADR-0007 - All configuration ships as packages

**Status**: accepted - 2026-08-19

## Context

The Colony ecosystem currently distributes configuration by script: `hyprland-colony`
ships an `install.sh` that copies files into the user's home directory. That model
suits a repository people clone themselves. It does not suit a distribution.

A file dropped by a script is invisible to `pacman`: never updated, never removed on
uninstall, and overwritten without warning the next time the script runs. Multiplied by
the number of users and updates, it is a debt that cannot be repaid once the machines
are deployed.

## Decision

Every file Arch Colony ships belongs to a package. There is no installation script in
the ISO or in the packages, apart from `pacman`'s `.install` files for actions that
cannot be files (`systemctl daemon-reload`, `vconsole`, cache updates).

Files in `/etc` that the user is meant to modify are declared in `backup=`, so that
`pacman` produces `.pacnew` files instead of overwriting them.

## Consequences

Each configuration becomes a package with a life cycle: a version, dependencies, a
clean uninstall and an upgrade path that respects local changes.

The cost is writing `PKGBUILD`s before everything else, including for packages that
only contain text files. That is the price of a system that can be uninstalled.

User files are a special case: a package cannot write to `/home`. Session configuration
is shipped in `/etc/skel` for new accounts, and in `/usr/share/colony/` as a reference
for existing ones. The mechanism that offers an existing user a new version of the
configuration remains to be designed. It must never overwrite silently.
