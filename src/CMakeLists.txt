# rga
set(RGA_DIR ${CMAKE_SOURCE_DIR}/3rdparty/rga)
include_directories(${RGA_DIR}/include)
include_directories(${CMAKE_SOURCE_DIR}/include)
include_directories(${CMAKE_SOURCE_DIR}/src)

# rknn api
set(RKNN_API_PATH ${CMAKE_SOURCE_DIR}/rknpu/rknn/rknn_api/librknn_api)
include_directories(${RKNN_API_PATH}/include)
set(RKNN_API_LIB ${RKNN_API_PATH}/${LIB_ARCH}/librknn_api.so)

#stb
include_directories(${CMAKE_SOURCE_DIR}/3rdparty/)
include_directories(${CMAKE_SOURCE_DIR}/include/)

set(CMAKE_INSTALL_RPATH "lib")

# Add the toolchain library directory to the linker search paths
link_directories(
    /tools/toolchains/gcc-linaro-6.3.1-2017.05-x86_64_arm-linux-gnueabihf/arm-linux-gnueabihf/
    # /tools/toolchains/gcc-linaro-6.3.1-2017.05-x86_64_arm-linux-gnueabihf/arm-linux-gnueabihf/libc/lib/
)

add_executable(rknn_yolov5_demo
    src/rga_func.c
    src/postprocess.cc
    src/main.cc
    src/utils.cc
    src/inference_handler.cc
    src/inference_handler_mobilenet.cc
    src/inference_handler_yolov5.cc
    src/inference_pipeline.cc
    src/camera_handler.cc
)

target_link_libraries(rknn_yolov5_demo
    ${RKNN_API_LIB}
    dl
    m
    pthread
    stdc++
    # ${CMAKE_SOURCE_DIR}/lib/libm.so
    # ${CMAKE_SOURCE_DIR}/lib/libpthread.so
    # ${CMAKE_SOURCE_DIR}/lib/libstdc++.so
    ${CMAKE_SOURCE_DIR}/lib/libopencv_core.so
    ${CMAKE_SOURCE_DIR}/lib/libopencv_highgui.so
    ${CMAKE_SOURCE_DIR}/lib/libopencv_imgcodecs.so
    ${CMAKE_SOURCE_DIR}/lib/libopencv_imgproc.so
    ${CMAKE_SOURCE_DIR}/lib/libopencv_videoio.so
    # ${CMAKE_SOURCE_DIR}/lib/libopencv_video.so
    # ${CMAKE_SOURCE_DIR}/lib/libavdevice.a
    # ${CMAKE_SOURCE_DIR}/lib/libavfilter.a
    # ${CMAKE_SOURCE_DIR}/lib/libavformat.a
    # ${CMAKE_SOURCE_DIR}/lib/libavutil.a
    # ${CMAKE_SOURCE_DIR}/lib/libcurl.so
    # ${CMAKE_SOURCE_DIR}/lib/libcurl.so.4
    # ${CMAKE_SOURCE_DIR}/lib/libcurl.so.4.8.0
    # ${CMAKE_SOURCE_DIR}/lib/libavcodec.a
)

# Add test to ensure executable runs
# Copy and make the test script executable
configure_file(
    ${CMAKE_SOURCE_DIR}/scripts/run_test.sh
    ${CMAKE_BINARY_DIR}/scripts/run_test.sh
    @ONLY
)
execute_process(COMMAND chmod +x ${CMAKE_BINARY_DIR}/scripts/run_test.sh)

# Use the script to run the test with proper environment
add_test(NAME rknn_yolov5_test
    COMMAND ${CMAKE_BINARY_DIR}/scripts/run_test.sh $<TARGET_FILE:rknn_yolov5_demo> --help)
# Set a reasonable timeout for the test (30 seconds)
set_tests_properties(rknn_yolov5_test PROPERTIES TIMEOUT 30)

# install target and libraries
set(CMAKE_INSTALL_PREFIX ${CMAKE_SOURCE_DIR}/install/rknn_yolov5_demo)
install(TARGETS rknn_yolov5_demo DESTINATION ./)
install(DIRECTORY model DESTINATION ./)
install(PROGRAMS ${RKNN_API_LIB} DESTINATION lib)
