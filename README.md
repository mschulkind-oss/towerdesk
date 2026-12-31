# Towerdesk

A standalone, cross-platform [Operator Cockpit](docs/glossary.md#operator-cockpit) for a single human managing autonomous and interactive coding agents across local workstations and always-on remote hosts.

## Vision

- **Authoritative approvals:** One human click on desktop, web, or phone records an [Authoritative Approval](docs/glossary.md#authoritative-approval) that acts as an [Execution Mandate](docs/glossary.md#execution-mandate) for downstream agents.
- **Native-feeling clients:** Linux, macOS, and Windows desktop apps, a self-hosted Web/PWA, and mobile clients (Android first, keeping iOS portability).
- **Separable by design:** Works cleanly in local-only, web-only, or phone-only modes with zero corporate controls.
- **Generic plugins:** Connects to external tools through capability-named [Provider Plugins](docs/glossary.md#provider-plugin) (inbox & approvals, sandbox/host approvals, foreground sessions, multi-machine spend & quotas, documentation links).

## Documentation

- [Charter](docs/charter.md) — thesis, pillars, state ownership, non-goals, and neighboring tool seams.
- [Operating Principles](docs/operating-principles.md) — adopted engineering principles, local invariants, and trade-off tie-breakers.
- [Roadmap](docs/roadmap.md) — sequenced phases from naming and UI stack research through public release.
- [Glossary](docs/glossary.md) — canonical terms, exclusions, and origins.
- [Naming Brainstorm](docs/brainstorm/naming.md) — thirty candidate names with rationales.

## Status

Phase 0 comparative research on cross-platform native-feeling UI frameworks is complete (see [docs/research/ui-frameworks-native-2026/summary.md](docs/research/ui-frameworks-native-2026/summary.md)): Towerdesk adopts a **Shared-Core Daemon + Phased Native Shells** architecture. Phase 1 core architecture design is underway.

## License

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE).
