#!/bin/bash

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/../../" && pwd )"

# Determine architecture for lib path
if [[ $(uname -m) == "aarch64" ]]; then
  LIB_ARCH="lib64"
else
  LIB_ARCH="lib"
fi

# Set up library paths relative to the project root
export LD_LIBRARY_PATH="$PROJECT_ROOT/install/rknn_yolov5_demo/lib:$PROJECT_ROOT/rknpu/drivers/linux-armhf/usr/lib/:$PROJECT_ROOT/rknpu/rknn/rknn_api/librknn_api/$LIB_ARCH:$PROJECT_ROOT/lib:$LD_LIBRARY_PATH"

echo $LD_LIBRARY_PATH

# Execute the command passed to this script
$@
