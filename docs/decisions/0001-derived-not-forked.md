# ADR-0001 - Arch Colony is a derivative, not a fork

**Status**: accepted - 2026-08-19

## Context

A distribution based on Arch can take two forms. A fork rebuilds all or part of
Arch's repositories under its own name and serves its own base packages. A
derivative leaves Arch's repositories in place and adds a layer on top.

The project's owner explicitly asked for the second form and cited the
relationship between SphereCord and Equibop: a derivative that follows upstream,
as opposed to a branch that splits off from it.

## Decision

`[core]`, `[extra]` and `[multilib]` point to Arch's official mirrors, declared
exactly as Arch declares them. `archlinux-keyring` stays the root of trust of the
base. Arch Colony adds one repository, `[colony]`, and nothing else.

## Consequences

Arch's security fixes arrive with no delay added by us. The maintenance load does
not grow with the size of the base. A user can audit that the base of their system
is genuine Arch.

The price is that we cannot change the behaviour of a base package. Any
customisation has to go through configuration, a systemd drop-in or a separate
package, never through a patch to an upstream one.

One constraint is permanent: a decision made by Arch can invalidate one of ours
without any package we ship changing. That flow has to be watched actively; see
[Following upstream](../model.md#following-upstream).

## Rejected alternatives

- A full fork of the repositories gives total control and costs a full-time team
  of maintainers. Not relevant to this project.
- Shadowing a few key packages looks like the reasonable version, and it is the
  path by which a project becomes a fork without having decided to.
  [ADR-0002](0002-no-shadowing.md) forbids it.
