# Justfile for kommando — Kubernetes automation on AWS
# https://github.com/casey/just

# Show available recipes
default:
    @just --list

# One-shot: verify/install prerequisites, sync the vendored reference, and sync the Python env
setup: ensure-kubectl ensure-aws sync-vendor
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Syncing Python environment (uv sync)..."
    uv sync
    echo "✓ Setup complete."

# Ensure kubectl is available (installs via Homebrew if missing)
ensure-kubectl:
    #!/usr/bin/env bash
    set -euo pipefail
    if command -v kubectl >/dev/null 2>&1; then
        echo "✓ kubectl present ($(command -v kubectl))"
    else
        echo "kubectl not found; installing..."
        if command -v brew >/dev/null 2>&1; then
            brew install kubectl
            echo "✓ kubectl installed."
        else
            echo "Homebrew not found. Install kubectl manually:" >&2
            echo "  https://kubernetes.io/docs/tasks/tools/" >&2
            exit 1
        fi
    fi

# Ensure the latest AWS CLI v2 is installed (Homebrew if managed there, else AWS's official macOS installer)
ensure-aws:
    #!/usr/bin/env bash
    set -euo pipefail
    if command -v brew >/dev/null 2>&1 && brew list awscli >/dev/null 2>&1; then
        echo "Upgrading AWS CLI via Homebrew..."
        brew upgrade awscli || true
    else
        echo "Installing/upgrading AWS CLI v2 via AWS's official macOS installer (may prompt for sudo)..."
        tmp="$(mktemp -d)"
        trap 'rm -rf "$tmp"' EXIT
        curl -fsSL "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "$tmp/AWSCLIV2.pkg"
        sudo installer -pkg "$tmp/AWSCLIV2.pkg" -target /
    fi
    echo "✓ AWS CLI: $(aws --version)"

# Initialize/sync the vendored platform-infrastructure reference to its pinned commit
sync-vendor:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Syncing vendored reference (submodule)..."
    git submodule update --init --recursive vendor/platform-infrastructure
    echo "✓ Vendored reference synced to pinned commit."

# Bump the vendored reference to the latest upstream commit (records a new pin to commit)
update-vendor:
    #!/usr/bin/env bash
    set -euo pipefail
    git submodule update --remote vendor/platform-infrastructure
    echo "✓ Vendored reference updated. Commit the change in 'vendor/platform-infrastructure' to record the new pin."

# Lint with ruff (add 'fix' to auto-fix: just lint fix)
lint fix="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ "{{fix}}" = "fix" ]; then
        uv run ruff check --fix .
        uv run ruff format .
    else
        uv run ruff check .
        uv run ruff format --check .
    fi

# Auto-format with ruff
format:
    uv run ruff format .

# Run the test suite (extra args pass through: just test -k hello)
test *args:
    uv run pytest {{args}}

# Lint and test — the pre-commit gate
check: lint test

# Run the CLI (e.g. just run hello --name eks)
run *args:
    uv run kommando {{args}}
