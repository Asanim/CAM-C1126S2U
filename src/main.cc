// Copyright (c) 2021 by Rockchip Electronics Co., Ltd. All Rights Reserved.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

#include "inference_pipeline.h"
#include <iostream>
#include <string>
#include <cstring>

void printUsage(const char *progName)
{
    std::cout << "Usage: " << progName << " [OPTIONS]" << std::endl;
    std::cout << "Options:" << std::endl;
    std::cout << "  -m, --model PATH       Path to RKNN model file (required)" << std::endl;
    std::cout << "  --camera URI           Run in camera mode with specified camera URI (default: 0)" << std::endl;
    std::cout << "  --benchmark PATH       Run in benchmark mode with specified image path" << std::endl;
    std::cout << "  -i, --iterations N     Number of iterations for benchmark mode (default: 100)" << std::endl;
    std::cout << "  -h, --help             Display this help message and exit" << std::endl;
}

int main(int argc, char **argv)
{
    // Default values
    std::string model_path;
    std::string camera_url = "0";
    std::string image_path;
    int iterations = 100;
    bool benchmark_mode = false;

    // Parse command line arguments
    for (int i = 1; i < argc; i++)
    {
        if (strcmp(argv[i], "-m") == 0 || strcmp(argv[i], "--model") == 0)
        {
            if (++i < argc)
                model_path = argv[i];
        }
        else if (strcmp(argv[i], "--camera") == 0)
        {
            if (++i < argc)
                camera_url = argv[i];
        }
        else if (strcmp(argv[i], "--benchmark") == 0)
        {
            if (++i < argc)
            {
                image_path = argv[i];
                benchmark_mode = true;
            }
        }
        else if (strcmp(argv[i], "-i") == 0 || strcmp(argv[i], "--iterations") == 0)
        {
            if (++i < argc)
                iterations = std::atoi(argv[i]);
        }
        else if (strcmp(argv[i], "-h") == 0 || strcmp(argv[i], "--help") == 0)
        {
            printUsage(argv[0]);
            return 0;
        }
        else
        {
            // For backward compatibility, assume it's the model path
            if (model_path.empty())
            {
                model_path = argv[i];
            }
            else
            {
                std::cerr << "Unknown argument: " << argv[i] << std::endl;
                printUsage(argv[0]);
                return 1;
            }
        }
    }

    // Check if model path is provided
    if (model_path.empty())
    {
        std::cerr << "Error: Model path is required" << std::endl;
        printUsage(argv[0]);
        return 1;
    }

    try
    {
        // Create and initialize the inference pipeline
        InferencePipeline pipeline(model_path);
        if (!pipeline.initialize())
        {
            std::cerr << "Failed to initialize inference pipeline" << std::endl;
            return -1;
        }

        // Run in the selected mode
        if (benchmark_mode)
        {
            if (!pipeline.runBenchmarkMode(image_path, iterations))
            {
                std::cerr << "Benchmark failed" << std::endl;
                return -1;
            }
        }
        else
        {
            if (!pipeline.runCameraMode(camera_url))
            {
                std::cerr << "Camera mode failed" << std::endl;
                return -1;
            }
        }
    }
    catch (const std::exception &e)
    {
        std::cerr << "Error: " << e.what() << std::endl;
        return -1;
    }

    return 0;
}