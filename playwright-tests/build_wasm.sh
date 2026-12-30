#!/usr/bin/env bash
#
# Builds the euclid wasm from the ./hyperswitch checkout (the tag start_hyperswitch.sh
# checked out), checks that it loads, and copies it into <out-dir>.
#
#   ./playwright-tests/build_wasm.sh dist/hyperswitch/wasm

set -euo pipefail

OUT_DIR="${1:?usage: build_wasm.sh <out-dir>}"
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

# Apple clang has no wasm32 backend; use Homebrew LLVM for the C deps (ring).
if [ "$(uname)" = "Darwin" ]; then
  LLVM="$(brew --prefix llvm)"
  CLANG_MAJOR="$("$LLVM/bin/clang" -dumpversion | cut -d. -f1)"
  export CC_wasm32_unknown_unknown="$LLVM/bin/clang"
  export AR_wasm32_unknown_unknown="$LLVM/bin/llvm-ar"
  export CFLAGS_wasm32_unknown_unknown="-I$LLVM/lib/clang/$CLANG_MAJOR/include"
fi

wasm-pack build --target web --out-dir "$BUILD_DIR" --out-name euclid \
  hyperswitch/crates/euclid_wasm -- --features dummy_connector,v1

# shellcheck disable=SC2016
node --input-type=module -e '
  import fs from "fs";
  const dir = process.argv[1];
  const wasm = await import(`${dir}/euclid.js`);
  wasm.initSync({ module: fs.readFileSync(`${dir}/euclid_bg.wasm`) });
  if (!wasm.getAllConnectors()?.length || !wasm.getConnectorConfig("stripe")) {
    throw new Error("built euclid wasm returned no connector data");
  }
' "$BUILD_DIR"

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR"/*.br "$OUT_DIR"/*.gz
cp "$BUILD_DIR"/euclid* "$OUT_DIR"/
echo "euclid wasm from hyperswitch $(git -C hyperswitch describe --tags --always) -> $OUT_DIR"
