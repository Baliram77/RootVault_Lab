#!/usr/bin/env bash
# Compile Yul and Huff Vault contracts to bytecode for deployment and tests.
# Requires: solc (native), huffc
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/out"
mkdir -p "$OUT"

echo "Compiling Yul Vault..."
if ! command -v solc &>/dev/null; then
  echo "Error: solc not found. Install from https://github.com/ethereum/solidity/releases"
  exit 1
fi
# solc outputs "Binary representation:" then hex on next line
HEX=$(solc --strict-assembly --bin "$ROOT/src/yul/Vault.yul" 2>/dev/null | grep -A1 "Binary representation:" | tail -1 | tr -d '[:space:]')
if [ -z "$HEX" ]; then
  echo "Error: Yul compilation produced no bytecode"
  exit 1
fi
# Write hex for Foundry; write raw for deploy scripts and tests
echo "$HEX" > "$OUT/vault_yul.hex"
echo "$HEX" | xxd -r -p > "$OUT/vault_yul.bin" 2>/dev/null || true

echo "Compiling Huff Vault..."
HUFFC=""
for candidate in "$ROOT/.huff-bin/huff" "$ROOT/.huff-bin/huffc" "$HOME/.huff/bin/huffc" "huffc"; do
  [ -z "$candidate" ] && continue
  cmd="$candidate"
  [ "$candidate" = "huffc" ] && ! command -v huffc &>/dev/null && continue
  [ "$candidate" != "huffc" ] && [ ! -x "$candidate" ] 2>/dev/null && continue
  out=$("$cmd" "$ROOT/src/huff/Vault.huff" --bytecode 2>/dev/null)
  if [ -n "$out" ] && echo "$out" | grep -qE '^[0-9a-fA-F]+$'; then
    HUFFC="$cmd"
    break
  fi
done
if [ -n "$HUFFC" ]; then
  # Use runtime bytecode so jump targets match (no extra prefix in deployed code)
  HEX_RT=$("$HUFFC" "$ROOT/src/huff/Vault.huff" --bin-runtime 2>/dev/null | tail -1 | tr -d '[:space:]')
  if [ -n "$HEX_RT" ]; then
    echo "$HEX_RT" > "$OUT/vault_huff.hex"
    RT_LEN=$((${#HEX_RT} / 2))
    # Build creation code: copy runtime from offset to mem 0, return it (so deployed = pure runtime)
    python3 -c "
rt = bytes.fromhex(\"$(echo "$HEX_RT" | tr -d '\n')\")
n = len(rt)
off = 12 if n < 256 else 14
if n < 256:
    hdr = bytes([0x60, n, 0x60, 0, 0x60, off, 0x39, 0x60, n, 0x60, 0, 0xf3])
else:
    hdr = bytes([0x61, n >> 8, n & 0xff, 0x60, 0, 0x60, off, 0x39, 0x61, n >> 8, n & 0xff, 0x60, 0, 0xf3])
open(\"$OUT/vault_huff.bin\", 'wb').write(hdr + rt)
"
  else
    echo "Warning: Huff compiler produced no bytecode; skipping Huff artifacts"
  fi
else
  echo "Warning: Huff language compiler not found (ignore if you only need Yul)."
  echo "  Install: curl -L get.huff.sh | bash && huffup  (or use .huff-bin from nightly release)"
  echo "Skipping Huff. Yul artifacts are in $OUT"
fi

echo "Done. Bytecode in $OUT (vault_yul.*, vault_huff.* if huffc available)"
