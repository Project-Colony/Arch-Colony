# Signing

What Arch Colony signs, with which key, and how to check it. The short version
is the [code signing policy](../README.md#code-signing-policy) in the README.

## What is signed

Arch Colony signs what `pacman` and a bootloader consume, with the OpenPGP key
that the `colony-keyring` package installs:

| Signed | Signature |
|---|---|
| The installation image `archcolony-YYYY.MM.DD-x86_64.iso` | `<image>.sig` |
| Its checksum file `<image>.sha256` | `<image>.sha256.sig` |
| Every package in `[colony]` | `<package>.pkg.tar.zst.sig` |
| The repository databases `colony.db` and `colony.files` | `colony.db.sig`, `colony.files.sig` |
| The `colony-offline` database the image carries, from which the installer puts the firewall on every disk | `colony-offline.db.sig`, inside the image |

| Key | Fingerprint |
|---|---|
| Primary, certification only (RSA 4096) | `5CD2 FCA1 3E69 1C65 A354  780D 80C1 18F7 74E6 C43F` |
| Signing subkey (RSA 4096, expires 2029-08-18) | `088E 5521 9623 2B44 36B4  213C E32A 4FF5 7FFB 0D19` |

## Who signs, and where

Releases are signed in CI only, by
[`.github/workflows/release.yml`](../.github/workflows/release.yml), when a
release pull request opened by release-please is merged into `main`. The jobs
that build packages and images never see a key. Two separate jobs sign: they
check out nothing and build nothing, and they run in the repository's `release`
environment, whose secret holds the signing subkey alone. The primary key never
enters CI or this repository: it stays with the maintainer, and is only needed
to certify a new subkey or revoke one. A last job checks every signature against
`colony.gpg` before anything is published.

The images published as `iso-YYYY.MM.DD` releases, up to 2026.10.24, were signed
by hand with the same subkey. The reasoning is in
[ADR-0010](decisions/0010-signing-in-ci.md).

## Checking an image

Every release made by the workflow carries `colony.gpg`, which is also in this
repository at
[`packages/colony-keyring/colony.gpg`](../packages/colony-keyring/colony.gpg).
The key is on no keyserver. Compare its fingerprint with the table above before
you import it:

```sh
gpg --show-keys --with-fingerprint colony.gpg
gpg --import colony.gpg
gpg --verify archcolony-YYYY.MM.DD-x86_64.iso.sig archcolony-YYYY.MM.DD-x86_64.iso
gpg --verify archcolony-YYYY.MM.DD-x86_64.iso.sha256.sig archcolony-YYYY.MM.DD-x86_64.iso.sha256
sha256sum -c archcolony-YYYY.MM.DD-x86_64.iso.sha256
```

The checksum finds a corrupted download. The signature is what shows that the
image comes from this project.

## Packages

An installed Arch Colony verifies every package and database itself:
`colony-keyring` puts the key in `pacman`'s keyring, and the `[colony]` stanza
says `SigLevel = Required DatabaseRequired`.

To add `[colony]` to an existing Arch Linux by hand, check the fingerprint of
`colony.gpg` as above, then trust the key:

```sh
sudo pacman-key --add colony.gpg
sudo pacman-key --lsign-key 5CD2FCA13E691C65A354780D80C118F774E6C43F
```

Append this to `/etc/pacman.conf`:

```ini
[colony]
SigLevel = Required DatabaseRequired
Server = https://github.com/Project-Colony/Arch-Colony/releases/download/repo
```

Then install the key and mirror list packages, so that `pacman` keeps both up to
date:

```sh
sudo pacman -Syu colony-keyring colony-mirrorlist
```

Once `colony-mirrorlist` is installed, the `Server` line can become
`Include = /etc/pacman.d/colony-mirrorlist`, as on an installed Arch Colony. The
machine then follows the repository if it moves.

## Revocation

What happens if a key is compromised, and how to report a vulnerability, is in
[SECURITY.md](../SECURITY.md).

## Source code

Every release made by the workflow carries `arch-colony-<version>-source.tar`,
with this repository at that version, the source of every `[colony]` package and
the pinned installer inputs, and `<image>.pkglist.txt`, which names every
package in the image with its exact version.
