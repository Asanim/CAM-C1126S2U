#!/bin/bash

set -euo pipefail

echo "ensure you have the device connected to the host machine and is available through the adb port"

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# build and run the original application
install_inference_example() {
    echo "Installing inference example"
    adb push $SCRIPT_PATH/../rknpu/drivers/linux-armhf-puma/* /
    adb push $SCRIPT_PATH/../rknpu/drivers/npu_ko/galcore_puma.ko /lib/modules/galcore.ko

    GCC_COMPILER=/tools/toolchains/gcc-linaro-6.3.1-2017.05-x86_64_arm-linux-gnueabihf/bin/arm-linux-gnueabihf
    RV1109_TOOL_CHAIN=/tools/toolchains/gcc-linaro-6.3.1-2017.05-x86_64_arm-linux-gnueabihf

    cd $SCRIPT_PATH/../rknpu/rknn/rknn_api/examples/rknn_yolov5_demo/
    ./build.sh
    adb push $SCRIPT_PATH/../rknpu/rknn/rknn_api/examples/rknn_yolov5_demo/install/rknn_yolov5_demo /userdata/
}

install_inference() {
    "$SCRIPT_PATH/../build.sh"

    echo "Preparing /userdata/cam deployment paths"
    adb shell "mkdir -p /userdata/cam/bin /userdata/cam/lib /userdata/cam/doc /userdata/cam/model"

    if [ -d "$SCRIPT_PATH/../install/userdata/cam" ]; then
        adb push "$SCRIPT_PATH/../install/userdata/cam/." /userdata/cam/
    fi

    if [ -d "$SCRIPT_PATH/../model" ]; then
        adb push "$SCRIPT_PATH/../model/." /userdata/cam/model/
    fi

    if [ -d "$SCRIPT_PATH/../models" ]; then
        adb push "$SCRIPT_PATH/../models/." /userdata/cam/model/
    fi

    adb push "$SCRIPT_PATH/../scripts/target/start.sh" /oem/

    if [ -f "/tools/toolchain/gcc-sigmastar-9.1.0-2020.07-x86_64_arm-linux-gnueabihf/arm-linux-gnueabihf/lib/libstdc++.so.6" ]; then
      adb push /tools/toolchain/gcc-sigmastar-9.1.0-2020.07-x86_64_arm-linux-gnueabihf/arm-linux-gnueabihf/lib/libstdc++.so.6 /userdata/cam/lib/
    fi
}

install_greengrass() {
    adb push $SCRIPT_PATH/target/start.sh /tmp/
    adb push $SCRIPT_PATH/target/install-aws-greengrass.sh /tmp/
    # adb push $SCRIPT_PATH/target/download/azul-zulu-java11-jdk.tar.gz /tmp/
    # adb push $SCRIPT_PATH/target/download/greengrass-nucleus-latest.zip /tmp/

    # Run install-aws-greengrass.sh on the device to install
    adb shell "chmod +x /tmp/install-aws-greengrass.sh && /tmp/install-aws-greengrass.sh"
}

install_inference
