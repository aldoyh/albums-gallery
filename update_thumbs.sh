#!/usr/bin/env bash
set -euo pipefail

echo "update_thumbs.sh is deprecated. Running ./update.sh ..."
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/update.sh" "$@"
