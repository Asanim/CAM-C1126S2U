add_executable(rknn_yolov5_demo
    rga_func.c
    postprocess.cc
    main.cc
    utils.cc
    inference_handler.cc
    inference_handler_mobilenet.cc
    inference_handler_yolov5.cc
    inference_pipeline.cc
    camera_handler.cc
)

target_include_directories(rknn_yolov5_demo PRIVATE
    ${CMAKE_SOURCE_DIR}/src
    ${CMAKE_SOURCE_DIR}/include
    ${CAM_PROJECT_INCLUDE_DIRS}
)

target_link_libraries(rknn_yolov5_demo PRIVATE
    cam::rknn
    cam::opencv
    dl
    m
    pthread
)

set_target_properties(rknn_yolov5_demo PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
    INSTALL_RPATH "$ORIGIN/../lib"
)

if(TARGET ext_deps)
    add_dependencies(rknn_yolov5_demo ext_deps)
endif()

configure_file(
    ${CMAKE_SOURCE_DIR}/scripts/run_test.sh
    ${CMAKE_BINARY_DIR}/scripts/run_test.sh
    COPYONLY
)
execute_process(COMMAND chmod +x ${CMAKE_BINARY_DIR}/scripts/run_test.sh)

add_test(NAME rknn_yolov5_help
    COMMAND ${CMAKE_BINARY_DIR}/scripts/run_test.sh $<TARGET_FILE:rknn_yolov5_demo> --help)
set_tests_properties(rknn_yolov5_help PROPERTIES TIMEOUT 30)

install(TARGETS rknn_yolov5_demo RUNTIME DESTINATION ${CAM_INSTALL_BINDIR})

if(EXISTS ${CMAKE_SOURCE_DIR}/model)
    install(DIRECTORY ${CMAKE_SOURCE_DIR}/model/ DESTINATION ${CAM_INSTALL_MODELDIR})
endif()

if(EXISTS ${CMAKE_SOURCE_DIR}/models)
    install(DIRECTORY ${CMAKE_SOURCE_DIR}/models/ DESTINATION ${CAM_INSTALL_MODELDIR})
endif()

if(TARGET cam_rknn_runtime)
    install(FILES $<TARGET_FILE:cam_rknn_runtime> DESTINATION ${CAM_INSTALL_LIBDIR})
elseif(DEFINED CAM_RKNN_RUNTIME_LIBRARY AND EXISTS ${CAM_RKNN_RUNTIME_LIBRARY})
    install(FILES ${CAM_RKNN_RUNTIME_LIBRARY} DESTINATION ${CAM_INSTALL_LIBDIR})
endif()

if(EXISTS ${CMAKE_SOURCE_DIR}/README.md)
    install(FILES ${CMAKE_SOURCE_DIR}/README.md DESTINATION ${CAM_INSTALL_DOCDIR})
endif()
