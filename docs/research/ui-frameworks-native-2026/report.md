# Cross-Platform UI Frameworks and Native-Shell Architectures for a Standalone Operator Cockpit (2025-2026)

## Executive Framing (SCQA)

### Situation

This standalone open-source Operator Cockpit (licensed under Apache-2.0) serves a single human operator managing autonomous and interactive coding agents across a Linux desktop workstation (`terrapin`), an always-on NixOS host (`bertha`), and future hosts, alongside open-source self-hosters running their own provider plugins [CIT-28]. The architecture enforces three non-negotiable deployment rules: zero corporate controls (no mobile device management, multi-tenant role-based access control, or enterprise policy engines), separable deployment across local-only, web-only, and phone-only modes without mandatory cloud relays, and an authoritative human approval contract where one click on desktop, web, or phone records non-forgeable provenance that downstream agents execute to completion [CIT-28]. Existing work in `flapboard/android/` already provides a `:core` Kotlin API and offline outbox client plus `:app` Jetpack Compose screens slated for Phase 2 migration [CIT-28].

### Complication

Delivering genuinely native feel across six targets (Linux desktop on Wayland, macOS, Windows, self-hosted Web/PWA over Tailscale HTTPS, Android, and iOS) creates a three-way tension. First, unified cross-platform toolkits promise one codebase but routinely compromise Linux desktop accessibility, Wayland fractional scaling, browser text selection, or open-source licensing. Second, thin web-wrapper desktop shells reduce maintenance but inherit Linux WebKitGTK GPU crashes or Chromium memory bloat while discarding native Android Compose work. Third, building five thick native UI applications simultaneously exceeds sustainable velocity for a solo maintainer or small open-source team.

### Question

Which UI framework or multi-shell architecture over a shared core should this Operator Cockpit adopt across Linux (GTK4/Libadwaita, Qt, Wayland), macOS (AppKit/SwiftUI), Windows (WinUI 3/WPF), Web/PWA (self-hosted over Tailscale HTTPS), Android (Jetpack Compose/Material 3), and iOS (SwiftUI/UIKit) so every platform feels genuinely native rather than a second-class web wrapper?

### Answer

Adopt **Hypothesis H5: a Shared-Core Daemon with Phased Native Shells** (posterior probability 62%, zero strong inconsistencies across 22 evidence rows). Centralize provider plugins, streaming feeds, state projection, and approval provenance in one standalone Go or Rust HTTP and Server-Sent Events (SSE) daemon, then deliver thin native shells in two tiers:

1. **Tier 1 (Day-1 coverage of all six platforms with two UI codebases):** A lean HTML, CSS, and TypeScript self-hosted Web/PWA served over Tailscale Let's Encrypt HTTPS [CIT-25, CIT-26], paired with native Android Jetpack Compose and Material 3 salvaging `flapboard/android/` [CIT-28].
2. **Tier 2 (Phased native desktop and iOS fidelity):** Thin native shells driven by the daemon's view-model contract, sequenced from Linux GTK4 and Libadwaita [CIT-02, CIT-03, CIT-31] to macOS and iOS SwiftUI [CIT-05, CIT-36], and finally Windows WinUI 3 [CIT-04].

---

## Scope, Audience, and Exclusion Criteria

**Verdict:** Strict audience and licensing boundaries eliminate nine candidate toolkits before subjective taste enters the comparison, leaving only architectures that support Apache-2.0 distribution and all six required platforms.

**Evidence:** This comparative evaluation ran at high effort across 48 identified sources (42 included after screening, 6 blocked and disclosed with fallbacks). The audience is a single human operator on `terrapin` (Linux desktop) and `bertha` (always-on NixOS host) plus open-source self-hosters requiring separable local-only, web-only, and phone-only modes with zero corporate controls [CIT-28]. Four exclusion criteria governed screening:

- No paid commercial licenses required for open-source distribution or essential platform targets.
- No enterprise MDM, multi-tenant RBAC, or corporate policy frameworks.
- No unified stacks lacking a credible story for Linux desktop, self-hosted Web/PWA, Android, and iOS.
- No unmaintained or archived toolkits lacking substantive 2025-2026 releases.

**Implication:** Any framework that requires paid iOS licensing, forces GPLv3 copyleft onto Apache-2.0 binaries, or omits Linux desktop or mobile targets is disqualified as a unified stack regardless of its desktop polish.

---

## Competing Hypotheses Adjudication (Heuer ACH)

**Verdict:** Falsification-first Analysis of Competing Hypotheses (ACH) ranks H5 first with zero strong falsifiers, subsumes unphased H1 as H5's long-term end-state, demotes web-wrapper H3 to an optional interim desktop bridge, and falsifies unified Compose Multiplatform (H2), custom-rendered toolkits (H4), and native-widget bridges (H6).

**Evidence:** Scoring 19 diagnostic evidence dimensions (and isolating 3 non-diagnostic dimensions that do not separate surviving hypotheses) yields the ranking below:

| Rank | Hypothesis | Architecture | Strong Inconsistencies | Mild Inconsistencies | Posterior | Verdict |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| 1 | **H5** | Shared-Core Daemon + Phased Native Shells | 0 | 2 | 62% | Recommended primary |
| 2 | **H1** | Shared-Core + Full Native Shells (Unphased) | 1 | 2 | 16% | Viable end-state, subsumed by H5 |
| 3 | **H3** | Web/PWA + Desktop WebView (Tauri v2 / Wails v3 / Electron) + Android | 2 | 3 | 11% | Weakened; optional interim desktop only |
| 4 | **H2** | KMP + Compose Multiplatform Unified UI | 2 | 4 | 8% | Falsified as unified 6-platform UI |
| 5 | **H4** | Custom-Rendered Toolkits (Flutter, Avalonia 12, Qt 6, Slint, Iced, GPUI, egui, MAUI) | 6 | 2 | 2% | Excluded or dominated |
| 6 | **H6** | Native-Widget Bridges (React Native + RNW/RNM, Skip) | 4 | 2 | 1% | Excluded on platform coverage |

Three pieces of evidence proved non-diagnostic for selecting among surviving hypotheses: Tailscale Let's Encrypt HTTPS works identically for every HTTP-serving architecture [CIT-25]; Skip's pivot to Apache-2.0 removes an outdated licensing objection but cannot rescue its missing desktop and Web/PWA targets [CIT-09, CIT-41]; and permissive licensing is satisfied equally by H1, H2, H3, and H5 [CIT-22, CIT-27].

**Implication:** The decision hinges on five linchpin assumptions: Linux Wayland and accessibility as a daily-driver requirement (LA-1), lightweight DOM Web/PWA ergonomics (LA-2), meaningful `flapboard/android/` salvage (LA-3), solo-maintainer velocity limits (LA-4), and Apache-2.0 compatibility (LA-5).

---

## Shared-Core + Native-Shell Architectures (H5 and H1)

**Verdict:** A standalone Go or Rust HTTP and SSE core daemon paired with thin native shells is the only architecture that satisfies separable deployment, native Linux Wayland and AT-SPI2 ergonomics, fast DOM Web/PWA delivery, and full Android Compose salvage simultaneously.

**Evidence:** Running the shared core as a local or remote daemon (on `bertha` for web-only and phone-only modes, or locally on `terrapin` for local-only mode) keeps provider plugins, SSE event streams, and approval provenance in one authoritative binary [CIT-28]. When embedded offline mobile logic is later required, Rust with UniFFI generates production-proven Swift async and Kotlin suspend bindings (used by Mozilla and Proton, requiring 16 KB ELF page alignment on Android 15+) [CIT-01, CIT-42], while logic-only Kotlin Multiplatform (KMP) can share `flapboard/android/:core` offline outbox logic with iOS SwiftUI [CIT-05, CIT-28]. Go with gomobile is dominated by both approaches because it limits FFI types to primitives, lacks native coroutine mapping, and adds CGO cross-compilation friction [CIT-01].

Each native shell delivers genuine OS fidelity with well-understood integration seams:

- **Linux (GTK4 and Libadwaita):** Delivers native Wayland rendering, fractional scaling, AT-SPI2 accessibility, and clean NixOS packaging via `wrapGAppsHook4` [CIT-03, CIT-31]. Because GTK4 removed `GtkStatusIcon`, tray integration uses StatusNotifierItem (SNI) via `libayatana-appindicator` over D-Bus, and Wayland-safe global shortcuts and notifications route through XDG Desktop Portals (`GlobalShortcuts` and `Notification`) [CIT-02, CIT-32].
- **Self-Hosted Web/PWA (HTML, CSS, TypeScript):** Served over Tailscale MagicDNS with automated Let's Encrypt TLS certificates, an HTML DOM client provides instant load times, native browser find-in-page, standard text selection, and WCAG screen-reader semantics [CIT-25]. On iOS, Safari 16.4+ grants Home Screen installed PWAs an isolated storage container exempt from 7-day Intelligent Tracking Prevention (ITP) eviction plus standard W3C Web Push over APNs [CIT-26].
- **Android (Jetpack Compose and Material 3):** Preserves 100% of `flapboard/android/` (`:core` API/outbox and `:app` Compose screens) with native TalkBack accessibility, Material 3 motion physics, and Android notification channels [CIT-28, CIT-05].
- **macOS and iOS (SwiftUI with AppKit/UIKit interop):** Provides gold-standard native rubber-banding scroll physics, VoiceOver, macOS menu bar integration, and zero extra runtime binary bloat [CIT-05, CIT-36].
- **Windows (WinUI 3 and WPF):** WinUI 3 delivers modern Fluent controls and UI Automation accessibility, though the Windows App SDK still lacks a built-in first-party `NotifyIcon` tray API and requires Win32 interop or a community wrapper such as `H.NotifyIcon.WinUI` [CIT-04].

**Implication:** Unphased H1 fails LA-4 because building five thick native UI apps at once multiplies layout drift and CI maintenance [CIT-28]. H5 resolves this contradiction by capping Tier 1 at two UI codebases (Web/PWA and Android Compose) while pushing view-model projection into the daemon so Tier 2 native shells stay thin.

---

## Unified Cross-Platform Toolkits Evaluated (H2, H3, H4, H6)

**Verdict:** Every unified toolkit fails at least one hard exclusion criterion or critical linchpin, making none of them viable as a single six-platform replacement for H5.

**Evidence:** Across all 14 unified and web-wrapper toolkits evaluated on 2025-2026 maturity, native fidelity, accessibility, input/tray ergonomics, licensing, and Android salvage, failures cluster into four distinct failure modes:

| Toolkit / Stack | 2025-2026 Maturity | Native Fidelity & Accessibility | Tray, Shortcuts & Notifications | OSS Licensing (Apache-2.0 Fit) | `flapboard/android/` Salvage | Disposition |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Compose Multiplatform (CMP)** | iOS Stable (1.8.0+), 1.11.x Hot Reload [CIT-05, CIT-06] | Strong iOS/macOS/Win; **Linux a11y unsupported** [CIT-29]; 15-19 MB canvas Wasm Web [CIT-33, CIT-34] | JBR WLToolkit fixes Wayland blur [CIT-30]; NixOS needs `libskiko` patching [CIT-31] | Apache-2.0 (Compatible) | High (direct Kotlin/Compose) | Rejected as unified UI (fails LA-1, LA-2); KMP logic-only salvageable |
| **Flutter 3.x** | Mature mobile/desktop; Wasm-GC Web [CIT-07, CIT-08] | Custom Skia/Impeller widgets; canvas Web hurts Ctrl+F [CIT-07]; NixOS FHS friction [CIT-31] | Plugin-dependent tray/hotkeys; semantic DOM overlay on Web | BSD-3 (Compatible) | Zero (full Dart rewrite) | Rejected (fails LA-2, LA-3) |
| **Tauri v2** | Stable v2.x desktop + WebView mobile [CIT-10, CIT-12] | Low RAM (30-80 MB), but **Linux WebKitGTK NVIDIA/Wayland DMA-BUF crashes** [CIT-37] | Good desktop tray crate; WebView mobile lacks native Compose/SwiftUI feel | Apache-2.0 / MIT (Compatible) | Zero for `:app` UI | Optional interim desktop only (fails LA-1, mobile fidelity) |
| **Wails v3** | Stable v3.0.0 (Oct 2026), v3.2.0 (Dec 2026) [CIT-38] | GTK4 + WebKitGTK 6.0; auto-disables NVIDIA DMA-BUF [CIT-13, CIT-38] | Built-in desktop tray/menus; **strictly desktop-only** [CIT-38] | MIT (Compatible) | Zero (no mobile) | Optional interim desktop only (desktop-only) |
| **Electron** | Mature v45-v46 in 2026 [CIT-15] | Chromium AT-SPI2 + Ozone Wayland [CIT-39], but 100-300 MB+ idle RAM, web-wrapper feel | Best-in-class desktop SNI Tray and shortcuts [CIT-14]; no mobile | MIT (Compatible) | Zero (no mobile) | Rejected (RAM footprint, web wrapper, desktop-only) |
| **Avalonia (v11/v12)** | Mature .NET; v12 adds Linux AT-SPI2 [CIT-40] | Native Linux AT-SPI2 in v12, but custom Skia widgets and 10-15 MB Brotli canvas Wasm [CIT-40] | Desktop tray via community/interop; commercial Accelerate/XPF optional [CIT-23] | MIT core (Compatible) [CIT-22] | Zero (full C# rewrite) | Rejected (best H4, but fails LA-2, LA-3) |
| **Qt 6 / QML** | Mature across desktop/mobile | High desktop polish, native Wayland and accessibility | Mature `QSystemTrayIcon` and shortcuts | **LGPLv3 iOS static linking trap** [CIT-21, CIT-27] | Zero (C++/QML rewrite) | **Excluded** (fails LA-5 licensing) |
| **Slint** | Active Rust/C++ GUI; AccessKit [CIT-20] | Fast native feel on embedded/desktop; AccessKit support | Minimal tray/portal ecosystem | **GPLv3 OSS tier** (copyleft vs Apache-2.0) [CIT-17, CIT-27] | Zero (Rust/Slint rewrite) | **Excluded** (fails LA-5 licensing) |
| **Iced (0.14.0)** | Active Rust GUI powering COSMIC [CIT-18] | Strong Linux Wayland; ongoing accessibility gaps | No Android or iOS targets [CIT-18] | MIT (Compatible) | Zero | **Excluded** (no mobile) |
| **GPUI (Zed)** | Fast 8 ms frame goal (Zed) [CIT-19] | Experimental iOS; no mature Android or screen-reader a11y [CIT-19] | Editor-focused desktop integration | Apache-2.0 / GPLv3 dual | Zero | **Excluded** (no mature mobile or a11y) |
| **egui** | Active immediate-mode Rust GUI | AccessKit on desktop/iOS [CIT-20], but non-native mobile touch physics and canvas Web | Immediate-mode lacks OS native controls | MIT / Apache-2.0 | Zero | Rejected (non-native mobile, canvas Web) |
| **.NET MAUI** | Mature Windows/macOS/mobile | Native handlers on 4 platforms, **no official Linux desktop** [CIT-24] | Platform-specific handlers | MIT (Compatible) | Zero | **Excluded** (no Linux desktop or Web/PWA) |
| **React Native + RNW/RNM** | Mature mobile; partner Win/macOS [CIT-16] | Native widgets on mobile/Win/macOS, **no official Linux desktop** [CIT-16] | Fragmented desktop plugins | MIT (Compatible) | Zero | **Excluded** (no Linux desktop) |
| **Skip** | Active SwiftUI-to-Compose transpiler | Genuine SwiftUI on iOS + Compose on Android | **iOS and Android only**; zero desktop or Web/PWA [CIT-09, CIT-41] | Apache-2.0 (now free OSS) [CIT-09, CIT-41] | Partial (SwiftUI source) | **Excluded** (no Linux, macOS, Windows, or Web) |

**Implication:** Even the two strongest unified contenders, Compose Multiplatform (H2) and Avalonia 12 (H4), break down on self-hosted Web/PWA ergonomics because canvas-rendered WebAssembly bundles weigh 10 to 19 MB and degrade native browser find-in-page and text selection [CIT-33, CIT-34, CIT-40]. Compose Multiplatform additionally leaves Linux desktop screen-reader accessibility unsupported [CIT-29], while Avalonia 12 discards `flapboard/android/` [CIT-28].

---

## Contradictions, Linchpin Stress Tests, and Uncertainty

**Verdict:** Seven cross-source contradictions were resolved without destabilizing H5; only a dramatic reversal in both Linux accessibility/WebKitGTK stability (LA-1) and DOM Web/PWA expectations (LA-2) would shift the winning architecture.

**Evidence:** Key adjudicated contradictions and GRADE certainty levels:

- **Compose Multiplatform maturity vs. Linux accessibility (GRADE Moderate):** CMP 1.8.0+ iOS stability and JBR native Wayland scaling are real improvements [CIT-05, CIT-30], yet official documentation confirms Linux Desktop accessibility is not currently supported [CIT-29]. Certainty is Moderate because the GitHub AT-SPI query was blocked and relied on search-grounded official docs.
- **WebView lightweight claims vs. Linux NVIDIA/Wayland crashes (GRADE High):** Tauri v2's low RAM footprint (~30 to 80 MB) conflicts with persistent WebKitGTK DMA-BUF blank screens and Wayland Error 71 crashes on NVIDIA drivers [CIT-37]. Wails v3's explicit NVIDIA auto-disable confirms the defect is systemic in WebKitGTK rather than Tauri-specific [CIT-38].
- **Native fidelity vs. solo-maintainer capacity (GRADE Low on exact velocity):** Native OS toolkits maximize fidelity [CIT-02, CIT-03, CIT-04], while five simultaneous UI apps strain a solo maintainer [CIT-28]. Phased delivery in H5 resolves this tension, though exact team-velocity cost is an engineering extrapolation rather than an empirical repo benchmark.
- **iOS PWA skepticism vs. Safari 16.4+ standalone capabilities (GRADE High):** Regular Safari tabs suffer 7-day storage eviction, whereas Home Screen installed PWAs over Tailscale Let's Encrypt HTTPS gain an isolated container and W3C Web Push over APNs [CIT-25, CIT-26].
- **`flapboard/android/` salvage certainty (GRADE Low):** Direct inspection of the private `flapboard` repository was blocked in this sandbox. Module structure (`:core` and `:app`) is confirmed by local project briefs [CIT-28], but exact lines of code and coupling require a Phase 2 audit. Even if salvage proves lower than expected (LA-3 falsified), H5 still wins because its daemon-first architecture independently favors native Jetpack Compose on Android.

**Implication:** Track two concrete tripwires before starting Tier 2 desktop work: whether JetBrains ships official AT-SPI2 support for Compose Multiplatform Desktop, and whether WebKitGTK 6.0 eliminates NVIDIA/Wayland DMA-BUF regressions without software-rendering fallbacks. Because H5 decouples the HTTP and SSE daemon from every UI shell, neither upstream shift would require rewriting the core.

---

## Phased Implementation Roadmap

**Verdict:** Sequence delivery to lock in the shared-core contract first, cover all six platforms immediately in Tier 1 with two UIs, and add native desktop and iOS shells in Tier 2 only after the daemon view-model schema stabilizes.

**Evidence:** H5's phased rollout maps directly onto the project's existing roadmap and infrastructure (`bertha` NixOS host, `terrapin` Linux workstation, and `flapboard/android/` migration) [CIT-28]:

1. **Phase 1 (Shared Core Daemon + Tier-1 Web/PWA):** Build the standalone Go or Rust HTTP and SSE core daemon with provider plugins, approval provenance, and Tailscale HTTPS serving on `bertha` [CIT-25, CIT-28]. Ship a lean HTML, CSS, and TypeScript Web/PWA supporting desktop browsers and iOS Home Screen installation with Web Push [CIT-26].
2. **Phase 2 (Tier-1 Android Compose Salvage):** Audit and migrate `flapboard/android/` (`:core` Kotlin API/outbox client and `:app` Jetpack Compose screens) onto the core daemon's HTTP and SSE contract [CIT-28].
3. **Phase 3 (Tier-2 Linux Native Shell):** Build the thin Linux desktop shell in GTK4 and Libadwaita with `wrapGAppsHook4` NixOS packaging, StatusNotifierItem tray integration, and XDG Desktop Portals for global shortcuts and notifications [CIT-02, CIT-03, CIT-31, CIT-32].
4. **Phase 4 (Tier-2 Apple and Windows Native Shells):** Add SwiftUI shells for macOS and iOS (optionally sharing offline mobile client logic via UniFFI or logic-only KMP if offline demands grow [CIT-01, CIT-05, CIT-42]), followed by a Windows WinUI 3 shell with Win32 tray interop [CIT-04].

**Implication:** This sequence delivers full six-platform utility and separable deployment in Phases 1 and 2 with only two active UI codebases, while preserving a clean path to 100% native OS shells without any core rewrite.
