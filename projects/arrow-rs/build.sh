#!/bin/bash -eu
# Copyright 2026 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
################################################################################

set -eox pipefail

# Build every cargo-fuzz workspace under arrow-rs (parquet/fuzz, arrow-ipc/fuzz, ...)
# A "fuzz workspace" is any directory named `fuzz` whose parent has a Cargo.toml
# (so it sits next to a crate root). Skip .git so refs/heads/fuzz/* don't match.
FUZZ_CRATE_DIRS=()
while IFS= read -r -d '' fuzz_dir; do
  crate_dir=$(dirname "$fuzz_dir")
  if [ -f "$crate_dir/Cargo.toml" ] && [ -f "$fuzz_dir/Cargo.toml" ]; then
    FUZZ_CRATE_DIRS+=("$(readlink -f "$crate_dir")")
  fi
done < <(find . -path ./.git -prune -o -type d -name fuzz -print0)

for CRATE_DIR in "${FUZZ_CRATE_DIRS[@]}"; do
  echo "Building fuzz targets under: $CRATE_DIR"
  pushd "$CRATE_DIR" > /dev/null
  cargo +nightly fuzz build -O --debug-assertions

  CRATE_NAME=$(basename "$CRATE_DIR")
  RELEASE_DIR="$CRATE_DIR/fuzz/target/x86_64-unknown-linux-gnu/release"

  for f in fuzz/fuzz_targets/*.rs; do
    [ -e "$f" ] || continue
    TARGET_NAME=$(basename "${f%.*}")
    OUT_NAME="${CRATE_NAME}_${TARGET_NAME}"
    cp "$RELEASE_DIR/$TARGET_NAME" "$OUT/$OUT_NAME"

    # Per-target dictionary, if shipped alongside the harness.
    DICT="$CRATE_DIR/fuzz/fuzz_targets/${TARGET_NAME}.dict"
    if [ -f "$DICT" ]; then
      cp "$DICT" "$OUT/${OUT_NAME}.dict"
    fi

    # Per-target seed corpus, built from apache/arrow-testing where applicable.
    SEED_BUILDER="$CRATE_DIR/fuzz/fuzz_targets/${TARGET_NAME}_seed_corpus.sh"
    if [ -f "$SEED_BUILDER" ]; then
      "$SEED_BUILDER" "$SRC/arrow-testing" "$OUT/${OUT_NAME}_seed_corpus.zip"
    fi
  done
  popd > /dev/null
done
