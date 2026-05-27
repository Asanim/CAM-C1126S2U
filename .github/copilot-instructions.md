# Copilot Instructions for CAM-C1126S2U Project

## Project Overview

This is a **RockChip RV1126-based camera application** for embedded AI inference. The project provides a YOLOv5 object detection pipeline that runs on the device's Neural Processing Unit (NPU) with real-time camera input or benchmark mode.

**Target Device**: CAM-CRV1126S2U (Quad-Core ARM Cortex-A7, 2.0 TOPS NPU)  
**Architecture**: ARMv7L 32-bit  
**Primary Use Case**: Real-time object detection on resource-constrained embedded hardware

### Important Context
- This is a **rapid prototyping project**, not production-ready code
- Uses precompiled ARM 32-bit libraries (OpenCV, RKNN API)
- Cross-compiled for RV1126 using Linaro GCC toolchain
- Hardware-dependent: relies on RGA (2D graphics accelerator) and RKNN NPU APIs

### Project Goals
1. Port AI inference capabilities to RV1126 camera module
2. Investigate time-to-deployment for embedded AI applications
3. Establish foundation for AWS Greengrass integration
4. Enable real-time video processing with hardware acceleration

---

## Architecture

### Design Pattern: Pipeline Architecture

The application follows a **pipeline pattern** with clear separation of concerns:

```
CameraHandler → InferencePipeline → InferenceHandler → PostProcessing
                                            ↓
                                    RKNN NPU (Hardware)
```

### Core Components

#### 1. **InferencePipeline** (`inference_pipeline.h/cc`)
- **Role**: Orchestrator that coordinates camera input and inference
- **Modes**:
  - `runCameraMode()`: Continuous real-time processing from camera
  - `runBenchmarkMode()`: Performance testing on static images
- **Responsibilities**: Frame acquisition, timing, mode management

#### 2. **CameraHandler** (`camera_handler.h/cc`)
- **Role**: Camera abstraction using OpenCV VideoCapture
- **Methods**:
  - `getNextFrame()`: Retrieves RGB frames from camera/video stream
  - `listAvailableCameras()`: Device enumeration
- **Input Sources**: Supports camera indices, RTSP streams, video files

#### 3. **InferenceHandler** (Base Class)
- **Role**: Abstract interface for NPU inference
- **Key Methods**:
  - `initialize()`: Model loading and NPU context setup
  - `runInference()`: Execute inference on image data
  - `postProcessAndSave()`: Handle inference results

#### 4. **YoloV5InferenceHandler** (`inference_handler_yolov5.h/cc`)
- **Role**: YOLOv5-specific implementation
- **Features**:
  - RKNN model loading and initialization
  - RGA-accelerated image preprocessing (resize, format conversion)
  - Bounding box post-processing with NMS
- **Hardware APIs**:
  - `rknn_api.h`: NPU inference primitives
  - `rga_func.h`: 2D graphics acceleration for preprocessing

#### 5. **MobileNetInferenceHandler** (`inference_handler_mobilenet.h/cc`)
- **Role**: Classification model support
- **Use Case**: Alternative to YOLOv5 for simpler classification tasks

### Utility Modules

- **postprocess.cc/h**: Object detection post-processing (NMS, box filtering)
- **rga_func.c/h**: RockChip RGA (Raster Graphics Accelerator) wrappers
- **utils.cc/h**: File I/O, timing utilities, helper functions

---

## Build System

### Toolchain

**Cross-Compilation Toolchain**:
- Primary: `gcc-linaro-6.3.1-2017.05-x86_64_arm-linux-gnueabihf`
- Alternative: `gcc-sigmastar-9.1.0` (configured in `build.sh`)
- Install Location: `/tools/toolchains/` (see `scripts/init-build-machine.sh`)

**Build Commands**:
```bash
# Setup build machine (requires sudo)
sudo ./scripts/init-build-machine.sh

# Cross-compile for target
./build.sh

# Output: install/rknn_yolov5_demo/
```

### CMake Configuration

**Root CMakeLists.txt**:
- Sets C++17 standard
- Enables CTest for testing
- Includes `src/CMakeLists.txt` for target definitions
- Configures CPack for packaging

**src/CMakeLists.txt**:
- Links RKNN API from `rknpu/rknn/rknn_api/librknn_api/`
- Links precompiled OpenCV libraries from `lib/`
- Sets RPATH for dynamic library loading on target device
- Defines test with `--help` flag validation

### Dependencies

**Embedded Libraries** (precompiled in `lib/`):
- OpenCV 4.1.1: Core, imgproc, videoio, highgui, imgcodecs
- RKNN API: RockChip NPU runtime
- LibRGA: Hardware-accelerated 2D operations

**Third-Party Headers** (in `3rdparty/`):
- CImg: Header-only image processing
- STB: stb_image, stb_image_resize, stb_image_write
- DRM/RGA headers for hardware interfaces

**Warning**: Libraries are ARM 32-bit and cannot be rebuilt easily. This limits portability.

---

## Code Conventions

### Language Standards
- **C++**: C++17 (use modern features: smart pointers, auto, range-based loops)
- **C**: Used only for RGA wrapper (`rga_func.c`)

### Memory Management
- **Prefer RAII**: Use `std::unique_ptr`, `std::shared_ptr` over raw pointers
- **Exception Safety**: Use standard exceptions (`std::runtime_error`, `std::logic_error`)
- **Resource Cleanup**: Always pair allocation with deallocation (e.g., `rknn_init` ↔ `rknn_destroy`)

### Naming Conventions
- **Classes**: PascalCase (e.g., `InferencePipeline`, `CameraHandler`)
- **Methods**: camelCase (e.g., `getNextFrame()`, `runInference()`)
- **Private Members**: snake_case with trailing underscore (e.g., `model_path_`, `ctx_`)
- **Constants**: ALL_CAPS (use sparingly)

### Error Handling
- **Boolean Returns**: Use `bool` for success/failure (true = success)
- **Logging**: Use `std::cerr` for errors, `std::cout` for info
- **Validation**: Check preconditions early and fail fast

### Header Guards
- Use `#ifndef`/`#define` style (not `#pragma once`)
- Format: `FILENAME_H` (e.g., `INFERENCE_PIPELINE_H`)

### Comments
- Copyright headers on all source files (Apache 2.0 License)
- Prefer self-documenting code over excessive comments
- Document hardware-specific behavior and NPU quirks

---

## File Structure

```
CAM-C1126S2U/
├── src/                        # Application source code
│   ├── main.cc                 # Entry point, argument parsing
│   ├── inference_pipeline.*    # Pipeline orchestration
│   ├── camera_handler.*        # Camera abstraction
│   ├── inference_handler.*     # Base inference interface
│   ├── inference_handler_yolov5.*   # YOLOv5 implementation
│   ├── inference_handler_mobilenet.* # MobileNet implementation
│   ├── postprocess.*           # Detection post-processing
│   ├── rga_func.*              # RGA hardware wrapper
│   └── utils.*                 # Utilities
├── include/                    # Public headers
├── lib/                        # Precompiled ARM libraries (OpenCV, etc.)
├── model/                      # RKNN model files and labels
├── 3rdparty/                   # Third-party header-only libraries
├── rknpu/                      # RKNN SDK (NPU runtime)
├── scripts/                    # Build and deployment scripts
│   ├── init-build-machine.sh   # Setup cross-compilation toolchain
│   ├── setup-device.sh         # Deploy to target device
│   └── cmake/                  # CMake modules
├── tests/                      # Unit and integration tests
│   ├── unit/                   # Component tests
│   └── integration/            # End-to-end tests
├── build.sh                    # Main build script
├── CMakeLists.txt              # Root CMake configuration
└── README.md                   # Project documentation
```

---

## Hardware-Specific Considerations

### RockChip NPU (RKNN API)

**Model Requirements**:
- Models must be converted to RKNN format using RKNN-Toolkit2
- Quantization: INT8/INT16 supported (2.0 TOPS performance)
- Input format: Typically RGB or BGR, check model specifics

**Context Management**:
```cpp
rknn_context ctx;
rknn_init(&ctx, model_data, model_size, 0, nullptr);
// ... use context ...
rknn_destroy(ctx);  // Always destroy to free NPU resources
```

**Thread Safety**: RKNN contexts are NOT thread-safe. Use one context per thread.

### RGA (Raster Graphics Accelerator)

**Purpose**: Hardware-accelerated image preprocessing (faster than CPU/OpenCV)

**Common Operations**:
- Format conversion (BGR ↔ RGB, YUV, NV12)
- Resizing (bilinear, nearest neighbor)
- Cropping and rotation

**Usage in Code**: See `rga_func.c` for wrappers around `librga.so`

**Performance**: ~10x faster than OpenCV for resize/conversion on RV1126

### Camera Interface

**V4L2 Backend**: OpenCV uses Video4Linux2 for camera access
- Default camera: `0` (built-in camera)
- Check available devices: `/dev/video*`

**MIPI-CSI Support**: Direct access requires custom drivers (not yet implemented)

---

## Common Development Tasks

### Adding a New Model Type

1. **Create Handler Subclass**:
   ```cpp
   class MyModelInferenceHandler : public InferenceHandler {
       // Override virtual methods
   };
   ```

2. **Implement Key Methods**:
   - `loadModel()`: RKNN initialization
   - `prepareInput()`: Preprocessing pipeline
   - `runInference()`: NPU execution
   - `postProcessAndSave()`: Result handling

3. **Update Factory Pattern** (in `inference_pipeline.cc`):
   - Detect model type from filename or config
   - Instantiate appropriate handler

4. **Add Tests**: Create unit tests in `tests/unit/`

### Building and Testing

**Local Build** (Cross-Compilation):
```bash
./build.sh
# Output: install/rknn_yolov5_demo/rknn_yolov5_demo
```

**Deploy to Device**:
```bash
./scripts/setup-device.sh  # Copies binary + libs via ADB
adb shell
cd /userdata/rknn_yolov5_demo
./run_rv1109_rv1126.sh
```

**Run Tests**:
```bash
cd build
ctest --output-on-failure
```

### Performance Optimization

**Bottlenecks**:
1. Camera frame acquisition (30 FPS limit)
2. Image preprocessing (mitigate with RGA)
3. NPU inference latency (model-dependent)
4. Post-processing (NMS can be slow for many detections)

**Profiling**:
- Use `std::chrono` for timing critical sections (already in code)
- Check NPU utilization with RockChip tools
- Profile memory allocations (avoid per-frame allocations)

**Optimization Tips**:
- Batch processing if possible (limited by NPU memory)
- Reduce model input resolution if accuracy permits
- Use INT8 quantization for faster inference
- Pipeline stages to overlap CPU and NPU work

---

## Testing Strategy

### Current Test Coverage
- **Smoke Test**: `--help` flag validation (in CMakeLists.txt)
- **Manual Testing**: Camera mode and benchmark mode

### Recommended Test Structure

**Unit Tests** (`tests/unit/`):
- `CameraHandler`: Frame acquisition, error handling
- `InferenceHandler`: Model loading, context management
- `Postprocessing`: NMS correctness, bounding box filtering

**Integration Tests** (`tests/integration/`):
- End-to-end pipeline with sample images
- Performance benchmarks (FPS, latency)
- Memory leak detection (run with Valgrind on x86 simulator)

**Device Tests**:
- Hardware-in-the-loop tests on actual RV1126
- Camera compatibility tests
- Thermal/power profiling under load

---

## Deployment and Device Setup

### Prerequisites on Target
- BusyBox Linux (minimal rootfs)
- ADB enabled for file transfer
- Writable `/userdata` partition

### Deployment Steps

1. **Build Application**:
   ```bash
   ./build.sh
   ```

2. **Transfer to Device**:
   ```bash
   adb push install/rknn_yolov5_demo /userdata/
   adb push lib/ /userdata/rknn_yolov5_demo/
   ```

3. **Set Permissions**:
   ```bash
   adb shell chmod +x /userdata/rknn_yolov5_demo/rknn_yolov5_demo
   ```

4. **Run**:
   ```bash
   adb shell
   cd /userdata/rknn_yolov5_demo
   export LD_LIBRARY_PATH=./lib:$LD_LIBRARY_PATH
   ./rknn_yolov5_demo -m model/RK3399Pro.rknn --camera 0
   ```

### Script Automation
- `scripts/setup-device.sh`: Automated deployment
- `run_rv1109_rv1126.sh`: Device-side launcher with environment setup

---

## Common Issues and Troubleshooting

### Build Issues

**Problem**: `arm-linux-gnueabihf-gcc: command not found`  
**Solution**: Run `sudo ./scripts/init-build-machine.sh` to install toolchain

**Problem**: OpenCV library not found  
**Solution**: Verify `lib/` directory contains `libopencv_*.so` files

### Runtime Issues

**Problem**: `rknn_init failed with error -1`  
**Solution**: 
- Check model file path is correct
- Verify model is RKNN format (not ONNX/PyTorch)
- Ensure model is compiled for RV1126 target

**Problem**: Camera fails to open (cv::VideoCapture returns false)  
**Solution**:
- Check camera device exists: `ls /dev/video*`
- Verify camera permissions: `chmod 666 /dev/video0`
- Try different camera index (0, 1, 2)

**Problem**: `error while loading shared libraries: libopencv_core.so.4.1`  
**Solution**: Set `LD_LIBRARY_PATH`:
```bash
export LD_LIBRARY_PATH=/userdata/rknn_yolov5_demo/lib:$LD_LIBRARY_PATH
```

**Problem**: Low FPS or high latency  
**Solution**:
- Reduce model input resolution
- Check NPU is being used (not CPU fallback)
- Profile with timing logs in code

---

## Future Work and Extensibility

### Planned Features
1. **AWS Greengrass Integration**: IoT connectivity for cloud sync
2. **MQTT Support**: Real-time detection event publishing
3. **Peripheral Support**: 
   - GPIO for pan/tilt control
   - I2C sensors (IMU, environmental)
   - Ethernet adapter
4. **Multi-Model Pipeline**: Run detection + classification
5. **Video Encoding**: H.264 encoding using hardware encoder

### Code Improvement Areas
1. **Proper Dependency Management**: Replace precompiled libs with buildable sources
2. **Cross-Platform Build**: Support x86 simulator for development
3. **Configuration System**: YAML/JSON config files instead of hardcoded values
4. **Logging Framework**: Replace cerr/cout with structured logging (spdlog)
5. **Docker Build Environment**: Reproducible builds without manual toolchain setup

### Architecture Considerations
- Consider using **Factory Pattern** for model handler selection
- Implement **Observer Pattern** for detection event callbacks
- Add **Configuration Manager** for runtime parameter tuning
- Use **Builder Pattern** for complex pipeline construction

---

## Development Tips for Copilot

### When Writing New Code
1. **Check Hardware Constraints**: Remember this runs on ARMv7 with limited RAM
2. **Avoid Heavy Dependencies**: Precompiled libs cannot be easily updated
3. **Test on Device Early**: Cross-compilation issues appear late
4. **Profile Everything**: Embedded performance is critical
5. **Handle Errors Gracefully**: Device may have unstable camera/sensors

### When Debugging
1. **Use adb logcat**: Capture stdout/stderr from device
2. **Add Timing Logs**: Insert `std::chrono` measurements liberally
3. **Check RKNN Errors**: NPU errors are often cryptic, consult RockChip docs
4. **Verify Model Compatibility**: Many issues stem from model format mismatches

### When Refactoring
1. **Preserve Hardware Paths**: Don't break RKNN/RGA integration
2. **Maintain ABI Compatibility**: Precompiled libs lock us to specific APIs
3. **Keep Tests Passing**: Limited test coverage means regressions hide easily
4. **Document Hardware Behavior**: NPU quirks are not obvious from code

---

## References

- [RV1126 Documentation](https://wiki.t-firefly.com/en/CAM-C11092U/index.html)
- [RKNN API Documentation](https://github.com/rockchip-linux/rknn-toolkit2)
- [RGA API Reference](https://github.com/airockchip/librga)
- [YOLOv5 Model Conversion](https://github.com/airockchip/rknn_model_zoo)

---

## License

This project is licensed under the **Apache License 2.0**. See LICENSE file for details.

Third-party components (OpenCV, RKNN, STB, CImg) have their own licenses. See `LICENCE_THIRD_PARTY.md` for details.
