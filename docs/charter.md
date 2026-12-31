---
title: "Project Charter"
date: 2026-12-30
status: draft
tags: [charter, architecture]
summary: "Purpose, pillars, storage boundaries, non-goals, and neighboring tool seams for the Operator Cockpit."
vantage:
  status-chip: true
---

# Project Charter

## Thesis & Core Value

**Towerdesk** is a standalone, cross-platform [Operator Cockpit](glossary.md#operator-cockpit) for a single human managing autonomous and interactive coding agents across local workstations and always-on remote hosts. It brings pending approvals, live sessions, host sandboxes, spend telemetry, and documentation links into one calm view and acts as the [Authoritative Approval](glossary.md#authoritative-approval) surface that downstream agents trust.

## Working Model & Pillars

- **Authoritative human approvals:** Once the human clicks Approve on desktop, web, or phone, the cockpit records non-forgeable human provenance that serves as an [Execution Mandate](glossary.md#execution-mandate). Downstream agents execute to completion without re-asking unless a genuine new blocker or decision appears.
- **Native-feeling, first-class clients:** Target Linux, macOS, and Windows desktops, a self-hosted Web/PWA, and mobile clients (Android first, keeping iOS portability). Native ergonomics (scrolling physics, keyboard shortcuts, notifications, tray/menu bar integration, accessibility) take precedence over a lowest-common-denominator wrapper.
- **[Separable Deployment](glossary.md#separable-deployment):** Every installation works cleanly local-only, web-only, or phone-only, with zero mandatory cloud relays and zero corporate policy controls.
- **Capability-based extensibility:** Integrations connect through generic [Provider Plugins](glossary.md#provider-plugin) so adopters plug in their own tools rather than inheriting one hardcoded homelab stack.

## State, Storage & Ephemerality

Canonical records stay with the upstream systems that own them:

- **Owned by upstream providers:** Tickets, DAGs, approval queues, sandbox/host-execution audit logs, live terminal session registries, and spend/quota ledgers.
- **Owned locally by the cockpit:** User UI preferences, connected host/plugin configuration, and authentication material for reaching configured providers.
- **Ephemeral and rebuildable:** Cached provider feeds, rendered list snapshots, and offline outbox queues awaiting delivery. Clearing the cache loses no authoritative record.

## Non-Goals

1. **No corporate policy or multi-tenant controls.** There is no MDM, RBAC, compliance policy engine, or enterprise tenant model.
2. **Not a replacement ticket or DAG database.** Durable task coordination and dependency graphs live in their upstream hub.
3. **Not a container or sandbox runtime.** Host isolation, broker policy, and command execution live in the underlying sandbox layer.
4. **Not a terminal multiplexer or remote shell.** Clicking a live session opens or attaches to the existing session; the cockpit does not replace the underlying transport.
5. **Not a primary billing or token ledger.** Usage collection, deduplication, and quota polling belong to the telemetry collector.

## What Stays Out

Each neighboring layer keeps its own center of gravity and its own store. When used standalone, tools may overlap slightly at the edges; when paired, the seams below govern ownership.

| Neighboring Layer | What It Owns | What Stays in the Cockpit |
| :--- | :--- | :--- |
| Coordination, ticket, and DAG hub (such as Flapboard) | Markdown-canonical tickets, threaded discussions, dependency graphs, and human-actor provenance | Rendering inbox/approval items and forwarding signed human decisions |
| Sandbox and host-execution broker (such as `yolo-jail`) | Container lifecycle, request queues, host revalidation, and execution audit logs | Surfacing pending requests and dispatching approve/deny commands |
| Foreground session multiplexer and registry (such as `tmux`, `mosh`, or `herder`) | Persistent terminal sessions, attach transports, and live process introspection | Listing active sessions and jumping directly into the chosen session |
| Multi-machine spend and quota ledger (such as `tokenbadger`) | Log ingestion, turn deduplication, and single-writer quota polling | Displaying aggregated spend, quotas, and host-health summaries |
| Documentation viewer and renderer (such as Vantage) | Markdown rendering, validation, diagrams, and planning badges | Linking directly to project docs, roadmaps, and active reviews |
