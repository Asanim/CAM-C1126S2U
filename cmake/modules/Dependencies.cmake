include_guard(GLOBAL)
include(ExternalProject)

add_library(cam::rknn INTERFACE IMPORTED GLOBAL)
add_library(cam::opencv INTERFACE IMPORTED GLOBAL)

set(CAM_RKNN_API_PATH "${CMAKE_SOURCE_DIR}/rknpu/rknn/rknn_api/librknn_api" CACHE PATH "Path to RKNN API root")
set(CAM_RKNN_INCLUDE_DIR "${CAM_RKNN_API_PATH}/include" CACHE PATH "RKNN include dir")
set(CAM_RKNN_RUNTIME_LIBRARY "${CAM_RKNN_API_PATH}/${CAM_LIB_ARCH}/librknn_api.so" CACHE FILEPATH "RKNN runtime library")

set(CAM_LEGACY_3RDPARTY_DIR "${CMAKE_SOURCE_DIR}/3rdparty" CACHE PATH "Legacy third-party include directory")
set(CAM_LEGACY_INCLUDE_DIR "${CMAKE_SOURCE_DIR}/include" CACHE PATH "Legacy project include directory")
set(CAM_LEGACY_LIB_DIR "${CMAKE_SOURCE_DIR}/lib" CACHE PATH "Legacy prebuilt library directory")

set(CAM_THIRD_PARTY_INSTALL "${CMAKE_BINARY_DIR}/external/install" CACHE PATH "External dependency install prefix")

if(CAM_ENABLE_EXTERNALPROJECT_DEPS)
    ExternalProject_Add(ext_stub
        SOURCE_DIR ${CMAKE_SOURCE_DIR}
        CONFIGURE_COMMAND ${CMAKE_COMMAND} -E echo "ExternalProject dependency orchestration entrypoint enabled"
        BUILD_COMMAND ${CMAKE_COMMAND} -E echo "Configure external dependency recipes in cmake/modules"
        INSTALL_COMMAND ${CMAKE_COMMAND} -E make_directory ${CAM_THIRD_PARTY_INSTALL}
        BUILD_ALWAYS OFF
    )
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

set_target_properties(cam::rknn PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES "${CAM_RKNN_INCLUDE_DIR}"
)

if(EXISTS ${CAM_RKNN_RUNTIME_LIBRARY})
    add_library(cam_rknn_runtime SHARED IMPORTED)
    set_target_properties(cam_rknn_runtime PROPERTIES IMPORTED_LOCATION "${CAM_RKNN_RUNTIME_LIBRARY}")
    target_link_libraries(cam::rknn INTERFACE cam_rknn_runtime)
endif()

if(CAM_ENABLE_LEGACY_PREBUILT_DEPS)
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
endif()
