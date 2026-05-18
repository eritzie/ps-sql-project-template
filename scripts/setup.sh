#!/usr/bin/env bash
# Run once after cloning on macOS/Linux to set hook permissions:
#   bash scripts/setup.sh
set -euo pipefail

chmod +x .claude/hooks/*.sh
echo "Hook permissions set."
echo "Hooks ready:"
ls -la .claude/hooks/*.sh
