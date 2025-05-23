# Packaging configuration

# Define tarball package name
set(ARCHIVE_NAME "rknn_yolov5.tar.gz")

# Add custom target to create a tar archive of the executable and dependencies
add_custom_target(package_tar
    DEPENDS rknn_yolov5_demo
    COMMENT "Creating tar archive of executable and dependencies: ${ARCHIVE_NAME}"
    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_BINARY_DIR}/package_temp
    COMMAND ${CMAKE_COMMAND} -E copy $<TARGET_FILE:rknn_yolov5_demo> ${CMAKE_BINARY_DIR}/package_temp/
    COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/model ${CMAKE_BINARY_DIR}/package_temp/model
    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_BINARY_DIR}/package_temp/lib
    COMMAND ${CMAKE_COMMAND} -E copy ${RKNN_API_LIB} ${CMAKE_BINARY_DIR}/package_temp/lib/
    COMMAND ${CMAKE_COMMAND} -E copy ${CMAKE_SOURCE_DIR}/lib/libopencv_*.so ${CMAKE_BINARY_DIR}/package_temp/lib/
    COMMAND tar -czf ${CMAKE_BINARY_DIR}/${ARCHIVE_NAME} -C ${CMAKE_BINARY_DIR}/package_temp .
    COMMAND ${CMAKE_COMMAND} -E echo "Archive created at ${CMAKE_BINARY_DIR}/${ARCHIVE_NAME}"
)

# You can use 'make package_tar' to build the tar package
message(STATUS "Packaging configuration loaded. Use 'make package_tar' to create the tar archive.")
