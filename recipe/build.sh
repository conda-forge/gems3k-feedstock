#!/bin/bash

set -eu

# 1. The modified Optima (source folder optima-src), static, into a folder of this package.
OPT_SUB=lib/gems3k-optima
cmake -S optima-src -B build-optima \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX="$PREFIX/$OPT_SUB" \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DCMAKE_PREFIX_PATH="$PREFIX" \
      -DBUILD_SHARED_LIBS=OFF \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
      -DOPTIMA_BUILD_PYTHON=OFF \
      -DOPTIMA_BUILD_DEMOS=OFF \
      -DOPTIMA_BUILD_DOCS=OFF \
      -DOPTIMA_BUILD_BENCH=OFF
cmake --build build-optima -j${CPU_COUNT}
cmake --install build-optima

# 2. GEMS3K with that Optima; GEMS3KConfig.cmake then finds it for programs that use GEMS3K.
mkdir -p build
cd build
cmake -DPYTHON_EXECUTABLE:FILEPATH="$PYTHON" \
      -DSOLMOD4RKT_PYTHON_INSTALL_PREFIX="$PREFIX" \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX="$PREFIX" \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DCMAKE_PREFIX_PATH="$PREFIX/$OPT_SUB;$PREFIX" \
      -DOptima_DIR="$PREFIX/$OPT_SUB/lib/cmake/Optima" \
      -DGEMS3K_OPTIMA_SUBDIR="$OPT_SUB" \
      -DUSE_OPTIMA_SOLVER=ON \
      ..
make -j${CPU_COUNT}
make install
