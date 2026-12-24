# ADR-0002 - The no-shadowing rule

**Status**: accepted - 2026-08-19\
**Scope**: constrains every later decision

## Context

[ADR-0001](0001-derived-not-forked.md) states that Arch Colony is a derivative.
That position is not stable on its own: a derivative becomes a fork one package at
a time, whenever an exception looks justified locally. It takes a rule to make the
exception visible.

## Decision

**No package in the `[colony]` repository has the name of a package in `[core]`,
`[extra]` or `[multilib]`.**

No `provides` or `replaces` aimed at a base package. No `IgnorePkg`. No version
pinning. If a feature requires replacing a base package, it does not go into
`[colony]`. It goes into a separate repository, disabled by default, which the user
has to enable deliberately.

## Consequences

The rule prevents partial upgrades caused by us. By construction, `[colony]` can no
longer ship a rebuilt `systemd` while Arch publishes a newer one and leave the user
with an inconsistent base. There is no window of vulnerability between Arch's fix and
our rebuild, and no cascade of rebuilds at every `soname` bump.

It makes SELinux impossible in the main repository, since SELinux requires
`systemd-selinux`, `coreutils-selinux`, `pam-selinux`, `shadow-selinux`,
`util-linux-selinux` and about ten others. That is the real cost of the rule, and
we accept it: see [ADR-0003](0003-lsm-in-stages.md).

It also makes a separate, opt-in `[colony-selinux]` repository possible, where
shadowing is allowed because the user has explicitly agreed to leave the rule
behind. The guarantee stays intact for everyone else.

## Testing a proposal

A proposal violates this ADR if implementing it means answering "yes" to: *after
this change, can an Arch update break an Arch Colony machine when it would not have
broken an Arch machine?*
