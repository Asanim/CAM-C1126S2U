cmake_minimum_required(VERSION 3.4.1)

project(rknn_yolov5_demo_linux)

# Include core build configuration
include(${CMAKE_SOURCE_DIR}/src/cmake/CMakeLists.txt)

# Include packaging configuration
include(${CMAKE_SOURCE_DIR}/scripts/cmake/cpack.cmake)
