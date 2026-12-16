#!/usr/bin/env bash
set -euo pipefail

SDK_DIR="${1:?SDK_DIR is required}"
SHIM_DIR="${2:?SHIM_DIR is required}"

TC_BIN="${SDK_DIR}/staging_dir/toolchain-x86_64_gcc-14.3.0_musl/bin"
CC_BIN="${TC_BIN}/x86_64-openwrt-linux-musl-gcc"
CXX_BIN="${TC_BIN}/x86_64-openwrt-linux-musl-g++"
AR_BIN="${TC_BIN}/x86_64-openwrt-linux-musl-ar"
LD_BIN="${TC_BIN}/x86_64-openwrt-linux-musl-ld"

for bin in "$CC_BIN" "$CXX_BIN" "$AR_BIN" "$LD_BIN"; do
  echo "Checking toolchain binary: $bin"
  test -x "$bin"
done

mkdir -p "$SHIM_DIR"

create_wrapper() {
  local wrapper_name="$1"
  local target_bin="$2"
  local out_file="${SHIM_DIR}/${wrapper_name}"
  printf '#!/usr/bin/env bash\nexec "%s" "$@"\n' "$target_bin" > "$out_file"
  chmod +x "$out_file"
}

create_wrapper "x86_64-linux-musl-gcc" "$CC_BIN"
create_wrapper "x86_64-linux-musl-g++" "$CXX_BIN"
create_wrapper "x86_64-linux-musl-ar" "$AR_BIN"
create_wrapper "x86_64-linux-musl-ld" "$LD_BIN"
create_wrapper "gcc" "$CC_BIN"
create_wrapper "g++" "$CXX_BIN"

echo "SHIM_DIR=${SHIM_DIR}"
echo "TC_BIN=${TC_BIN}"
