#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "===== EXECUTION SERVER ====="
hostname -f
whoami

echo "===== PYTHON AUTOMATION ====="

python3 - <<'PYTHON'
import json
import socket
import platform

result = {
    "hostname": socket.gethostname(),
    "python": platform.python_version(),
    "status": "successful"
}

print(json.dumps(result, indent=2))
PYTHON

echo "===== POWERSHELL AUTOMATION ====="

pwsh -NoLogo -NoProfile -NonInteractive -Command '
    $ErrorActionPreference = "Stop"

    [PSCustomObject]@{
        Hostname = [System.Net.Dns]::GetHostName()
        PowerShell = $PSVersionTable.PSVersion.ToString()
        Status = "Successful"
    } | ConvertTo-Json
'

echo "===== PACKER VALIDATION ====="

packer validate packer/validation/

echo "===== PACKER EXECUTION ====="

packer build packer/validation/

echo "===== ALL AUTOMATION TESTS PASSED ====="
