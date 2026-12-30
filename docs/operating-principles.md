---
title: "Operating Principles"
date: 2026-12-30
status: draft
tags: [principles, governance]
summary: "Adopted general engineering principles, local invariants, and trade-off tie-breakers."
vantage:
  status-chip: true
---

# Operating Principles

This document records the general engineering principles adopted for this repository and the project-specific invariants that settle local trade-offs. See the [charter](charter.md) for scope and the [glossary](glossary.md) for defined terms.

## Adopted General Principles

| Principle | One-Sentence Rule | Sharp Test |
| :--- | :--- | :--- |
| `principle-zero` | When a rule is repeatedly violated, the fix is never "remember next time" — it is a structural change that makes the violation impossible, or visible at the moment it happens. | *Does this fix remove a decision someone has to remember, or does it add one?* |
| `definitions-survive-substitution` | A defined term must survive substitution: replace it with its definition and the text still means the same thing. A concept must survive deletion: remove it and something named breaks. | *Can this term be swapped for its definition and still read as the same claim — and can this concept be removed and break something you can name?* |
| `gate-placement` | Put confirmation and scope gates only where authority changes hands; delete theatre and guard the real boundary. | *Could the actor reaching this gate already perform the guarded action by another trivial path?* |
| `authority-not-approval` | Classify operations as mechanical, delegated, or owner-only; ask real questions rather than "please run X"; no actor judges its own work. | *If this request goes to the owner, does the owner contribute judgment or information — or only keystrokes?* |
| `extension-point-design` | Design public extension seams when building the first instance so external authors do not invent permanent workarounds. | *Who pays if the seam is missing: us (a local refactor), or an external author we have never met (a workaround we inherit forever)?* |
| `truthful-observable-state` | State and audits report what happened. Missing data is not zero, and a check that did not run is not a pass. | *Can every number or badge on this surface be traced back to a specific recorded event — and does a gap in the record show up as a gap, rather than as a good result?* |
| `human-operable-automation` | Automation uses the same supported interfaces a human does. There is no agent-only side channel. | *Delete the agent. Can a human still perform this exact operation, and inspect the result, through a documented interface?* |
| `happy-path-principle` | Never dead-end a user: every failure, refusal, empty state, and success names the concrete next step. | *Can the user act on this message right now, without doing any research, and reach what they originally asked for?* |

## Project-Specific Invariants & Trade-Off Tie-Breakers

1. **Approve once, execute to completion.** Clicking Approve in the cockpit records non-forgeable human provenance and serves as an [Execution Mandate](glossary.md#execution-mandate). Agents must not add redundant confirmation prompts after a recorded [Authoritative Approval](glossary.md#authoritative-approval).
   - **Enforced by:** Approval contract schema and integration tests (planned in Phase 1).
2. **Native feel beats lowest-common-denominator parity.** When a single cross-platform UI abstraction compromises native scrolling, windowing, keyboard shortcuts, notifications, or accessibility, prefer native platform shells over a shared core.
   - **Enforced by:** Comparative UI framework research and architecture review (Phase 0–1).
3. **Separable by default, zero corporate controls.** Every mode of [Separable Deployment](glossary.md#separable-deployment) (local-only, web-only, phone-only) must operate with zero mandatory cloud relays, multi-tenant auth, or policy enforcement.
   - **Enforced by:** Deployment-mode configuration tests (planned in Phase 1).
4. **Capability-named plugin seams from instance one.** Every [Provider Plugin](glossary.md#provider-plugin) declares capabilities (approvals, sessions, spend, docs), never hardcoded host or tool names.
   - **Enforced by:** Plugin manifest schema validation (planned in Phase 1).
5. **Disconnected providers stay visibly disconnected.** Unreachable hosts or stale provider feeds render as disconnected or stale with a last-observed timestamp, never as empty green queues.
   - **Enforced by:** Provider health-state contract tests (planned in Phase 1).
