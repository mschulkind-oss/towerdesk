---
title: "One shared core daemon with phased native shells beats any unified UI toolkit"
date: 2026-12-30
status: draft
stage: DESIGN
next: "Rule OQ-1 through OQ-3 to settle daemon language, approval provenance, and plugin transport"
tags: [architecture, design]
---

# One shared core daemon with phased native shells beats any unified UI toolkit

**Status:** 2026-12-30. Nothing built. Grounded in Phase 0 research ([summary](../research/ui-frameworks-native-2026/summary.md)).

> **In short.** Telltale runs one authoritative core daemon exposing an HTTP and Server-Sent Events (SSE) contract, paired with thin native client shells delivered in two tiers so every platform feels native without dragging in a lowest-common-denominator UI toolkit.

**Why it matters.** Unified cross-platform toolkits fail on Linux accessibility, Web/PWA ergonomics, Apache-2.0 licensing, or mobile salvage.

**The shape.** Core Daemon owns state and mandate issuance; Provider Plugins adapt external tools; Client Shells render and submit actions over HTTP + SSE.

**Cost.** More than one UI codebase over time; Tier 1 ships two (Web/PWA and Android) before Tier 2 adds desktop and iOS shells.

**Start at [§2](#2-components-and-one-writer-ownership)** — the component split and write ownership.

**Needs your ruling:** [OQ-1](#OQ-1), [OQ-2](#OQ-2), [OQ-3](#OQ-3).

**Reads with:** [charter.md](../charter.md) (scope and non-goals), [operating-principles.md](../operating-principles.md) (trade-off rules), [roadmap.md](../roadmap.md) (phased delivery), [ui-frameworks-native-2026/summary.md](../research/ui-frameworks-native-2026/summary.md) (Phase 0 verdict).

---

## 1. Settled Phase 0 verdict and non-goals

Phase 0 comparative research selected **Shared-Core Daemon with Phased Native Shells** (Hypothesis H5, 62% posterior probability, zero strong falsifiers):

- **Tier 1 (first):** A lean HTML, CSS, and TypeScript self-hosted Web/PWA over private HTTPS (covering always-on hosts, interim desktop use, and iOS Home Screen Web Push) paired with native Android Jetpack Compose and Material 3 (reusing the salvaged `android/` `:core` and `:app` modules).
- **Tier 2 (phased):** Native shells over the stabilized daemon contract — Linux GTK4/Libadwaita on Wayland, macOS and iOS SwiftUI, and Windows WinUI 3.

**Non-goals (hard exclusions):**

- **No canonical hub state:** Ticket/DAG stores, sandbox runtimes, session multiplexers, and spend ledgers stay in their upstream tools. Telltale never becomes a second system of record for them.
- **No corporate controls:** No multi-tenant RBAC, enterprise SSO, or hardcoded homelab hostnames.
- **No lowest-common-denominator UI toolkit:** Do not wrap desktop clients in WebKitGTK or canvas-rendered WebAssembly.

## 2. Components and one-writer ownership

Four components divide the system. Every mutable piece of state has exactly one writer, and pure decision logic stays separated from effectful I/O shells.

| Component | Responsibility | Single writer for | Pure vs. effectful boundary |
| :--- | :--- | :--- | :--- |
| **Core Daemon** | Serves HTTP + SSE API, reconciles plugin snapshots, validates and stores approvals, fans out live events. | Local SQLite state (approval ledger, outbox idempotency keys, plugin health cache, client preferences). | **Pure:** mandate validation, state-machine transitions, event ordering, merge/dedup rules. **Effectful:** HTTP/SSE server, SQLite commits, plugin invocations, push dispatch. |
| **Provider Plugin** | Adapts one external tool behind capability-named interfaces (`inbox`, `host-approvals`, `sessions`, `spend`, `docs`). | Upstream tool state (via the upstream tool's own API/CLI). | **Pure:** translating upstream payloads to canonical Telltale schemas. **Effectful:** upstream RPC/CLI calls, stream subscriptions, retries. |
| **Approval Provenance & Execution Mandate** | Turns one authenticated human click into an immutable, verifiable [Execution Mandate](../glossary.md#execution-mandate). | Append-only mandate records inside the Core Daemon ledger. | **Pure:** canonicalizing request digest, checking expiry/replay/nonce, producing mandate payload. **Effectful:** signing/persisting record and dispatching to target plugin. |
| **Client Shells** | Render views natively per platform, maintain offline outbox, send signed/authenticated user actions. | Local client cache and offline action outbox (reconciled by idempotency key on reconnect). | **Pure:** view-model reduction from SSE stream + local optimistic state. **Effectful:** HTTP/SSE transport, local persistence, OS notifications. |

**Separable deployment:** The Core Daemon runs cleanly in local-only (loopback), web-only (self-hosted HTTPS serving the PWA), or phone-only (remote daemon + Android client) modes without requiring optional plugins or companion hosts.

## 3. Failure modes, degenerate inputs, and concurrency

- **Empty or zero-plugin startup:** The daemon starts normally with zero configured plugins and serves an empty cockpit snapshot with an explicit onboarding status rather than crashing or hanging.
- **Unreachable or slow plugin:** One degraded plugin never blocks snapshots or SSE updates from healthy plugins. Each plugin carries an explicit health state (`healthy`, `degraded`, `offline`, `unconfigured`) with the last error summary and timestamp. Default request timeout is `10s` per plugin call; SSE reconnect backoff starts at `1s` and doubles to a `30s` cap.
- **Duplicate or out-of-order approvals:** Every approval submission carries a client-generated idempotency key (`UUID`). Two clicks or a replayed offline outbox entry with the same key return the existing mandate without re-executing the downstream action. Conflicting actions targeting an already-decided item return HTTP `409 Conflict` with the winning mandate record.
- **Monotonic event ordering:** The daemon assigns a strictly increasing integer sequence (`seq`) to every SSE event. Clients resume via `Last-Event-ID`; if the requested sequence has fallen out of retention, the daemon sends a `resync` event instructing the client to refetch a fresh snapshot.
- **Forbidden behavior:** The daemon never silently retries a non-idempotent approval action, never asks the human to re-approve an already-mandated action unless a genuine new blocker appears, and never blocks the HTTP server on a single plugin's I/O.

## 4. What done looks like

Phase 1 is complete when an operator can verify all four observable outcomes without guessing:

1. Starting the Core Daemon with zero plugins serves a valid health endpoint, snapshot endpoint, and SSE stream cleanly.
2. Registering a mock [Provider Plugin](../glossary.md#provider-plugin) surfaces items, health transitions, and a mock approval flow in both the Web/PWA and Android clients.
3. Submitting an [Authoritative Approval](../glossary.md#authoritative-approval) twice with the same idempotency key produces exactly one mandate record and one downstream execution call.
4. Dropping and reconnecting the SSE stream resumes from `Last-Event-ID` with zero lost or duplicated events.

## 5. Open Questions

<!-- vantage: question id="OQ-1" leaning="A (Go) — fastest build/test loop, single static binary, and minimal dependency friction for an HTTP + SSE daemon" -->
### Core daemon implementation language — Go or Rust?

You are standing up the single Core Daemon that serves HTTP + SSE, runs a local SQLite ledger, and talks to Provider Plugins. You start writing the first reference daemon and shipping cross-platform binaries for Linux, macOS, and Windows. Today, the repository has no backend language locked in yet (only salvaged Android Kotlin/Compose code and docs). Because every client shell depends on the daemon's wire contract and operators will build and run it across workstations and always-on hosts, the language choice sets contributor velocity, binary distribution, and plugin ergonomics.

- **A — Go.** Single static binary, fast compile and test loops, mature `net/http` + SSE support, trivial cross-compilation, and low contributor barrier. Trade-off: garbage-collected runtime (negligible for an I/O-bound cockpit daemon) and slightly higher idle RSS (~10–25 MB) than Rust.
- **B — Rust.** Smallest memory footprint, zero GC pauses, and strict compile-time safety across complex state machines. Trade-off: slower compile/iteration loops, steeper contributor onboarding, and more friction when wiring cross-platform toolchains and SQLite bindings.

_Leaning:_ A (Go) — fastest build/test loop, single static binary, and minimal dependency friction for an HTTP + SSE daemon.

<!-- vantage: question id="OQ-2" leaning="A (Daemon-signed mandate record with opaque token) — zero extra crypto setup for local-only mode while staying verifiable across hosts" -->
### How should an Authoritative Approval prove provenance to downstream agents?

A human clicks Approve on their phone or browser for an agent action. The Core Daemon validates the request, persists the approval, and forwards the resulting Execution Mandate to the target Provider Plugin so downstream agents execute without re-asking. Today, no mandate format or verification rule exists yet. Because a mandate must work seamlessly in local-only loopback mode as well as over remote HTTPS without asking users to manage complex PKI, we need to choose the verification contract.

- **A — Daemon-signed mandate record (Ed25519 key generated on first run).** The daemon signs a canonical JSON mandate (item ID, action, request digest, actor, timestamp, nonce, expiry) with a local Ed25519 key and exposes the public key via a well-known endpoint. Plugins and downstream agents verify signatures offline without extra setup. Trade-off: requires protecting one local key file with standard filesystem permissions.
- **B — Bearer/session reference verified against the daemon HTTP API.** The daemon stores the mandate and passes an opaque ID; downstream agents call back to confirm authenticity. Trade-off: zero key management, but requires live daemon reachability for every verification check.

_Leaning:_ A (Daemon-signed mandate record with opaque token) — zero extra crypto setup for local-only mode while staying verifiable across hosts.

<!-- vantage: question id="OQ-3" leaning="A (Subprocess JSON-RPC/HTTP over stdio or Unix socket) — clean Apache-2.0 isolation, language-agnostic plugins, and zero dynamic linking issues" -->
### How should Provider Plugins communicate with the Core Daemon?

An operator connects Telltale to external tools (inbox/approvals, sandbox/host approvals, foreground sessions, spend & quotas, and docs links) through capability-named Provider Plugins. They install or enable a plugin binary on the same machine as the daemon and restart or reload. Today, no plugin transport contract exists yet. Because plugins must be separable, crash-isolated, and implementable in any language without recompiling Telltale, we need one default transport seam.

- **A — Local subprocess over stdio (newline-delimited JSON) or Unix domain socket.** The daemon launches or connects to each configured plugin as a separate OS process, framing versioned JSON messages with explicit capability negotiation. A crashing plugin cannot crash the daemon, and plugins can be written in any language. Trade-off: small IPC serialization overhead (sub-millisecond, irrelevant for human cockpit actions).
- **B — In-process compiled plugins only.** Plugins are linked directly into the daemon binary at build time. Trade-off: simplest runtime deployment with zero IPC, but forces every plugin into the daemon's language and requires rebuilding Telltale to add or upgrade a provider.

_Leaning:_ A (Subprocess JSON-RPC/HTTP over stdio or Unix socket) — clean Apache-2.0 isolation, language-agnostic plugins, and zero dynamic linking issues.
