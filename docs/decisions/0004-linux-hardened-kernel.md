# ADR-0004 - Kernel: Arch's `linux-hardened`, no package of our own

**Status**: accepted - 2026-08-19\
**Validated on 2026-08-21**: the BTF question that was holding it back is settled,
see [below](#resolved-on-2026-08-21-linux-hardened-does-have-btf).

## Context

The project asks for a "super powerful" kernel, and above all for a kernel on which
Colony Firewall Control works 100%. These two requirements do not point the same
way: a performance kernel and a hardened kernel make opposite trade-offs.

CFC imposes concrete constraints: NFQUEUE and nftables for interception, and reading
`/proc/net/*` and `/proc/*/fd` to attribute traffic to processes. What has changed is
an eBPF subsystem now being integrated upstream, which moves requirements such as
BTF/CO-RE from "later" to "now".

## Decision

Arch Colony ships Arch's official **`linux-hardened`** package, together with our own
`sysctl` settings and boot parameters, packaged separately
(`colony-hardening-sysctl`). No kernel package of our own.

## Consequences

There is no rebase cost, since the kernel follows Arch, and no DKMS breakage specific
to us. It also helps CFC directly: `linux-hardened` restricts unprivileged user
namespaces, which closes the `unshare -rn` bypass that CFC's hardening documentation
explicitly acknowledges as a limit of its NFQUEUE model.

On the other side, we do not control the kernel configuration. If `linux-hardened`
disables an option CFC needs, our only recourse is to reopen this ADR.

"Powerful" is an ambiguous word, and this decision settles it in favour of
robustness, not throughput. The user can still install a performance kernel from
Arch's repositories. It is just not what we ship or test by default.

## Resolved on 2026-08-21: `linux-hardened` does have BTF

The kernel does not expose its configuration: there is no `/proc/config.gz` and no
`IKCFG_ST` section in its image. The answer came indirectly, and it is clear.

An arbitrary module from the package, `aegis128-aesni.ko`, contains a `.BTF` section:

```
[38] .BTF   PROGBITS   0000000000000000   002304   00036e
```

`CONFIG_DEBUG_INFO_BTF_MODULES` **depends** on `CONFIG_DEBUG_INFO_BTF`: BTF for the
modules cannot exist without BTF for the kernel. The presence of `pahole` in the
dependencies of `linux-hardened-headers` corroborates this, since that tool is only
used to generate BTF.

Colony Firewall Control's CO-RE eBPF loader can therefore work on the kernel this
distribution ships, and this ADR is validated.

Also checked along the way: Arch's five kernels (`linux`, `linux-lts`, `linux-zen`,
`linux-hardened`, `linux-rt`) all carry `pahole`, so probably all have BTF. **BTF is
therefore not the criterion that would limit a choice of kernel**; see
[the section on that choice](#choosing-a-kernel-at-installation-why-it-is-not-a-checkbox).

One thing remains unverified and can only be verified at run time: that CFC's eBPF
programs actually **load**. BTF is necessary, not sufficient. Lockdown under Secure
Boot and the BPF restrictions specific to `linux-hardened` could still get in the way.

## Still to verify

These points decide whether the decision holds. They need to be checked on a machine
and against Arch's configuration sources, not reasoned about.

1. Are `CONFIG_BPF_SYSCALL`, `CONFIG_CGROUP_BPF`, `CONFIG_BPF_JIT`,
   `CONFIG_NETFILTER_NETLINK_QUEUE` and `CONFIG_NF_TABLES` present?

   Partial measurement of 2026-08-19, read from `/proc/config.gz` on an up-to-date
   Arch machine running the `linux` kernel **7.1.8-arch1-3**:

   ```
   CONFIG_DEBUG_INFO_BTF=y          CONFIG_BPF_SYSCALL=y
   CONFIG_BPF_JIT=y                 CONFIG_CGROUP_BPF=y
   CONFIG_NETFILTER_NETLINK_QUEUE=m CONFIG_NF_TABLES=m
   ```

   All six options are present, BTF included. **This does not validate the ADR**: the
   measurement was made on the `linux` package, not on `linux-hardened`, which has its
   own configuration. The result makes the hypothesis likely without proving it. The
   check has to be repeated on a system booted under `linux-hardened`.

   First divergence observed, 2026-08-20: `linux-hardened` does not read the same
   things `linux` does. archiso's `baseline` profile compresses its `airootfs` as
   erofs+LZMA with tail-packing. The image boots under `linux-hardened`, then fails to
   read its own metadata:

   ```
   erofs (device loop0): failed to read inode meta block (nid: 9275766): -4
   ```

   The image is not at fault: the `linux` kernel of the host machine mounts it and
   reads its files without error. The difference is in the kernel configuration. The
   Arch Colony profile therefore uses squashfs+xz, like Arch's `releng` profile. This
   observation says nothing about BTF, but it confirms that the hypothesis in this
   point has to be verified, not assumed.

2. Three things that are often confused have to be told apart: the restriction of
   *unprivileged* eBPF (no effect on a root daemon with `CAP_BPF`), the build
   configuration, and lockdown at run time. Under Secure Boot, lockdown turns on
   automatically and can block BPF operations for root itself. That is the scenario
   that works on the development machine and breaks for the user.

## Choosing a kernel at installation: why it is not a checkbox

`archinstall` offers six kernels because it runs a fresh `pacstrap`: the kernel is a
parameter there, decided before anything is written. Arch Colony copies a file system
that is already built, so `linux-hardened` is **already on the disk** when the user
sees the first page. A choice would add a kernel, not replace one.

Two concrete obstacles have to be removed before touching this:

- `bootloader` runs **before** `packages` in the sequence. A kernel installed from the
  software page would get no boot entry: present on the disk, invisible at boot.
- CFC would have to be verified on every kernel offered, which can only be done by
  running it.

What remains consistent without calling anything into question is an **additional**
fallback kernel, `linux-lts`, as a second boot entry. It does not undermine "hardened
by default"; it makes it survivable the day an update breaks something. To be handled
at milestone J4, which already touches the kernel and the boot chain.

## Rejected alternatives

- A `linux-colony` of our own gives total control, but brings a rebase at every
  version and responsibility for the Secure Boot signature. The reason to keep it in
  reserve disappeared when BTF was confirmed. It would only come back if lockdown
  prevented CFC from loading its programs, which remains to be verified at run time.
- A hardened performance base: the two goals pull in opposite directions.
- A choice between two kernels was rejected on 2026-08-19 because we did not yet have
  a single kernel that worked. We do now, so that argument has fallen: the section on
  choosing a kernel at installation replaces this one.
