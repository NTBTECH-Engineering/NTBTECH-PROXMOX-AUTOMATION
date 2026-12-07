#!/bin/bash
set -euo pipefail

export PATH="/usr/local/bin:$PATH"

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

FAILED=0

echo "========================================"
echo "NTBTECH DEVSECOPS SECURITY ENFORCEMENT"
echo "========================================"

echo "Execution host: $(hostname)"
echo "Execution account: $(whoami)"

echo "===== SECURITY TOOL VERSIONS ====="

checkov --version
gitleaks version
trivy --config="" --version

echo "===== GITLEAKS SECRET SCAN ====="

if gitleaks git \
    --redact=100 \
    --exit-code 1 \
    --log-opts="--all" \
    .; then

    echo "GITLEAKS: PASSED"

else

    echo "GITLEAKS: FAILED"
    FAILED=1

fi

echo "===== CHECKOV TERRAFORM SCAN ====="

if checkov \
    --directory terraform \
    --framework terraform \
    --compact \
    --output cli; then

    echo "CHECKOV: PASSED"

else

    echo "CHECKOV: FAILED"
    FAILED=1

fi

echo "===== TRIVY SECURITY SCAN ====="

if trivy --config="" filesystem \
    --scanners vuln,misconfig \
    --severity HIGH,CRITICAL \
    --skip-dirs .git \
    --skip-dirs .terraform \
    --exit-code 1 \
    --timeout 15m \
    .; then

    echo "TRIVY: PASSED"

else

    echo "TRIVY: FAILED"
    FAILED=1

fi

echo "========================================"

if [ "$FAILED" -ne 0 ]; then

    echo "NTBTECH SECURITY GATE: FAILED"
    echo "SECURITY REVIEW REQUIRED"
    exit 1

fi

echo "NTBTECH SECURITY GATE: PASSED"
echo "========================================"
