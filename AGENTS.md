# Towerdesk — Agent Guide

Docs: [charter](docs/charter.md), [operating principles](docs/operating-principles.md), [roadmap](docs/roadmap.md), [glossary](docs/glossary.md).

See [BRIEF.md](BRIEF.md) for the initial handoff context and [naming brainstorm](docs/brainstorm/naming.md) for naming history.

## Project Structure

- `android/`: Android client (`:core` Kotlin API/outbox client, `:app` Jetpack Compose Material 3 app; salvaged from `flapboard` `e402368`).
- `docs/`: Foundational docs (`charter.md`, `operating-principles.md`, `roadmap.md`, `glossary.md`), `brainstorm/`, and research outputs (`research/`).
- `.github/`: CI workflow and Dependabot config.
- [`Justfile`](./Justfile), [`mise.toml`](./mise.toml), [`yolo-jail.toml`](./yolo-jail.toml): Task runner, toolchain pins, and generic contributor dev environment.

## Load-Bearing Design Rules

- **Authoritative human approval contract:** Once the human clicks Approve on desktop, web, or phone, downstream agents execute to completion without re-asking unless a genuine new blocker or decision appears.
- **Separable by design (zero corporate controls):** Must work cleanly in local-only, web-only, or phone-only modes with generic capability-named plugins rather than hardcoded homelab assumptions.
- **Separate from coordination hubs:** Keep canonical ticket/DAG stores, sandbox runtimes, session multiplexers, and spend ledgers in their upstream tools; mobile UI ownership moves here from upstream history.

## Project-Specific Notes

- Do not lock in the application/UI stack until the comparative UI frameworks research finishes ([`docs/roadmap.md`](./docs/roadmap.md) Phase 0).
- Keep public-facing docs ([`README.md`](./README.md), `docs/*.md`, `docs/brainstorm/*.md`) free of private hostnames and internal tracker IDs.
- Keep `AGENTS.md` as the single instruction file (no `CLAUDE.md`).
