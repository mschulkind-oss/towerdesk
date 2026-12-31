# Executive Summary: Cross-Platform UI Architecture for the Operator Cockpit

## Bottom-Line Verdict

Adopt a **Shared-Core Daemon with Phased Native Shells (Hypothesis H5, posterior probability 62%, zero strong falsifiers)** instead of a unified cross-platform UI toolkit. Run one authoritative Go or Rust core daemon exposing an HTTP and Server-Sent Events (SSE) API, then ship native shells in two tiers:

- **Tier 1 (Immediate, 2 UI codebases covering all 6 targets):** A lean HTML, CSS, and TypeScript self-hosted Web/PWA over Tailscale HTTPS (covering the always-on `bertha` NixOS host, interim desktop use, and iOS Home Screen Web Push) paired with native Android Jetpack Compose and Material 3 (preserving 100% of `flapboard/android/` `:core` and `:app` salvage).
- **Tier 2 (Phased native fidelity):** Add thin native shells over the stabilized daemon contract, starting with Linux GTK4 and Libadwaita on Wayland (for the `terrapin` workstation), followed by macOS and iOS SwiftUI, and Windows WinUI 3.

No unified toolkit satisfies all six targets without violating a hard exclusion rule or linchpin assumption. Every unified candidate fails on Linux accessibility, canvas-based Web/PWA ergonomics, Apache-2.0 licensing, platform coverage, or Android salvage.

## Top Surprises

1. **Compose Multiplatform Desktop lacks Linux accessibility:** Although iOS reached Stable in version 1.8.0 and the JetBrains Runtime native Wayland backend fixes fractional scaling, official Kotlin Multiplatform documentation marks Linux Desktop accessibility as not currently supported [CIT-05, CIT-29, CIT-30].
2. **iOS Home Screen PWAs bridge Tier 1 without a native app:** Pairing Tailscale Let's Encrypt HTTPS with Safari 16.4+ Home Screen installation unlocks W3C Web Push over Apple Push Notification service and exempts the app from 7-day storage eviction [CIT-25, CIT-26].
3. **WebKitGTK Linux crashes hit both Tauri v2 and Wails v3:** NVIDIA and Wayland DMA-BUF blank-screen and protocol Error 71 regressions are systemic to WebKitGTK, confirmed by Wails v3 adding automatic NVIDIA detection to disable DMA-BUF [CIT-37, CIT-38].
4. **Skip pivoted to Apache-2.0, but remains excluded:** Skip removed paid commercial subscriptions and now ships under Apache-2.0, yet it targets iOS and Android only [CIT-09, CIT-41].
5. **Avalonia 12 leads custom-rendered toolkits on desktop:** Avalonia 12 added native Linux AT-SPI2 under an MIT core license, yet its 10 to 15 MB canvas WebAssembly payload and zero Android Compose salvage keep it behind H5 [CIT-22, CIT-40].

## Confidence and Blocked Gaps

Overall decision certainty is **High** for platform exclusions, Apache-2.0 licensing (Qt 6 iOS static linking, Slint GPLv3), and WebKitGTK fragility, and **Moderate** for Compose Multiplatform Linux accessibility (verified via official documentation search grounding after a blocked GitHub query). Six of 48 identified sources were blocked (42 included); most notably, the private `flapboard` repository was inaccessible in this sandbox, downgrading `flapboard/android/` salvage coupling certainty to **GRADE Low** pending a Phase 2 code audit [CIT-28].

## Navigation

- Full analysis, SCQA narrative, and comparison matrices: [report.md](./report.md)
- Machine-readable architectural verdict and claim graph: [agent-brief.json](./agent-brief.json)
- PRISMA accounting, 42 citations, excerpt anchors, and 6 blocked sources: [evidence-manifest.json](./evidence-manifest.json)
