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

#ifndef INFERENCE_HANDLER_MOBILENET_H
#define INFERENCE_HANDLER_MOBILENET_H

#include "inference_handler.h"

class MobileNetInferenceHandler : public InferenceHandler
{
public:
    MobileNetInferenceHandler(const std::string &model_path, const std::string &image_path);
    ~MobileNetInferenceHandler();

    // Override methods from base class to implement MobileNet-specific behavior
    bool initialize() override;
    bool runInference() override;
    bool runInference(unsigned char *image_data, int height, int width, int channel) override;
    void postProcessAndSave() override;

private:
    std::string model_path_;
    std::string image_path_;
    rknn_context ctx_;
    rga_context rga_ctx_;
    rknn_input_output_num io_num_;
    rknn_tensor_attr *input_attrs_;
    rknn_tensor_attr *output_attrs_;
    unsigned char *model_data_;
    unsigned char *input_data_;
    void *resize_buf_;
    int img_width_, img_height_, img_channel_;
    int width_, height_, channel_;
    float box_conf_threshold_;
    float nms_threshold_;
    std::vector<float> out_scales_;
    std::vector<uint32_t> out_zps_;
    detect_result_group_t detect_result_group_;

    // MobileNet-specific members
    static const int TOP_CLASSES = 5;
    uint32_t topClasses_[TOP_CLASSES];
    float topProbs_[TOP_CLASSES];

    // Helper methods
    void findTopClasses(float *buffer, uint32_t size);
    void printTopClasses();

    // Override private methods from base class
    bool loadModel() override;
    bool prepareInput() override;
    void releaseResources() override;
};

#endif // INFERENCE_HANDLER_MOBILENET_H
