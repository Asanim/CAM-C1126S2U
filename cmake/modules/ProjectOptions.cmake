include_guard(GLOBAL)

set(CMAKE_SYSTEM_NAME Linux)

option(CAM_ENABLE_STRIP "Strip symbols in release-like builds" ON)
option(CAM_ENABLE_LEGACY_PREBUILT_DEPS "Allow legacy checked-in prebuilt dependencies" ON)
option(CAM_ENABLE_EXTERNALPROJECT_DEPS "Enable ExternalProject dependency orchestration" ON)
option(CAM_ENABLE_PACKAGING "Enable CPack package generation" ON)
set(CAM_OPENCV_PROVIDER "LEGACY" CACHE STRING "OpenCV provider: LEGACY, SYSTEM, EXTERNAL")
set_property(CACHE CAM_OPENCV_PROVIDER PROPERTY STRINGS LEGACY SYSTEM EXTERNAL)

set(CAM_INSTALL_PREFIX "/userdata/cam" CACHE PATH "Install prefix on target device")
set(CAM_INSTALL_BINDIR "bin" CACHE STRING "Binary install subdir")
set(CAM_INSTALL_LIBDIR "lib" CACHE STRING "Library install subdir")
set(CAM_INSTALL_DOCDIR "doc" CACHE STRING "Documentation install subdir")
set(CAM_INSTALL_MODELDIR "model" CACHE STRING "Model install subdir")

if(CAM_ENABLE_STRIP)
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -s -O3")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -s -O3")
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_INSTALL_PREFIX "${CAM_INSTALL_PREFIX}" CACHE PATH "Install prefix" FORCE)

if(CMAKE_C_COMPILER MATCHES "aarch64")
    set(CAM_LIB_ARCH "lib64")
else()
    set(CAM_LIB_ARCH "lib")
endif()

set(CAM_PROJECT_INCLUDE_DIRS "" CACHE INTERNAL "Aggregated include dirs")
