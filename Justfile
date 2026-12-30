default:
    @just --list

setup:
    @echo "No language toolchain locked yet (Phase 0 UI framework research in progress)."

format:
    @echo "No language formatter configured yet."

lint: docs-check

lint-ci: docs-check

test:
    @echo "No code test suite configured yet (docs-only bootstrap)."

android-check:
    cd android && ./gradlew :core:test :app:testDebugUnitTest :app:lintDebug :app:assembleDebug

docs-check:
    #!/usr/bin/env bash
    set -euo pipefail
    if command -v vantage-check >/dev/null 2>&1; then
        vantage-check docs/ README.md AGENTS.md
    elif command -v uvx >/dev/null 2>&1; then
        uvx vantage-check docs/ README.md AGENTS.md
    else
        echo "vantage-check and uvx not found — skipping markdown render check." >&2
    fi

check: format lint test

check-ci: lint-ci test

done: check-ci
    git status --short

last-release:
    @git tag -l 'v*' --sort=-v:refname | head -n 1
