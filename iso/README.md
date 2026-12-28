# iso/

The `archiso` profiles, and the scripts that build an image from one of them.

```
base/        the smallest image that boots, to a root shell (milestone J1)
install/     the installer, the image that releases publish
```

`./iso/build.sh install` builds the installer, and `./iso/build.sh` alone builds `base`. The
two editions of [ADR-0005](../docs/decisions/0005-two-editions.md), Hyprland and Plasma, have
no profile yet.

## What a profile may contain

A profile chooses packages and makes none. Every file an ISO ships comes from a package, in
`[colony]` or in the base: see
[ADR-0007](../docs/decisions/0007-configuration-in-packages.md). A profile's `airootfs`
holds only what belongs to the live session and has no meaning on an installed system. What
works on the ISO then works after installation, because it is the same package.

The installer does not fully meet that rule yet. The installed system is a copy of the live
filesystem, cleaned by
[`shellprocess_cleanup.conf`](install/airootfs/etc/calamares/modules/shellprocess_cleanup.conf),
and a few `airootfs` files that no package owns stay on it. The `.network` files that
`systemd-networkd` reads are among them.

## The live session

The network stays down until you answer yes to the question at boot. Only the optional
software page needs it, and the rest of the installation works offline.

The firewall is not installed on the live session, on purpose. It would hand the installer a
fail-closed table and no network to finish with.

## Sharing between profiles

The two editions should share as much as possible, and how well that is done decides what
[J5](../docs/roadmap.md#j5-the-plasma-edition) costs. Nothing is shared today: `build.sh`
builds from one profile directory, and `install/` is a complete profile of its own, not a
layer on top of `base/`.

## Pinned inputs

`build.sh` downloads two inputs that do not live in this repository: archinstall, for
the installer's desktop and driver lists, and `generated/themes.json` from
Project-Colony-Resources, for the installer's palette. [`pins.env`](pins.env) pins both
to a commit, and `themes.json` to a sha256 as well. [`fetch-inputs.sh`](fetch-inputs.sh)
fetches them, for the build and for CI alike, so CI checks exactly the inputs the next
image is built from.

To move a pin, edit `pins.env` in a pull request. CI resolves the templates and
generates the package tree from the new inputs before it merges.

## The firewall on installed systems

At boot, systemd loads the filtering table first, then the daemon, then the system rules,
then the network. Without those rules the fail-closed table refuses DNS, DHCP, NTP and
`pacman`, and the machine looks as if its network were broken. The bundle has twelve rules,
and only those whose program is installed are added: nine on a console install of 0.1.8.
Two more let root's `dirmngr` refresh pacman's keys every week, an Arch default.

Incoming connections are filtered from the first boot on. The scriptlet of
`colony-firewall-control` leaves the empty file `/var/lib/colony-firewall/new-install` on a
system that never had the firewall. A minute after the first boot has finished, the daemon
finds it, stores a rule for `.local` names, and one for SSH if it is in use, enables
`colony-firewall-nft-inbound` and deletes the file. The installer leaves `sshd` disabled, so
no port is open for it. An SSH server that is enabled later needs a rule, and `cfc status`
says so. An upgrade never leaves that file, and switches nothing on or off. Removing
`colony-firewall-defaults` lifts the filtering of both directions.

Every installed system gets Colony Firewall Control, online or offline. The installer's
cleanup step installs `colony-firewall-defaults`, `colony-firewall-control` and
`colony-firewall-control-ebpf` into the target from a small signed repository the
medium carries at `/usr/share/colony/offline-repo`, before it enables networking, and
stops the install if they do not install or their units are not enabled.

`build.sh` assembles that repository with [`offline-repo.sh`](offline-repo.sh): it
copies the three packages and the signatures `repo/build.sh` made from `repo/out`, then
signs a `colony-offline` database over them with `COLONY_SIGNING_KEY`. Without that
key, as in the release workflow, whose image build holds none, `build.sh` takes the
repository its signing job made, from `repo/out/offline`, and checks its signature first. The
[`pacman.conf`](install/airootfs/usr/share/colony/offline-repo/pacman.conf) next to it
requires a Colony signature on the database and on every package.

The live session never installs from it.
