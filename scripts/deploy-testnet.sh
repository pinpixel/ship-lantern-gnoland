#!/bin/sh
# Ship Lantern — deploy to the Gno.land Onyx testnet (chain onyx-1).
# Run this yourself after funding a fresh testnet key from the faucet.
# No secrets live in this script: the key stays in your local gnokey keybase.
set -eu

# 1) Fill these in.
KEY_NAME="${KEY_NAME:-shiplantern}"            # gnokey key name (create: gnokey add shiplantern)
DEPLOYER_ADDR="${DEPLOYER_ADDR:-}"             # your g1... testnet address (gnokey list)
REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
CHAIN_ID="${CHAIN_ID:-onyx-1}"

if [ -z "$DEPLOYER_ADDR" ]; then
  echo "Set DEPLOYER_ADDR to your funded testnet address first." >&2
  echo "  gnokey add $KEY_NAME        # create a fresh testnet-only key" >&2
  echo "  gnokey list                  # copy the g1... address" >&2
  echo "  Fund it at https://faucet.gno.land (hCaptcha, human step)" >&2
  exit 1
fi

PKG_PATH="gno.land/r/${DEPLOYER_ADDR}/shiplantern"
REALM_DIR="$(dirname "$0")/../realm/shiplantern"
cd "$REALM_DIR"

# 2) The module path in gnomod.toml must match the deploy path.
cp gnomod.toml gnomod.toml.bak
printf 'module = "%s"\ngno = "0.9"\n' "$PKG_PATH" > gnomod.toml
echo "Module path set to $PKG_PATH (backup: gnomod.toml.bak)"

# 3) Tests must be green before deploying — a public realm path cannot
#    be redeployed, so never deploy red code.
gno test ./...

# 4) Simulate first to measure gas, then deploy with the suggested
#    gas-wanted (+ a small buffer). Fee denom is ugnot, not gnot.
echo "Simulating..."
gnokey maketx addpkg \
  -pkgpath "$PKG_PATH" \
  -pkgdir . \
  -gas-fee 5000ugnot \
  -gas-wanted 20000000 \
  -simulate only \
  -chainid "$CHAIN_ID" \
  -remote "$REMOTE" \
  "$KEY_NAME"

echo
echo "If the simulation succeeded, re-run without -simulate only and with"
echo "the suggested gas-wanted. Example:"
echo "  gnokey maketx addpkg -pkgpath \"$PKG_PATH\" -pkgdir . \\"
echo "    -gas-fee 5000ugnot -gas-wanted <suggested> \\"
echo "    -chainid $CHAIN_ID -remote $REMOTE $KEY_NAME"
echo
echo "After deploy, your board is live at:"
echo "  https://onyx.testnets.gno.land/r/${DEPLOYER_ADDR}/shiplantern"
echo
echo "Seed it (owner = deployer key):"
echo "  gnokey maketx call -pkgpath \"$PKG_PATH\" -func RegisterProject \\"
echo "    -args \"Ship Lantern\" -args \"$PKG_PATH\" -args \"tool\" \\"
echo "    -args \"Public proof-of-shipping board for Gno.land builders.\" \\"
echo "    -gas-fee 5000ugnot -gas-wanted 5000000 -chainid $CHAIN_ID -remote $REMOTE $KEY_NAME"
echo "  gnokey maketx call -pkgpath \"$PKG_PATH\" -func LogShip \\"
echo "    -args 1 -args \"v1.0 live on Onyx testnet\" -args \"$PKG_PATH\" \\"
echo "    -gas-fee 5000ugnot -gas-wanted 5000000 -chainid $CHAIN_ID -remote $REMOTE $KEY_NAME"
