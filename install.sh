#!/bin/sh
# CMC ARM miner installer (Primo ARM Miner v1.1.1)
#
# Android/Termux:
#   curl -fsSL https://raw.githubusercontent.com/seangritthy/cmc-miner/main/install.sh | sh
#
# Debian/Ubuntu ARM64 (including proot):
#   curl -fsSL https://raw.githubusercontent.com/seangritthy/cmc-miner/main/install.sh -o install.sh
#   sh install.sh
#
# To use a fork or mirror:
#   CMC_MINER_BASE_URL=https://raw.githubusercontent.com/<you>/cmc-miner/main/bin \
#     sh install.sh
set -eu

BASE="${CMC_MINER_BASE_URL:-https://raw.githubusercontent.com/seangritthy/cmc-miner/main/bin}"
ASSET=""
DATADIR=""
BINDIR="${CMC_MINER_BIN_DIR:-}"

is_termux=0
case "${PREFIX:-}" in
  *com.termux*) is_termux=1 ;;
esac
if [ -n "${TERMUX_VERSION:-}" ]; then is_termux=1; fi

arch="$(uname -m)"
case "$arch" in
  aarch64|arm64) ;;
  *) echo "Error: this miner is ARM64 only (found $arch)." >&2; exit 1 ;;
esac

if [ "$is_termux" = "1" ]; then
  ASSET="primo-arm-miner-1.1.1-android-arm64.tar.gz"
  DATADIR="${HOME}/.cmc-miner"
  BINDIR="${BINDIR:-${PREFIX}/bin}"
  if command -v pkg >/dev/null 2>&1; then
    pkg install -y libcurl jansson >/dev/null 2>&1 || true
  fi
else
  ASSET="primo-arm-miner-1.1.1-linux-arm64.tar.gz"
  DATADIR="${HOME}/.local/share/cmc-miner"
  BINDIR="${BINDIR:-${HOME}/.local/bin}"
fi

tmp="$(mktemp -d 2>/dev/null || mktemp -d -t cmcminer)"
trap 'rm -rf "$tmp"' EXIT INT TERM

echo "Downloading $ASSET ..."
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$BASE/$ASSET" -o "$tmp/$ASSET"
  curl -fsSL "$BASE/SHA256SUMS" -o "$tmp/SHA256SUMS"
elif command -v wget >/dev/null 2>&1; then
  wget -q "$BASE/$ASSET" -O "$tmp/$ASSET"
  wget -q "$BASE/SHA256SUMS" -O "$tmp/SHA256SUMS"
else
  echo "Error: curl or wget is required." >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  expected="$(grep " $ASSET\$" "$tmp/SHA256SUMS" | awk '{print $1}')"
  [ -n "$expected" ] || { echo "Error: $ASSET not listed in SHA256SUMS." >&2; exit 1; }
  actual="$(sha256sum "$tmp/$ASSET" | awk '{print $1}')"
  if [ "$expected" != "$actual" ]; then
    echo "Error: SHA256 mismatch for $ASSET" >&2
    echo " expected $expected" >&2
    echo " actual   $actual" >&2
    exit 1
  fi
  echo "SHA256 verified."
else
  echo "Warning: sha256sum not found; skipping checksum verification." >&2
fi

mkdir -p "$DATADIR" "$BINDIR"
mkdir -p "$tmp/extract"
tar -xzf "$tmp/$ASSET" -C "$tmp/extract"

bin="$(find "$tmp/extract" -type f -name 'primo-arm-miner' | head -n 1)"
if [ -z "$bin" ]; then
  echo "Error: primo-arm-miner not found in $ASSET." >&2
  exit 1
fi
# Some archives have a top-level directory, others keep the binary at the
# root. Install the directory that actually contains the binary.
root="$(dirname "$bin")"
cp -a "$root/." "$DATADIR/"
bin="$DATADIR/primo-arm-miner"
chmod +x "$bin"

wrapper="$BINDIR/primo-arm-miner"
if [ "$is_termux" = "1" ]; then
  cat > "$wrapper" <<EOF
#!/bin/sh
export LD_LIBRARY_PATH="$DATADIR:${PREFIX}/lib\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
exec "$bin" "\$@"
EOF
else
  cat > "$wrapper" <<EOF
#!/bin/sh
export LD_LIBRARY_PATH="$DATADIR\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
exec "$bin" "\$@"
EOF
fi
chmod +x "$wrapper"

echo
echo "Installed: $wrapper"
echo "Pool:      stratum+tcp://pool.cmoneycoin.com:3333"
echo "Algorithm: verus (VerusHash 2.2)"
echo
echo "Start mining (replace the address with your CMC R... address):"
echo "  primo-arm-miner -a verus -o stratum+tcp://pool.cmoneycoin.com:3333 \\"
echo "    -u YOUR_CMC_ADDRESS.phone -p x"
echo
if [ "$is_termux" != "1" ]; then
  case ":${PATH}:" in
    *":$BINDIR:"*) ;;
    *) echo "Add $BINDIR to PATH or run $wrapper directly." ;;
  esac
fi
