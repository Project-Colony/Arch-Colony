# packages/

One directory per package of the `[colony]` repository, with its `PKGBUILD` and the files
it installs.

## Admission rule

A package gets in only if it does not exist in `[core]`, `[extra]` or `[multilib]`: that is
the no-shadowing rule, [ADR-0002](../docs/decisions/0002-no-shadowing.md).
`tools/check-shadowing.sh` checks it on every pull request. Packages that do shadow the
base, such as the SELinux stack when its day comes, go into a separate repository.

## Families

| Family | What it is | In `[colony]` | Planned |
|---|---|---|---|
| Programs | our software | `colony-firewall-control`, `colony-firewall-control-ebpf`, `colonyctl` | `colony`, `spherecord` |
| Other programs | missing from Arch's repositories, packaged from the AUR | `calamares`, `paru` | |
| Configuration | files, no code | | `colony-desktop-hyprland`, `colony-plymouth-theme` |
| Meta-packages | nothing but `depends=` | | `colony-base`, `colony-hardened` |
| Bootstrap | the root of trust | `colony-keyring`, `colony-mirrorlist` | |
| System | system identity and policy | `colony-release`, `colony-mkinitcpio`, `colony-firewall-defaults` | `colony-hardening-sysctl`, `colony-nftables` |

## Conventions

- The name starts with `colony-`, except for programs that already have a name of their own.
- Every file in `/etc` that the user may edit is declared in `backup=`.
- `.install` scriptlets are for what cannot be a file: a `daemon-reload`, a cache update,
  `vconsole`, enabling a unit through its preset. They never copy files.
- Session configuration goes into `/etc/skel` for new accounts, and into
  `/usr/share/colony/` as a reference. A package does not write to `/home`.
