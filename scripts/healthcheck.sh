#!/usr/bin/env bash
set -euo pipefail

pgrep -f "enshrouded_server" >/dev/null 2>&1
