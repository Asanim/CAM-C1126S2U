cmake_minimum_required(VERSION 3.4.1)

project(rknn_yolov5_demo_linux)

set(CMAKE_SYSTEM_NAME Linux)

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -s -O3")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -std=c++17 -s -O3")

if(CMAKE_C_COMPILER MATCHES "aarch64")
  set(LIB_ARCH lib64)
else()
  set(LIB_ARCH lib)
endif()

# Enable CTest
include(CTest)
enable_testing()


# Include core build configuration
include(${CMAKE_SOURCE_DIR}/src/CMakeLists.txt)

# Include packaging configuration
include(${CMAKE_SOURCE_DIR}/scripts/cmake/cpack.cmake)
