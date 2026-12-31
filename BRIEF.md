# Towerdesk — Handoff Brief

Staged from Backplane (`2026-12-28`).

## Core Decision

- **Separate new repository/project** — do **not** fold this into Flapboard's core (confirmed in `FLAPBOARD-63-rfc-human-agentic-dashboard-flapboard-vs-separate-app`).
- **Migrate `flapboard/android/` out of Flapboard** into this repository (or share its `:core` client contract as a consumed dependency/package) so mobile UI ownership lives cleanly in one place.

## Product Vision

One calm, cross-platform **Operator Cockpit** for a single human operator managing autonomous and interactive coding agents across multiple machines (`terrapin` desktop + always-on `bertha` SFF host + future hosts).

### Target Platforms
1. **Desktop (native):** Linux and macOS first, then Windows (e.g., Tauri shell over shared web UI).
2. **Web app / PWA:** Self-hosted over Tailscale HTTPS on `bertha` (works standalone without installing a native client).
3. **Mobile:** Android first (inheriting/migrating `flapboard/android/`), and eventually iOS (keep architecture portable even without an iOS test device yet).

### Separable by Design (Zero Corporate Controls)
- Must remain fully operable in **local-only**, **web-only**, or **phone-only** configurations.
- Generic plugin architecture so anyone can plug in their own providers without hardcoding one homelab stack.
- No corporate policy enforcement or multi-tenant enterprise controls.

## Authoritative Human Approval Contract (Load-Bearing)

This dashboard is the **authoritative human-approval surface** that agents trust:

- Uses Flapboard's evolving trust/provenance model (non-forgeable human actor/token provenance distinct from agent actors).
- **Firm execution mandate:** Once the human clicks **Approve** in the dashboard (desktop, web, or phone), downstream agents must **not** re-ask *"would you actually like me to do this?"* — they must treat the approval as settled authorization and execute to completion (stopping only on a genuine new blocker or decision).

## Core Plugins (v1 Set)

| Plugin | Upstream Provider | Notes |
| :--- | :--- | :--- |
| **Inbox & Approvals** | **Flapboard** (`/v1/tickets`, `/v1/events` SSE, `Needs You` human requests, `/outbox`) | First-class consumer; Flapboard stays focused on Markdown-canonical coordination and DAGs. |
| **Jails & Host Approvals** | **`yolo-jail`** (`yolo approve --watch --json`, `on_request` hooks, `yolo approve r-<id>`) | See `YOLO-JAIL-175-remote-approval-hook-for-phone-and-web-dashboard` for non-TTY JSON output and launch-time config-gate gaps. |
| **Foreground Agent Sessions** | **`herder`** (or equivalent `tmux`/`mosh` session registry) | Click directly into live foreground sessions (keeping normal subscriptions, introspection, and standard tools intact). |
| **Multi-Machine Spend & Quotas** | **`tokenbadger`** | See `TOKENBADGER-49-multi-machine-collection-for-bertha-and-terrapin` for unified `bertha` + `terrapin` ledger and single-writer quota polling. |
| **Documentation Links** | **Vantage** (self-hosted across projects) | Quick links into project docs, roadmaps, and reviews. |

## Related Tickets to Link on Bootstrap

- `FLAPBOARD-63-rfc-human-agentic-dashboard-flapboard-vs-separate-app`
- `YOLO-JAIL-175-remote-approval-hook-for-phone-and-web-dashboard`
- `TOKENBADGER-49-multi-machine-collection-for-bertha-and-terrapin`
- `HOMELAB-11-enable-always-on-remote-agent-compute-on-bertha`
