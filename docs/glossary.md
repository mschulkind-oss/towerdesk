---
title: "Glossary"
date: 2026-12-30
status: draft
tags: [glossary]
summary: "Canonical definitions, exclusions, and origins for domain terms used across this repository."
vantage:
  status-chip: true
---

# Glossary

Each entry states what the term means, what it excludes, and where it originated.

## Authoritative Approval

A human-initiated decision recorded with non-forgeable human actor provenance that downstream agents are required to trust as settled authorization. Not an advisory notification, not a local UI-only toggle, and not an agent-authored confirmation.

- **Origin:** Coined during the architectural handoff establishing this Operator Cockpit as the trusted approval surface distinct from agent actors (2026-12-28).

## Execution Mandate

The obligation triggered by an [Authoritative Approval](#authoritative-approval): once the human approves an action, downstream agents execute it to completion without re-asking for confirmation, stopping only on a genuine new blocker or decision. Not a blanket permission for unrelated work or unapproved scope expansion.

- **Origin:** Coined alongside [Authoritative Approval](#authoritative-approval) during the architectural handoff (2026-12-28).

## Operator Cockpit

A standalone, cross-platform desktop, web, and mobile interface for one human supervising autonomous and interactive coding agents across local workstations and always-on remote hosts. Not a multi-tenant enterprise control plane, not a ticket database, and not a container runtime.

- **Origin:** Adopted during the architectural handoff to describe this project's role separate from coordination hubs and host brokers (2026-12-28).

## Provider Plugin

An adapter conforming to a capability-named seam that connects the cockpit to an external data or action source (such as approvals, live sessions, spend telemetry, or documentation links). Not a hardcoded integration baked into core logic and not an ownership transfer of the upstream provider's canonical store.

- **Origin:** Coined for this repository's foundational docs (2026-12-30) to keep integrations generic and replaceable.

## Separable Deployment

A configuration property ensuring the cockpit runs cleanly in local-only, web-only, or phone-only modes without requiring all other tiers, a hosted cloud relay, or corporate policy enforcement. Not a degraded offline mock that fails when optional services are absent.

- **Origin:** Coined for this repository's foundational docs (2026-12-30) from the standalone architecture requirement in the handoff brief.
