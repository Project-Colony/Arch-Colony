# repo/

Builds and signs the packages of the `[colony]` repository on a local machine.

```
packages/<name>/PKGBUILD
   built in a clean chroot (devtools)
   signed
   added to the database by repo-add
   the database signed
   published
[colony], as users get it
```

`build.sh` does the first two steps, into `repo/out/`. For a release, the workflow does them
all, and builds in a fresh `archlinux:base-devel` container instead of a devtools chroot.

This was milestone [J0](../docs/roadmap.md#j0-the-repository-exists), the first one, because
a mistake here costs every user a reinstall.

## What is expensive to get wrong

The signing key is the root of trust of every Arch Colony machine. Where the private key
lives, who can use it and how it is revoked had to be settled before the first package was
published, since every installed machine is a migration cost afterwards.
[ADR-0008](../docs/decisions/0008-chain-of-trust.md) and
[ADR-0010](../docs/decisions/0010-signing-in-ci.md) settle the first two, and
[SECURITY.md](../SECURITY.md#the-signing-key) the third.

Packages are built in a clean chroot because building on the development machine produces
packages that depend on whatever happened to be installed there. `devtools` exists for that.

Bootstrapping the trust is circular: `colony-keyring` has to be installed before the
repository can be verified. It follows the mechanism of `archlinux-keyring`. The images
carry the package, and an existing Arch Linux has to
[trust the key by hand](../docs/signing.md#packages) first.

## Publishing

Nothing here publishes. Releases are built, signed and published by
[`.github/workflows/release.yml`](../.github/workflows/release.yml): the signing subkey
lives only in that workflow's `release` environment, and the certification key never
leaves its owner. See [ADR-0010](../docs/decisions/0010-signing-in-ci.md).

`build.sh` builds and signs packages locally, for testing an image with
`iso/build.sh`. `genkey.sh` is the offline tool that created the key, kept for the
record and for a key rotation; it never runs in CI.
