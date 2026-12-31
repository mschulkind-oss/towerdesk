---
title: "Roadmap"
date: 2026-12-30
status: draft
tags: [roadmap]
summary: "Sequenced phases from naming and UI stack research through native clients, plugins, and public open-source release."
vantage:
  status-chip: true
---

# Roadmap

Work is sequenced to lock down identity and client architecture before committing to cross-platform UI code. Scope boundaries live in the [charter](charter.md) and trade-off rules live in [operating principles](operating-principles.md).

## Phase 0 — Naming, Foundations & UI Stack Research

Settle the irreversible identity and technology decisions first so downstream scaffolds and client shells do not churn.

- Project name settled as **Towerdesk** (selected from the [naming brainstorm](brainstorm/naming.md)).
- Ratify the [charter](charter.md), [operating principles](operating-principles.md), and [glossary](glossary.md).
- Complete comparative research on cross-platform native-feeling UI frameworks covering Linux, macOS, Windows, Web/PWA, Android, and iOS, weighing shared-core plus native shells against unified toolkits — **complete** ([UI framework research](research/ui-frameworks-native-2026/summary.md): Shared-Core Daemon + Phased Native Shells).

## Phase 1 — Core Architecture, Plugin Contract & Approval Provenance

Define the public seams before building multiple clients or providers, following `extension-point-design`.

- Author the [architecture design](design/architecture.md) grounded in the Phase 0 UI framework decision.
- Specify the generic [Provider Plugin](glossary.md#provider-plugin) contract (capabilities, health states, event streams, actions).
- Specify the [Authoritative Approval](glossary.md#authoritative-approval) provenance flow ensuring one human click produces a verifiable [Execution Mandate](glossary.md#execution-mandate).
- Stand up the shared core and reference local/web server supporting [Separable Deployment](glossary.md#separable-deployment).

## Phase 2 — First-Class Clients (Desktop, Web/PWA, Mobile)

Deliver native-feeling clients over the shared core contract without lowest-common-denominator compromises.

- Build the self-hosted Web/PWA client (works standalone over private HTTPS without native installs).
- Stand up native desktop clients targeting Linux and macOS first, then Windows.
- Stand up the Android mobile client (salvaging and migrating the existing Kotlin/Compose client and offline outbox from upstream history), keeping architecture portable for future iOS support.

## Phase 3 — First-Party Plugins & Public Open-Source Release

Connect the core cockpit to concrete upstream providers and complete public release hygiene.

- Ship the initial plugin set: Inbox & Approvals, Sandbox/Host Approvals, Foreground Sessions, Multi-Machine Spend & Quotas, and Documentation Links.
- Complete public open-source release wiring: byte-exact Apache-2.0 `LICENSE`, exact-commit release gate with `CHANGELOG.md`, release artifact builds, and contributor onboarding verification.
