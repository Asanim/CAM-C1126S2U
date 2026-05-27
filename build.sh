#!/bin/bash

set -euo pipefail

# for rk1808 aarch64
# GCC_COMPILER=${RK1808_TOOL_CHAIN}/bin/aarch64-linux-gnu

# for rk1806 armhf
# GCC_COMPILER=~/opts/gcc-linaro-6.3.1-2017.05-x86_64_arm-linux-gnueabihf/bin/arm-linux-gnueabihf

# GCC_COMPILER=/tools/toolchains/gcc-linaro-6.3.1-2017.05-x86_64_arm-linux-gnueabihf/bin/arm-linux-gnueabihf
GCC_COMPILER=${GCC_COMPILER:-/tools/toolchain/gcc-sigmastar-9.1.0-2020.07-x86_64_arm-linux-gnueabihf/bin/arm-linux-gnueabihf}

# for rv1109/rv1126 armhf
# GCC_COMPILER=${RV1109_TOOL_CHAIN}/bin/arm-linux-gnueabihf

ROOT_PWD=$(cd "$(dirname "$0")" && pwd)

# build rockx
BUILD_DIR=${ROOT_PWD}/build

# if [[ ! -d "${BUILD_DIR}" ]]; then
#   mkdir -p ${BUILD_DIR}
# fi

rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

export GCC_COMPILER_PREFIX="${GCC_COMPILER}"

if [ -f "${ROOT_PWD}/CMakePresets.json" ]; then
    cmake --preset rv1126-cross-release
    cmake --build --preset rv1126-cross-release -j"${BUILD_JOBS:-4}"
    DESTDIR="${ROOT_PWD}/install" cmake --install "${ROOT_PWD}/build/rv1126-release"
    cpack --config "${ROOT_PWD}/build/rv1126-release/CPackConfig.cmake"
else
    cmake -S "${ROOT_PWD}" -B "${BUILD_DIR}" \
        -DCMAKE_C_COMPILER="${GCC_COMPILER}-gcc" \
        -DCMAKE_CXX_COMPILER="${GCC_COMPILER}-g++" \
        -DCAM_ENABLE_LEGACY_PREBUILT_DEPS=ON \
        -DCAM_ENABLE_EXTERNALPROJECT_DEPS=ON \
        -DCAM_INSTALL_PREFIX=/userdata/cam

    cmake --build "${BUILD_DIR}" -j"${BUILD_JOBS:-4}"
    DESTDIR="${ROOT_PWD}/install" cmake --install "${BUILD_DIR}"
    cmake --build "${BUILD_DIR}" --target package
fi
cd -

# cp run_rk180x.sh install/rknn_yolov5_demo/
# cp run_rv1109_rv1126.sh install/rknn_yolov5_demo/
