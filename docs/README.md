# Arch Colony documentation

Sorted by who is reading, not by subject.

## Installing and using Arch Colony

| | |
|---|---|
| [../README.md](../README.md#install) | downloading the image, checking it and installing from it |
| [signing.md](signing.md) | what is signed and with which key, how to check an image, how to add `[colony]` to an existing Arch Linux |
| [privacy.md](privacy.md) | every host the live image, the installer and an installed system contact, and why |
| [../SECURITY.md](../SECURITY.md) | which versions get fixes, how to report a vulnerability, what happens if a key leaks |

## Why it is built this way

| | |
|---|---|
| [principles.md](principles.md) | what Arch Colony refuses to touch, and why |
| [model.md](model.md) | the four layers from Arch's mirrors to the image, how Arch's changes are followed, where SELinux would go |
| [roadmap.md](roadmap.md) | the milestones J0 to J6, what proves each one, what is done and what is not planned |

Each structural choice has a [decision record](decisions/README.md), which is
never rewritten: a new record replaces it.

| | |
|---|---|
| [0001](decisions/0001-derived-not-forked.md) | why Arch Colony is a derivative and not a fork |
| [0002](decisions/0002-no-shadowing.md) | the no-shadowing rule, which constrains all the others |
| [0003](decisions/0003-lsm-in-stages.md) | why AppArmor comes first and SELinux later, in its own repository |
| [0004](decisions/0004-linux-hardened-kernel.md) | why the kernel is Arch's `linux-hardened`, and what the firewall needs from it |
| [0005](decisions/0005-two-editions.md) | why two editions, Hyprland and KDE Plasma |
| [0006](decisions/0006-calamares-installer.md) | why the installer is Calamares, and what packaging it costs |
| [0007](decisions/0007-configuration-in-packages.md) | why all configuration ships as packages |
| [0008](decisions/0008-chain-of-trust.md) | how the signing key was chosen, and why GitHub releases host the repository |
| [0009](decisions/0009-desktop-stack.md) | which parts of the desktop are reused and which are written here |
| [0010](decisions/0010-signing-in-ci.md) | why CI signs and publishes, with the signing subkey alone |

## Building and changing it

| | |
|---|---|
| [../packages/README.md](../packages/README.md) | what may enter `[colony]`, and the packaging conventions |
| [../iso/README.md](../iso/README.md) | the image profiles, their pinned inputs, and how the firewall reaches an installed system |
| [../repo/README.md](../repo/README.md) | building and signing packages locally, and the offline key generator |
| [../tools/README.md](../tools/README.md) | the checks CI runs, and driving an image in a virtual machine |

## Where a fix goes

Arch Colony packages the Colony programs and does not modify them, so a fix to a
program goes to its own repository.

| Repository | Role here |
|---|---|
| [Project-Colony-Resources](https://github.com/Project-Colony/Project-Colony-Resources) | the colours of the installer, and the conventions |
| [Colony-Firewall-Control](https://github.com/Project-Colony/Colony-Firewall-Control) | the firewall, the network layer of the hardening |
| [Colony](https://github.com/Project-Colony/Colony) | the launcher, planned for both editions, not packaged yet |
| [SphereCord](https://github.com/Project-Colony/SphereCord) | the Discord client, planned for `[colony]`, not packaged yet |
| [hyprland-colony](https://github.com/MotherSphere/hyprland-colony) | the Hyprland configuration that becomes `colony-desktop-hyprland` at J3 |
