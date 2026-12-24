# Architecture decisions

One file per structural choice. An ADR is never rewritten: when a decision changes, a new
one is written to replace it, and the old one is marked *superseded* with a link. The
history of the choices is worth as much as the choices themselves.

| No. | Decision | Status |
|---|---|---|
| [0001](0001-derived-not-forked.md) | Arch Colony is a derivative, not a fork | accepted |
| [0002](0002-no-shadowing.md) | The no-shadowing rule: the overlay never shadows an Arch package | accepted |
| [0003](0003-lsm-in-stages.md) | LSM hardening in stages, with SELinux as the target | accepted |
| [0004](0004-linux-hardened-kernel.md) | Arch's `linux-hardened` kernel, no package of our own | accepted and validated |
| [0005](0005-two-editions.md) | Two editions: Hyprland and KDE Plasma | accepted |
| [0006](0006-calamares-installer.md) | Calamares installer with Colony branding | accepted |
| [0007](0007-configuration-in-packages.md) | All configuration ships as packages | accepted |
| [0008](0008-chain-of-trust.md) | Chain of trust and repository hosting | accepted; publication superseded by 0010 |
| [0009](0009-desktop-stack.md) | Desktop stack: what we reuse, what we write | accepted |
| [0010](0010-signing-in-ci.md) | Signing and publishing in CI (supersedes the publication part of 0008) | accepted |

**0002 constrains everything else.** A proposal that violates it is not discussed case by
case: either it is reworded, or it goes into a separate opt-in repository.

0004 was validated on 2026-08-21. It was held back by one hypothesis, the presence of BTF
in `linux-hardened`, without which CFC's eBPF loader cannot work. That is now proven: the
package's modules carry a `.BTF` section, which cannot exist without the kernel's own.

## Statuses

- *proposed*: written, not settled yet
- *accepted*: in force
- *accepted, not validated*: settled, but resting on an unverified hypothesis
- *superseded by XXXX*: no longer in force, kept for the history
