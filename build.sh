#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=${1:-"$here/../build/cmake-guest"}
export ZIG_GLOBAL_CACHE_DIR="${ZIG_GLOBAL_CACHE_DIR:-$out/cache}"
cmake -S "$here/upstream" -B "$out" -G Ninja \
 -DCMAKE_PROJECT_INCLUDE="$here/uv.cmake" -DCMAKE_TOOLCHAIN_FILE="$here/guest.cmake" -DCMAKE_BUILD_TYPE=MinSizeRel \
 -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DCMAKE_EXE_LINKER_FLAGS="-static -pie" -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_DATA_DIR=/share/cmake \
 -DBUILD_TESTING=OFF -DBUILD_CursesDialog=OFF -DCMAKE_USE_OPENSSL=OFF \
 -DCMAKE_DISABLE_FIND_PACKAGE_Libidn2=ON -DCMAKE_USE_SYSTEM_LIBRARIES=OFF -DCMAKE_USE_GIT_VERSION=OFF
cmake --build "$out" --target cmake -j "${JOBS:-6}"
python3 "$here/stage.py" "$out"
