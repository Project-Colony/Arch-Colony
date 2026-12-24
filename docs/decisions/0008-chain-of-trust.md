# ADR-0008 - Chain of trust and repository hosting

**Status**: accepted - 2026-08-19. Publication part superseded by
[ADR-0010](0010-signing-in-ci.md) on 2026-10-12: CI signs and publishes, with the
signing subkey alone.

## Context

The `[colony]` repository has to be signed. Every machine that will install Arch Colony
depends on the key that signs it: whoever holds that key can have any package installed
on those machines without a single warning appearing. And changing the key afterwards
requires a manual step from every person who has already installed.

No key existed at the time of this decision (`gpg --list-secret-keys`: 0).

These choices are therefore made **before** the first package is published, not after.

## Decision

The key is an RSA 4096 key dedicated to the project, generated on the development
machine and protected by a passphrase, with an encrypted backup on an unplugged medium.
RSA was preferred to an elliptic curve for the widest compatibility with the versions of
`pacman` and GnuPG in circulation.

The repository is published as assets of a GitHub release on
`Project-Colony/Arch-Colony`, under a dedicated `repo` tag. There is no server to
administer, the bandwidth is covered, and CI publishes directly.

## Consequences

There is no infrastructure to maintain for J0. Publishing is one `gh release upload`
command, and the whole chain (build, sign, publish) fits in two scripts.

The assets of a GitHub release are a flat space, with no hierarchy by architecture. That
has no consequence as long as we only target `x86_64`, and is to be revisited otherwise.
GitHub also imposes a maximum size per asset, which will become an issue for the ISOs
from J1 on. Where images are hosted is a separate question from where the package
repository is hosted, and will be settled separately.

Recovery after a compromise remains to be designed. Today, if the key leaks, we have to
publish a new key and ask every user to import it by hand. That is acceptable while the
user base is close to zero; after that it no longer is.

The planned way out is to migrate to Arch's model: an offline master key used only to
certify, and a signing subkey for daily use. The subkey can then be revoked without
anyone having to change the key they trust. The migration is painless *if* the key
created today already has a signing subkey separate from the master key. That is why the
generation creates one, not because of an immediate need.

## Rejected alternatives

- With a hardware key (YubiKey), the private part never leaves the token, so a
  compromised machine does not give it away. It is stronger, and was set aside for now
  for lack of hardware. It remains the best choice once the project has users.
- Object storage with a CDN is necessary the day ISOs are added, and useless for J0.
- A VPS gives total control in exchange for a machine to keep up to date and secure
  permanently, that is, recurring system administration unrelated to the project.
