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

#include "inference_handler.h"
#include <iostream>

InferenceHandler::InferenceHandler(const std::string &model_path, const std::string &image_path)
{
    // Base constructor implementation
}

InferenceHandler::~InferenceHandler()
{
    // Base destructor implementation
}

bool InferenceHandler::initialize()
{
    std::cerr << "WARNING: Using default InferenceHandler::initialize() implementation. This should be overridden." << std::endl;
    return false;
}

bool InferenceHandler::runInference(unsigned char *image_data, int height, int width, int channel)
{
    std::cerr << "WARNING: Using default InferenceHandler::runInference(image_data) implementation. This should be overridden." << std::endl;
    return false;
}

bool InferenceHandler::runInference()
{
    std::cerr << "WARNING: Using default InferenceHandler::runInference() implementation. This should be overridden." << std::endl;
    return false;
}

void InferenceHandler::postProcessAndSave()
{
    std::cerr << "WARNING: Using default InferenceHandler::postProcessAndSave() implementation. This should be overridden." << std::endl;
}

bool InferenceHandler::loadModel()
{
    std::cerr << "WARNING: Using default InferenceHandler::loadModel() implementation. This should be overridden." << std::endl;
    return false;
}

bool InferenceHandler::prepareInput()
{
    std::cerr << "WARNING: Using default InferenceHandler::prepareInput() implementation. This should be overridden." << std::endl;
    return false;
}

void InferenceHandler::releaseResources()
{
    std::cerr << "WARNING: Using default InferenceHandler::releaseResources() implementation. This should be overridden." << std::endl;
}
