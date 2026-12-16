#!/usr/bin/env bash
# Start the CMC ARM miner against the CMC pool.
# Usage: ./start-mining.sh YOUR_CMC_ADDRESS [worker-name]
set -euo pipefail

ADDRESS="${1:-${CMC_ADDRESS:-}}"
WORKER="${2:-phone}"

if [ -z "$ADDRESS" ]; then
  echo "Usage: $0 YOUR_CMC_ADDRESS [worker-name]" >&2
  echo "Example: $0 RYourAddressHere phone" >&2
  exit 1
fi

case "$ADDRESS" in
  R*) ;;
  *) echo "Error: the worker login must start with an R... CMC address." >&2; exit 1 ;;
esac

exec primo-arm-miner -a verus \
  -o stratum+tcp://pool.cmoneycoin.com:3333 \
  -u "${ADDRESS}.${WORKER}" \
  -p x
