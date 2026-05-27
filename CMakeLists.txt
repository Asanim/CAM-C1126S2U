cmake_minimum_required(VERSION 3.17)

project(cam_c1126s2u VERSION 0.1.0 LANGUAGES C CXX)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/cmake/modules")

include(ProjectOptions)
include(Dependencies)

include(CTest)
enable_testing()

add_subdirectory(src)

include(Packaging)
