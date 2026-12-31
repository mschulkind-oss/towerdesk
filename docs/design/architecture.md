---
title: "One shared core daemon with phased native shells beats any unified UI toolkit"
date: 2026-12-30
status: in-review
stage: DESIGN
next: "Rule OQ-1 through OQ-3 to settle daemon language, approval provenance, and plugin transport"
tags: [architecture, design]
summary: "Core daemon, capability-named plugin contract, authoritative approval flow, and phased native client shells."
vantage:
  status-chip: true
design-audit:
  content-sha256: "b2db340e79ef7232ff3e0da50aff73d03c762ae3fb6aecf2183bd789f6147241"
  open-oqs:
    - OQ-1
    - OQ-2
    - OQ-3
---

# One shared core daemon with phased native shells beats any unified UI toolkit

**Status:** 2026-12-30. Nothing built. Grounded in Phase 0 research ([summary.md](../research/ui-frameworks-native-2026/summary.md)); salvaged Android client modules exist in `android/`.

> **In short.** Towerdesk runs one authoritative core daemon exposing an HTTP and Server-Sent Events (SSE) contract, paired with thin native client shells delivered in two tiers so every platform feels native without dragging in a lowest-common-denominator UI toolkit.

**Why it matters.** Unified cross-platform toolkits fail on Linux accessibility, Web/PWA ergonomics, Apache-2.0 licensing, or Android salvage.

**The shape.** Core Daemon owns local state, event fan-out, and mandate issuance; [Provider Plugins](../glossary.md#provider-plugin) adapt external tools; Client Shells render views and submit actions over HTTP + SSE.

**Cost.** More than one UI codebase over time; Tier 1 ships two (Web/PWA and Android) before Tier 2 adds native desktop and iOS shells.

**Start at [§2](#2-components-and-one-writer-ownership)** — the component split and write ownership.

**Needs your ruling:** [OQ-1](#OQ-1), [OQ-2](#OQ-2), [OQ-3](#OQ-3).

**Reads with:** [charter.md](../charter.md) (scope and non-goals), [operating-principles.md](../operating-principles.md) (trade-off rules), [glossary.md](../glossary.md) (canonical terms), [roadmap.md](../roadmap.md) (phased delivery), [summary.md](../research/ui-frameworks-native-2026/summary.md) (Phase 0 verdict).

---

## 1. Phase 0 verdict, constraints, and non-goals

Phase 0 comparative research ([summary.md](../research/ui-frameworks-native-2026/summary.md)) selected **Shared-Core Daemon with Phased Native Shells** (Hypothesis H5, 62% posterior probability, zero strong falsifiers) for the [Operator Cockpit](../glossary.md#operator-cockpit):

- **Tier 1 (first):** A lean HTML, CSS, and TypeScript self-hosted Web/PWA over private HTTPS (covering always-on hosts, interim desktop use, and iOS Home Screen Web Push) paired with native Android Jetpack Compose and Material 3 (reusing the salvaged `android/` `:core` and `:app` modules).
- **Tier 2 (phased):** Thin native shells over the stabilized daemon contract — Linux GTK4/Libadwaita on Wayland, macOS and iOS SwiftUI, and Windows WinUI 3.

**Non-goals (hard exclusions):**

- **No canonical hub state:** Ticket/DAG stores, sandbox runtimes, session multiplexers, and spend ledgers stay in their upstream tools. Towerdesk never becomes a second system of record for them.
- **No corporate controls:** No multi-tenant RBAC, MDM, enterprise SSO, or hardcoded homelab hostnames.
- **No lowest-common-denominator UI toolkit:** Do not wrap desktop clients in WebKitGTK or canvas-rendered WebAssembly.
- **No mandatory cloud relay:** Every mode of [Separable Deployment](../glossary.md#separable-deployment) works locally or over private HTTPS without third-party hosted relays.

**Alternatives considered and rejected:**

| Alternative | Disposition |
| :--- | :--- |
| Unified cross-platform UI toolkits (Compose Multiplatform Desktop, Avalonia 12, Flutter, Slint, Qt 6) | Rejected per Phase 0 research — each fails Linux accessibility, canvas WebAssembly ergonomics, Apache-2.0 licensing, or Android Compose salvage. |
| WebView desktop wrappers (Tauri v2, Wails v3 on WebKitGTK) | Rejected for Linux desktop due to systemic WebKitGTK NVIDIA/Wayland DMA-BUF blank-screen and protocol crashes. |
| Direct client-to-provider polling (no Core Daemon) | Rejected — forces every client shell to duplicate plugin authentication, approval provenance signing, SSE fan-out, and offline outbox reconciliation. |

## 2. Components and one-writer ownership

Four components divide the system. Every mutable piece of state has exactly one writer, and pure decision logic stays separated from effectful I/O shells.

```mermaid
flowchart LR
    shells["Client Shells (Web/PWA, Android, Native Desktop)"]
    daemon["Core Daemon (HTTP + SSE, SQLite Ledger)"]
    plugins["Provider Plugins (Capability-Named Adapters)"]
    upstream["Upstream Tools (Hub, Sandbox, Sessions, Spend, Docs)"]

    shells -->|"HTTP actions + Idempotency-Key"| daemon
    daemon -->|"SSE stream (epoch, seq)"| shells
    daemon -->|"Capability queries + Execution Mandate"| plugins
    plugins -->|"Snapshots, health, events"| daemon
    plugins <-->|"Tool-native API / CLI"| upstream
```

| Component | Responsibility | Single writer for | Pure vs. effectful boundary |
| :--- | :--- | :--- | :--- |
| **Core Daemon** | Serves HTTP + SSE API, reconciles plugin snapshots, validates and stores approvals, fans out live events. | Local SQLite state (approval provenance ledger, outbox idempotency keys, plugin health cache, client preferences). | **Pure:** mandate validation, state-machine transitions, event ordering, merge/dedup rules. **Effectful:** HTTP/SSE server, SQLite commits, plugin calls, Web Push dispatch. |
| **[Provider Plugin](../glossary.md#provider-plugin)** | Adapts one external tool behind capability-named interfaces (`inbox`, `host-approvals`, `sessions`, `spend`, `docs`). | Upstream tool state (via the upstream tool's own API or CLI). | **Pure:** translating upstream payloads to canonical Towerdesk schemas. **Effectful:** upstream RPC/CLI calls, stream subscriptions, transport I/O. |
| **Approval Provenance & [Execution Mandate](../glossary.md#execution-mandate)** | Turns one authenticated human click into an immutable, verifiable mandate record. | Append-only mandate records inside the Core Daemon ledger. | **Pure:** canonicalizing request digest, checking expiry/replay/nonce, producing mandate payload. **Effectful:** signing/persisting record and dispatching to target plugin. |
| **Client Shells** | Render views natively per platform, maintain offline outbox, send authenticated user actions. | Local client cache and offline action outbox (reconciled by idempotency key on reconnect). | **Pure:** view-model reduction from SSE stream and local optimistic state. **Effectful:** HTTP/SSE transport, local persistence, OS notifications. |

### Storage boundaries and existing state

- **Durable local daemon state (SQLite, WAL mode):** Operator UI preferences, configured plugin registrations, the append-only approval provenance ledger, idempotency key records, and local daemon keys (pairing tokens, VAPID keys for Web Push, and signing key if [OQ-2](#OQ-2) selects Option A).
- **Ephemeral rebuildable state:** Cached provider feed snapshots, the in-memory/ring-buffered SSE event log, and client-side offline outbox caches. Clearing ephemeral state loses no authoritative record; the daemon rebuilds snapshots from configured plugins on startup.
- **State that already exists:** No Core Daemon or SQLite database exists in the tree today, so zero daemon schema migration is required. The repository contains salvaged Android `:core` and `:app` modules under `android/` that already implement an offline outbox (`Idempotency-Key`, auth-pause states) and an SSE resume parser (`epoch`, `seq`, `resync_required`). Phase 2 migrates `android/` from hub-specific DTOs onto Towerdesk's capability-neutral daemon API while keeping that outbox and SSE resume model intact.

## 3. Core daemon wire contract and separable deployment

Client Shells talk exclusively to the Core Daemon over versioned HTTP JSON and SSE (`/v1/*`). The wire contract is independent of the daemon's implementation language ([OQ-1](#OQ-1)).

### HTTP and SSE surface

| Endpoint | Behavior |
| :--- | :--- |
| `GET /v1/health` | Returns daemon version, current `epoch` (UUID generated when a fresh database is initialized), uptime, and per-plugin health summaries (`healthy`, `degraded`, `offline`, `unconfigured`). Always responds even when zero plugins are configured or all plugins are offline. |
| `GET /v1/snapshot` | Returns the current reconciled cockpit state across all configured plugins (items grouped by capability, plugin health states with `last_observed_at`, and the current `epoch` and `head_seq`). |
| `GET /v1/events` | Long-lived SSE stream emitting ordered events carrying `id: <seq>` and JSON data with `epoch`, `seq`, `type`, `plugin_id`, and payload. Clients reconnect with `Last-Event-ID` (and optional `epoch` query parameter). If `epoch` mismatches or the requested `seq` fell out of retention, the daemon immediately emits `event: resync_required` with `{epoch, head_seq}` so the client refetches `GET /v1/snapshot`. |
| `POST /v1/approvals` | Submits an [Authoritative Approval](../glossary.md#authoritative-approval) decision (`approve` or `deny`) with a required `Idempotency-Key` header (UUID). Returns the resulting [Execution Mandate](../glossary.md#execution-mandate) (`201 Created` on first commit, `200 OK` on idempotent replay, `409 Conflict` with the winning mandate if another decision already settled the item). |
| `POST /v1/plugins/reload` | Reloads plugin configuration and re-runs discovery without restarting the HTTP server or dropping client SSE connections. |

Verification surface details (public-key discovery endpoint versus live mandate-check endpoint) depend on [OQ-2](#OQ-2).

### Separable deployment modes

The Core Daemon supports all three [Separable Deployment](../glossary.md#separable-deployment) modes from one binary and configuration schema, with zero mandatory cloud relays or corporate controls:

| Mode | Bind & transport | Client authentication | Notifications & offline support |
| :--- | :--- | :--- | :--- |
| **Local-only** | Loopback HTTP (`127.0.0.1`, default port `7470`). | Local operator bearer token stored in the user's config directory (`0600` permissions). | OS-native notifications via local desktop shell or browser tab; no TLS ceremony required. |
| **Web-only** | Self-hosted HTTPS (reverse proxy or private-network TLS) serving both the Web/PWA static bundle and `/v1/*`. | Pairing token exchanged for an `HttpOnly`, `SameSite=Strict`, `Secure` session cookie (or bearer token for API clients). | W3C Web Push (VAPID) for background alerts, including iOS Home Screen PWAs. |
| **Phone-only** | Remote Core Daemon reachable over private HTTPS. | Per-device bearer token configured via pairing QR/URL (`Authorization: Bearer <token>`). | Android client persists actions in its local offline outbox and drains them on reconnect using `Idempotency-Key`. |

## 4. Provider plugin contract

Every external integration connects through a capability-named [Provider Plugin](../glossary.md#provider-plugin) so core logic never hardcodes tool names, hostnames, or homelab layouts. Transport mechanics (local subprocess versus HTTP + SSE service) are governed by [OQ-3](#OQ-3); the semantic contract below holds under either transport.

### Capabilities and manifest

On registration, each plugin declares a static manifest containing:

- **Identity:** `plugin_id` (unique per daemon instance), `display_name`, `contract_version` (`v1`).
- **Capabilities:** One or more of `inbox`, `host-approvals`, `sessions`, `spend`, `docs`. A single plugin may declare multiple capabilities, and multiple plugins may supply the same capability (for example, two hosts each providing `host-approvals`).
- **Update mode:** `stream` (plugin pushes incremental events to the daemon) or `poll` (daemon fetches snapshots on a declared interval, defaulting to `30s`).

### Lifecycle, triggers, and health states

- **Discovery and startup:** The daemon reads configured plugins once at startup and on explicit `POST /v1/plugins/reload` (or `SIGHUP`). Each plugin is initialized concurrently on its own worker so one slow plugin never delays daemon startup.
- **Health probes:** The daemon probes each configured plugin every `30s` (and immediately after a transport disconnect).
- **Health state machine:** Every plugin is always in one of four explicit states, surfaced on `GET /v1/health`, `GET /v1/snapshot`, and SSE health-change events:
  - `unconfigured`: Declared in config with missing required settings or credentials; never polled until fixed and reloaded.
  - `healthy`: Last probe or stream heartbeat succeeded within the staleness window (`90s`, three missed probes).
  - `degraded`: Plugin responded with partial data or transient upstream errors; cached items remain visible with a stale badge and `last_observed_at`.
  - `offline`: Transport unreachable or probe timed out (`10s`); cached items are marked disconnected with `last_error` and `last_observed_at`.
- **Truthful visibility invariant:** A `degraded` or `offline` plugin never renders as an empty green queue. Its last-observed timestamp and error summary stay visible until a fresh successful snapshot arrives.

### Action dispatch

When the Core Daemon dispatches an approval or action to the owning plugin, it passes the target `item_id`, the requested decision, the `Idempotency-Key`, and the [Execution Mandate](../glossary.md#execution-mandate) payload. The plugin returns one of four structured outcomes:

- `acknowledged`: Upstream tool accepted and recorded the decision.
- `already_decided`: Upstream tool reports a prior conflicting decision (daemon reconciles and surfaces the upstream record).
- `retryable_error`: Transient upstream or transport failure (daemon marks `dispatch_failed` and surfaces an explicit retry affordance; never silently retries a non-idempotent write).
- `permanent_error`: Validation or authorization refusal from upstream (surfaced immediately with the concrete next step).

## 5. Authoritative approval and execution mandate flow

One authenticated human click in any Client Shell produces a single, durable [Authoritative Approval](../glossary.md#authoritative-approval) that downstream agents trust as an [Execution Mandate](../glossary.md#execution-mandate).

### End-to-end sequence

1. **Human action (Client Shell):** The operator clicks Approve or Deny. The shell generates a fresh UUID `Idempotency-Key`, records the action in its local outbox (if offline-capable), and sends `POST /v1/approvals` with the operator's auth credential, `plugin_id`, `item_id`, `action`, and `request_digest` (hash of the exact item state the human reviewed).
2. **Validation and idempotency check (Core Daemon, pure):** The daemon verifies auth, checks payload size (`≤ 64 KiB`), and looks up `Idempotency-Key` in SQLite. If the key already exists, the daemon returns `200 OK` with the stored mandate without mutating state or calling the plugin.
3. **Serialized ledger commit (Core Daemon, effectful):** Inside a single SQLite write transaction serialized per `(plugin_id, item_id)`, the daemon verifies the item is still `pending`. If another decision already settled the item, the daemon aborts and returns `409 Conflict` carrying the winning mandate. Otherwise, it appends an immutable mandate record (`mandate_id`, `plugin_id`, `item_id`, `action`, `request_digest`, `actor`, `issued_at`, `nonce`, `expires_at`, and provenance proof per [OQ-2](#OQ-2)) in state `mandated`.
4. **Plugin dispatch (Core Daemon → Provider Plugin):** After committing the ledger row, the daemon dispatches the mandate to the target plugin (timeout `10s`) and records the transition to `acknowledged` or `dispatch_failed`.
5. **Live fan-out (Core Daemon → Client Shells):** Every state transition (`mandated`, `acknowledged`, `dispatch_failed`) emits a monotonic SSE event so all connected shells converge immediately without polling.

### Approval state machine

```mermaid
stateDiagram-v2
    [*] --> pending: Plugin surfaces approval item
    pending --> mandated: Human submits decision (ledger commit)
    pending --> expired: Upstream deadline passes
    pending --> superseded: Upstream item changes digest
    mandated --> acknowledged: Plugin confirms upstream acceptance
    mandated --> dispatch_failed: Plugin timeout or error
    dispatch_failed --> acknowledged: Operator-triggered retry succeeds
```

> [!WARNING]
> **Digest mismatch blocks stale approvals.** If an upstream item changes between when the human viewed it and when `POST /v1/approvals` arrives, `request_digest` no longer matches the current snapshot. The daemon rejects the request with `409 Conflict` (`stale_digest`) so the human never blindly approves a modified command or diff.

## 6. Failure modes, defaults, concurrency, and forbidden behavior

### Operational defaults

Every configurable knob ships with a concrete default and unit:

| Knob | Default | Scope |
| :--- | :--- | :--- |
| Loopback bind port (local-only mode) | `7470` | Core Daemon HTTP server |
| Plugin RPC / action call timeout | `10s` | Per plugin invocation |
| Plugin health probe interval | `30s` | Per configured plugin |
| Plugin staleness threshold | `90s` | Marks `healthy` → `degraded`/`offline` |
| Poll-mode plugin snapshot interval | `30s` | Plugins declaring `poll` mode |
| SSE heartbeat keepalive interval | `15s` | Per connected SSE client |
| SSE client reconnect backoff | `1s` initial, `2×` step, `30s` cap (with jitter) | Client Shells |
| SSE event retention ring buffer | `1,000` events or `24h` (whichever hits first) | Core Daemon SSE stream |
| SQLite busy timeout | `5s` (WAL mode) | Core Daemon ledger |
| Approval request body limit | `64 KiB` | `POST /v1/approvals` |
| Idempotency key retention | `30d` | Core Daemon SQLite ledger |

### Degenerate inputs and failure paths

- **Zero configured plugins:** The daemon starts normally, serves `200 OK` on `GET /v1/health` and `GET /v1/snapshot` with an empty plugin list and explicit onboarding status, and accepts SSE connections.
- **Unreachable, crashing, or slow plugin:** Isolated to its own worker and `10s` timeout. Healthy plugins continue serving snapshots and SSE events without stalling; the failing plugin transitions to `offline` with `last_error` and `last_observed_at`.
- **Malformed or oversized approval requests:** Missing or non-UUID `Idempotency-Key` returns `400 Bad Request`; payloads exceeding `64 KiB` return `413 Payload Too Large`; unknown `plugin_id` or `item_id` returns `404 Not Found`. None mutate ledger state.
- **SSE disconnect, lag, or daemon restart:** Clients reconnect with `Last-Event-ID`. If the daemon's `epoch` changed or `Last-Event-ID` fell behind the retention window (`1,000` events / `24h`), the daemon emits `event: resync_required` with `{epoch, head_seq}`, and the client refetches `GET /v1/snapshot`.
- **Plugin crash or timeout mid-dispatch:** The mandate is already durably committed in SQLite as `mandated` → `dispatch_failed`. The daemon surfaces the failure and the concrete next step (operator retry or upstream inspection) rather than silently re-executing a potentially non-idempotent upstream call.

### Concurrency and ordering

- **Concurrent approvals on the same item:** Serialized inside SQLite by a unique constraint on active decisions per `(plugin_id, item_id)`. If the human clicks Approve on phone and desktop simultaneously with different keys, one transaction commits (`201 Created`) and the other receives `409 Conflict` with the winning mandate.
- **Event ordering:** The Core Daemon assigns a strictly increasing 64-bit integer `seq` per `epoch` to every SSE event. Clients ignore any event with `seq ≤ last_applied_seq` within the same `epoch`.

### Forbidden behavior

The Core Daemon and Client Shells must **never**:

- Silently retry a non-idempotent approval dispatch after an ambiguous timeout or `dispatch_failed` result.
- Ask the human to re-approve an action that already holds a valid, unexpired [Execution Mandate](../glossary.md#execution-mandate) unless the upstream item changed (`stale_digest`) or a genuine new blocker appeared.
- Block the HTTP server or SSE fan-out loop on any single plugin's I/O.
- Render an `offline` or `degraded` plugin as an empty green queue.
- Require a hosted cloud relay, multi-tenant login, or hardcoded private hostname to start or operate.

### Risks and mitigations

| Risk | Mitigation |
| :--- | :--- |
| **Multi-shell UX drift across Tier 1 and Tier 2 clients** | Keep all business rules, mandate validation, and snapshot reduction in the Core Daemon; shells stay thin view-model renderers over one `/v1/*` contract. |
| **Salvaged Android `:core` coupling to legacy hub DTOs** | Keep `android/`'s proven `OutboxEngine` and SSE `epoch`/`seq`/`resync_required` mechanics while migrating DTOs behind a clean Towerdesk client adapter in Phase 2. |
| **Plugin contract churn before external adopters arrive** | Version the manifest (`contract_version: v1`) and exercise all five core capabilities against mock and first-party plugins before tagging `v1.0`. |

## 7. What done looks like

Phase 1 is complete when an operator can verify all five observable outcomes directly against the running daemon and Tier 1 clients without guessing:

1. **Zero-plugin startup:** Starting the Core Daemon with no plugins configured serves `200 OK` on `GET /v1/health` (reporting `epoch` and `plugins: []`), `GET /v1/snapshot`, and an open `GET /v1/events` SSE stream with `15s` heartbeats.
2. **Mock plugin end-to-end:** Registering a mock [Provider Plugin](../glossary.md#provider-plugin) surfaces items, health transitions (`healthy` → `offline` with `last_observed_at` and `last_error`), and an approval flow in both the Web/PWA and Android clients.
3. **Idempotent approval and conflict safety:** Submitting `POST /v1/approvals` twice with the same `Idempotency-Key` returns `201` then `200` with identical mandate IDs and exactly one plugin dispatch; submitting a conflicting decision with a new key returns `409 Conflict` with the winning mandate.
4. **Lossless SSE resume and resync:** Dropping and reconnecting `GET /v1/events` with `Last-Event-ID` replays missed events in strict `seq` order with zero duplicates; reconnecting with an expired `seq` or stale `epoch` yields `event: resync_required` followed by a clean `GET /v1/snapshot` recovery.
5. **Separable deployment:** Running the daemon in local-only loopback mode requires zero TLS setup, zero cloud accounts, and zero optional plugins.

Sequencing across Phase 1 (Core Daemon, plugin contract, approval provenance), Phase 2 (Web/PWA, Android, native desktop shells), and Phase 3 (first-party plugins and public release) is tracked in [roadmap.md](../roadmap.md).

## 8. Open Questions

1. 💬 **OQ-1: Should the Core Daemon be implemented in Go or Rust?**

   An operator is installing Towerdesk on a Linux workstation and an always-on host, and a contributor is cloning the repository to build the daemon and run its tests. Today, the repository has no backend language locked in (Phase 0 research narrowed the Core Daemon to Go or Rust, and only salvaged Android Kotlin code exists in `android/`). Because every client shell depends on this daemon's wire contract and cross-platform binaries must ship for Linux, macOS, and Windows, this choice sets contributor velocity, binary distribution, and runtime footprint.

   - **A — Go.** Single static binary, fast compile and test loops, standard-library `net/http` + SSE support, trivial cross-compilation, and low contributor barrier. Trade-off: garbage-collected runtime and slightly higher idle memory (~10–25 MB RSS) than Rust.
   - **B — Rust.** Lowest idle memory footprint, zero GC pauses, and strict compile-time safety across state machines. Trade-off: slower compile/iteration loops, steeper contributor onboarding, and more friction wiring cross-platform toolchains and SQLite bindings.

   <!-- vantage: question id=OQ-1 leaning="A (Go) — fastest build/test loop, single static binary, and minimal dependency friction for an I/O-bound HTTP + SSE daemon." -->

   _Leaning:_ A (Go) — fastest build/test loop, single static binary, and minimal dependency friction for an I/O-bound HTTP + SSE daemon.

   **Answer:**
   > _(empty — fill in when decided)_

2. 💬 **OQ-2: How should downstream agents verify an Authoritative Approval's provenance?**

   A human clicks Approve on their phone for a pending agent action. The Core Daemon commits the approval and forwards the [Execution Mandate](../glossary.md#execution-mandate) through the [Provider Plugin](../glossary.md#provider-plugin) so the downstream agent executes without re-asking. Today, no mandate verification format exists. Because verification must work in local-only loopback mode and across remote hosts without forcing operators to manage complex PKI, we need one verification contract.

   - **A — Daemon-signed Ed25519 mandate record.** On first run, the daemon generates a local Ed25519 keypair, signs each canonical JSON mandate, and publishes the public key at a well-known endpoint. Plugins and agents verify signatures offline with zero extra network hops. Trade-off: requires protecting one local private key file (`0600` permissions) and handling key rotation if rotated.
   - **B — Opaque mandate ID verified via daemon HTTP callback.** The daemon persists the mandate and passes an opaque reference; downstream agents call back to the daemon's HTTP API to verify it. Trade-off: zero signing key management, but every verification requires live network reachability and auth to the daemon.

   <!-- vantage: question id=OQ-2 leaning="A (Daemon-signed Ed25519 mandate record) — offline verification across hosts with zero extra crypto setup in local-only mode." -->

   _Leaning:_ A (Daemon-signed Ed25519 mandate record) — offline verification across hosts with zero extra crypto setup in local-only mode.

   **Answer:**
   > _(empty — fill in when decided)_

3. 💬 **OQ-3: How should Provider Plugins communicate with the Core Daemon?**

   An operator installs a third-party or first-party [Provider Plugin](../glossary.md#provider-plugin) to connect their ticket hub, sandbox broker, or spend ledger to Towerdesk, then reloads the daemon. Today, no plugin transport seam exists. Because plugins must be crash-isolated, Apache-2.0 separable, and writable in any language without recompiling Towerdesk, we need one default transport contract for v1.

   - **A — Local subprocess over stdio (NDJSON) or Unix domain socket.** The daemon spawns and supervises each plugin binary as a local OS process (or connects to a local socket), exchanging versioned JSON messages. Zero port conflicts and crash isolation by default; remote tools are reached by a local adapter binary. Trade-off: remote-host plugins require either a local shim or an SSH/network tunnel.
   - **B — HTTP + SSE plugin endpoints (loopback or remote HTTPS).** Plugins run as independent HTTP services registered by URL and bearer token, using the same HTTP + SSE idioms as the daemon. Supports remote-host plugins natively without a local shim. Trade-off: operators must manage separate plugin processes, ports, and per-plugin credentials.

   <!-- vantage: question id=OQ-3 leaning="A (Local subprocess over stdio or Unix domain socket) — zero port management, crash-isolated, and language-agnostic for v1." -->

   _Leaning:_ A (Local subprocess over stdio or Unix domain socket) — zero port management, crash-isolated, and language-agnostic for v1.

   **Answer:**
   > _(empty — fill in when decided)_
