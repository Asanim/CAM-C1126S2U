include_guard(GLOBAL)
include(ExternalProject)

add_library(cam::rknn INTERFACE IMPORTED GLOBAL)
add_library(cam::opencv INTERFACE IMPORTED GLOBAL)

set(CAM_RKNN_API_PATH "${CMAKE_SOURCE_DIR}/rknpu/rknn/rknn_api/librknn_api" CACHE PATH "Path to RKNN API root")
set(CAM_RKNN_SOURCE_INCLUDE_DIR "${CAM_RKNN_API_PATH}/include" CACHE PATH "RKNN source include dir")
set(CAM_RKNN_SOURCE_RUNTIME_LIBRARY "${CAM_RKNN_API_PATH}/${CAM_LIB_ARCH}/librknn_api.so" CACHE FILEPATH "RKNN source runtime library")

set(CAM_LEGACY_3RDPARTY_DIR "${CMAKE_SOURCE_DIR}/3rdparty" CACHE PATH "Legacy third-party include directory")
set(CAM_LEGACY_INCLUDE_DIR "${CMAKE_SOURCE_DIR}/include" CACHE PATH "Legacy project include directory")
set(CAM_LEGACY_LIB_DIR "${CMAKE_SOURCE_DIR}/lib" CACHE PATH "Legacy prebuilt library directory")

set(CAM_THIRD_PARTY_INSTALL "${CMAKE_BINARY_DIR}/external/install" CACHE PATH "External dependency install prefix")
set(CAM_DEPENDENCY_TARGETS "" CACHE INTERNAL "Aggregate external dependency targets")

set(CAM_OPENCV_EXTERNAL_REPOSITORY "https://github.com/opencv/opencv.git" CACHE STRING "OpenCV git repository for ExternalProject")
set(CAM_OPENCV_EXTERNAL_TAG "4.10.0" CACHE STRING "OpenCV git tag for ExternalProject")

set(CAM_RKNN_INCLUDE_DIR "${CAM_RKNN_SOURCE_INCLUDE_DIR}")
set(CAM_RKNN_RUNTIME_LIBRARY "${CAM_RKNN_SOURCE_RUNTIME_LIBRARY}")

file(MAKE_DIRECTORY ${CAM_THIRD_PARTY_INSTALL})
file(MAKE_DIRECTORY ${CAM_THIRD_PARTY_INSTALL}/include)
file(MAKE_DIRECTORY ${CAM_THIRD_PARTY_INSTALL}/include/stb)
file(MAKE_DIRECTORY ${CAM_THIRD_PARTY_INSTALL}/include/CImg)
file(MAKE_DIRECTORY ${CAM_THIRD_PARTY_INSTALL}/rknn/include)
file(MAKE_DIRECTORY ${CAM_THIRD_PARTY_INSTALL}/rknn/lib)

if(CAM_ENABLE_EXTERNALPROJECT_DEPS)
    ExternalProject_Add(ext_stb_headers
        SOURCE_DIR ${CMAKE_SOURCE_DIR}/3rdparty/stb
        CONFIGURE_COMMAND ""
        BUILD_COMMAND ""
        INSTALL_COMMAND ${CMAKE_COMMAND} -E make_directory ${CAM_THIRD_PARTY_INSTALL}/include/stb
            COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/3rdparty/stb ${CAM_THIRD_PARTY_INSTALL}/include/stb
        BUILD_ALWAYS OFF
    )

    list(APPEND CAM_DEPENDENCY_TARGETS ext_stb_headers)

    if(EXISTS ${CMAKE_SOURCE_DIR}/3rdparty/CImg/CImg.h)
        ExternalProject_Add(ext_cimg_headers
            SOURCE_DIR ${CMAKE_SOURCE_DIR}/3rdparty/CImg
            CONFIGURE_COMMAND ""
            BUILD_COMMAND ""
            INSTALL_COMMAND ${CMAKE_COMMAND} -E make_directory ${CAM_THIRD_PARTY_INSTALL}/include/CImg
                COMMAND ${CMAKE_COMMAND} -E copy ${CMAKE_SOURCE_DIR}/3rdparty/CImg/CImg.h ${CAM_THIRD_PARTY_INSTALL}/include/CImg/CImg.h
            BUILD_ALWAYS OFF
        )
        list(APPEND CAM_DEPENDENCY_TARGETS ext_cimg_headers)
    endif()

    if(EXISTS ${CAM_RKNN_SOURCE_INCLUDE_DIR} AND EXISTS ${CAM_RKNN_SOURCE_RUNTIME_LIBRARY})
        ExternalProject_Add(ext_rknn_runtime
            SOURCE_DIR ${CAM_RKNN_API_PATH}
            CONFIGURE_COMMAND ""
            BUILD_COMMAND ""
            INSTALL_COMMAND ${CMAKE_COMMAND} -E make_directory ${CAM_THIRD_PARTY_INSTALL}/rknn/include
                COMMAND ${CMAKE_COMMAND} -E make_directory ${CAM_THIRD_PARTY_INSTALL}/rknn/lib
                COMMAND ${CMAKE_COMMAND} -E copy_directory ${CAM_RKNN_SOURCE_INCLUDE_DIR} ${CAM_THIRD_PARTY_INSTALL}/rknn/include
                COMMAND ${CMAKE_COMMAND} -E copy ${CAM_RKNN_SOURCE_RUNTIME_LIBRARY} ${CAM_THIRD_PARTY_INSTALL}/rknn/lib/librknn_api.so
            BUILD_ALWAYS OFF
        )
        list(APPEND CAM_DEPENDENCY_TARGETS ext_rknn_runtime)

        set(CAM_RKNN_INCLUDE_DIR "${CAM_THIRD_PARTY_INSTALL}/rknn/include")
        set(CAM_RKNN_RUNTIME_LIBRARY "${CAM_THIRD_PARTY_INSTALL}/rknn/lib/librknn_api.so")
    elseif(NOT CAM_ENABLE_LEGACY_PREBUILT_DEPS)
        message(FATAL_ERROR "RKNN runtime not found at ${CAM_RKNN_SOURCE_RUNTIME_LIBRARY} and legacy mode is disabled")
    endif()

    if(CAM_OPENCV_PROVIDER STREQUAL "EXTERNAL")
        set(_opencv_install_dir ${CAM_THIRD_PARTY_INSTALL}/opencv)
        ExternalProject_Add(ext_opencv
            GIT_REPOSITORY ${CAM_OPENCV_EXTERNAL_REPOSITORY}
            GIT_TAG ${CAM_OPENCV_EXTERNAL_TAG}
            UPDATE_DISCONNECTED TRUE
            CMAKE_ARGS
                -DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}
                -DCMAKE_INSTALL_PREFIX=${_opencv_install_dir}
                -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TOOLCHAIN_FILE}
                -DBUILD_TESTS=OFF
                -DBUILD_PERF_TESTS=OFF
                -DBUILD_EXAMPLES=OFF
                -DBUILD_DOCS=OFF
                -DBUILD_JAVA=OFF
                -DBUILD_opencv_apps=OFF
                -DBUILD_LIST=core,imgproc,imgcodecs,videoio
            BUILD_ALWAYS OFF
        )
        list(APPEND CAM_DEPENDENCY_TARGETS ext_opencv)
    endif()

    add_custom_target(ext_deps ALL DEPENDS ${CAM_DEPENDENCY_TARGETS})
endif()

if(EXISTS ${CAM_RKNN_INCLUDE_DIR})
    list(APPEND CAM_PROJECT_INCLUDE_DIRS ${CAM_RKNN_INCLUDE_DIR})
endif()

if(CAM_ENABLE_LEGACY_PREBUILT_DEPS)
    if(EXISTS ${CAM_LEGACY_3RDPARTY_DIR})
        list(APPEND CAM_PROJECT_INCLUDE_DIRS ${CAM_LEGACY_3RDPARTY_DIR})
        if(EXISTS ${CAM_LEGACY_3RDPARTY_DIR}/rga/include)
            list(APPEND CAM_PROJECT_INCLUDE_DIRS ${CAM_LEGACY_3RDPARTY_DIR}/rga/include)
        endif()
    endif()
    if(EXISTS ${CAM_LEGACY_INCLUDE_DIR})
        list(APPEND CAM_PROJECT_INCLUDE_DIRS ${CAM_LEGACY_INCLUDE_DIR})
    endif()
endif()

if(CAM_ENABLE_EXTERNALPROJECT_DEPS)
    list(APPEND CAM_PROJECT_INCLUDE_DIRS
        ${CAM_THIRD_PARTY_INSTALL}/include
        ${CAM_THIRD_PARTY_INSTALL}/include/stb
        ${CAM_THIRD_PARTY_INSTALL}/include/CImg
    )
endif()

set_target_properties(cam::rknn PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES "${CAM_RKNN_INCLUDE_DIR}"
)

if(CAM_ENABLE_EXTERNALPROJECT_DEPS AND TARGET ext_rknn_runtime)
    add_library(cam_rknn_runtime SHARED IMPORTED)
    set_target_properties(cam_rknn_runtime PROPERTIES IMPORTED_LOCATION "${CAM_RKNN_RUNTIME_LIBRARY}")
    add_dependencies(cam_rknn_runtime ext_rknn_runtime)
    target_link_libraries(cam::rknn INTERFACE cam_rknn_runtime)
elseif(EXISTS ${CAM_RKNN_RUNTIME_LIBRARY})
    add_library(cam_rknn_runtime SHARED IMPORTED)
    set_target_properties(cam_rknn_runtime PROPERTIES IMPORTED_LOCATION "${CAM_RKNN_RUNTIME_LIBRARY}")
    target_link_libraries(cam::rknn INTERFACE cam_rknn_runtime)
elseif(NOT CAM_ENABLE_LEGACY_PREBUILT_DEPS)
    message(FATAL_ERROR "RKNN runtime library unavailable and legacy dependency mode is disabled")
endif()

if(CAM_OPENCV_PROVIDER STREQUAL "SYSTEM")
    find_package(OpenCV REQUIRED COMPONENTS core imgproc imgcodecs videoio)
    list(APPEND CAM_PROJECT_INCLUDE_DIRS ${OpenCV_INCLUDE_DIRS})
    target_link_libraries(cam::opencv INTERFACE ${OpenCV_LIBS})
elseif(CAM_OPENCV_PROVIDER STREQUAL "EXTERNAL")
    set(_opencv_install_dir ${CAM_THIRD_PARTY_INSTALL}/opencv)
    set(_opencv_include_dir ${_opencv_install_dir}/include/opencv4)

    add_library(cam_opencv_core SHARED IMPORTED GLOBAL)
    add_library(cam_opencv_imgproc SHARED IMPORTED GLOBAL)
    add_library(cam_opencv_imgcodecs SHARED IMPORTED GLOBAL)
    add_library(cam_opencv_videoio SHARED IMPORTED GLOBAL)

    set_target_properties(cam_opencv_core PROPERTIES IMPORTED_LOCATION ${_opencv_install_dir}/lib/libopencv_core.so)
    set_target_properties(cam_opencv_imgproc PROPERTIES IMPORTED_LOCATION ${_opencv_install_dir}/lib/libopencv_imgproc.so)
    set_target_properties(cam_opencv_imgcodecs PROPERTIES IMPORTED_LOCATION ${_opencv_install_dir}/lib/libopencv_imgcodecs.so)
    set_target_properties(cam_opencv_videoio PROPERTIES IMPORTED_LOCATION ${_opencv_install_dir}/lib/libopencv_videoio.so)

    if(CAM_ENABLE_EXTERNALPROJECT_DEPS AND TARGET ext_opencv)
        add_dependencies(cam_opencv_core ext_opencv)
        add_dependencies(cam_opencv_imgproc ext_opencv)
        add_dependencies(cam_opencv_imgcodecs ext_opencv)
        add_dependencies(cam_opencv_videoio ext_opencv)
    endif()

    list(APPEND CAM_PROJECT_INCLUDE_DIRS ${_opencv_include_dir})
    target_link_libraries(cam::opencv INTERFACE
        cam_opencv_core
        cam_opencv_imgproc
        cam_opencv_imgcodecs
        cam_opencv_videoio
    )
elseif(CAM_ENABLE_LEGACY_PREBUILT_DEPS)
    set(_opencv_libs
        ${CAM_LEGACY_LIB_DIR}/libopencv_core.so
        ${CAM_LEGACY_LIB_DIR}/libopencv_highgui.so
        ${CAM_LEGACY_LIB_DIR}/libopencv_imgcodecs.so
        ${CAM_LEGACY_LIB_DIR}/libopencv_imgproc.so
        ${CAM_LEGACY_LIB_DIR}/libopencv_videoio.so
    )
    foreach(_lib IN LISTS _opencv_libs)
        if(EXISTS ${_lib})
            target_link_libraries(cam::opencv INTERFACE ${_lib})
        endif()
    endforeach()
else()
    message(FATAL_ERROR "No OpenCV provider available. Set CAM_OPENCV_PROVIDER to SYSTEM or EXTERNAL, or enable CAM_ENABLE_LEGACY_PREBUILT_DEPS.")
endif()
