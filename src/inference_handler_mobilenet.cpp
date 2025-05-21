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
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <fstream>
#include <iostream>

#define STB_IMAGE_IMPLEMENTATION
#include "stb/stb_image.h"
#define STB_IMAGE_RESIZE_IMPLEMENTATION
#include <stb/stb_image_resize.h>

InferenceHandler::InferenceHandler(const std::string &model_path, const std::string &image_path)
    : model_path_(model_path),
      image_path_(image_path),
      ctx_(0),
      rga_ctx_(0),
      input_attrs_(nullptr),
      output_attrs_(nullptr),
      model_data_(nullptr),
      input_data_(nullptr),
      resize_buf_(nullptr),
      img_width_(0),
      img_height_(0),
      img_channel_(0),
      width_(0),
      height_(0),
      channel_(0),
      box_conf_threshold_(0.5f),
      nms_threshold_(0.6f)
{
    memset(&io_num_, 0, sizeof(rknn_input_output_num));
    memset(&detect_result_group_, 0, sizeof(detect_result_group_t));
}

InferenceHandler::~InferenceHandler()
{
    releaseResources();
}

bool InferenceHandler::initialize()
{
    if (!loadModel())
    {
        printf("Load model failed\n");
        return false;
    }

    if (!prepareInput())
    {
        printf("Prepare input failed\n");
        return false;
    }

    return true;
}

bool InferenceHandler::loadModel()
{
    // Load RKNN Model
    FILE *fp = fopen(model_path_.c_str(), "rb");
    if (fp == nullptr)
    {
        printf("fopen %s fail!\n", model_path_.c_str());
        return false;
    }
    fseek(fp, 0, SEEK_END);
    int model_len = ftell(fp);
    model_data_ = (unsigned char *)malloc(model_len);
    fseek(fp, 0, SEEK_SET);
    if (model_len != fread(model_data_, 1, model_len, fp))
    {
        printf("fread %s fail!\n", model_path_.c_str());
        free(model_data_);
        model_data_ = nullptr;
        fclose(fp);
        return false;
    }
    if (fp)
    {
        fclose(fp);
    }

    // Init RKNN
    int ret = rknn_init(&ctx_, model_data_, model_len, 0);
    if (ret < 0)
    {
        printf("rknn_init fail! ret=%d\n", ret);
        return false;
    }

    // Get Model Input Output Info
    ret = rknn_query(ctx_, RKNN_QUERY_IN_OUT_NUM, &io_num_, sizeof(io_num_));
    if (ret != RKNN_SUCC)
    {
        printf("rknn_query fail! ret=%d\n", ret);
        return false;
    }
    printf("model input num: %d, output num: %d\n", io_num_.n_input, io_num_.n_output);

    // Query input tensors
    input_attrs_ = new rknn_tensor_attr[io_num_.n_input];
    memset(input_attrs_, 0, sizeof(rknn_tensor_attr) * io_num_.n_input);
    for (int i = 0; i < io_num_.n_input; i++)
    {
        input_attrs_[i].index = i;
        ret = rknn_query(ctx_, RKNN_QUERY_INPUT_ATTR, &(input_attrs_[i]), sizeof(rknn_tensor_attr));
        if (ret != RKNN_SUCC)
        {
            printf("rknn_query input attr fail! ret=%d\n", ret);
            return false;
        }
    }

    // Query output tensors
    output_attrs_ = new rknn_tensor_attr[io_num_.n_output];
    memset(output_attrs_, 0, sizeof(rknn_tensor_attr) * io_num_.n_output);
    for (int i = 0; i < io_num_.n_output; i++)
    {
        output_attrs_[i].index = i;
        ret = rknn_query(ctx_, RKNN_QUERY_OUTPUT_ATTR, &(output_attrs_[i]), sizeof(rknn_tensor_attr));
        if (ret != RKNN_SUCC)
        {
            printf("rknn_query output attr fail! ret=%d\n", ret);
            return false;
        }

        // Store output scales for post-processing
        if (output_attrs_[i].qnt_type == RKNN_TENSOR_QNT_AFFINE_ASYMMETRIC)
        {
            out_scales_.push_back(output_attrs_[i].scale);
            out_zps_.push_back(output_attrs_[i].zp);
        }
    }

    return true;
}

bool InferenceHandler::prepareInput()
{
    // Determine required dimensions
    switch (input_attrs_[0].fmt)
    {
    case RKNN_TENSOR_NHWC:
        height_ = input_attrs_[0].dims[2];
        width_ = input_attrs_[0].dims[1];
        channel_ = input_attrs_[0].dims[0];
        break;
    case RKNN_TENSOR_NCHW:
        height_ = input_attrs_[0].dims[1];
        width_ = input_attrs_[0].dims[0];
        channel_ = input_attrs_[0].dims[2];
        break;
    default:
        printf("Unsupported input tensor format\n");
        return false;
    }

    printf("Model requires input dimensions: %dx%dx%d\n", width_, height_, channel_);

    return true;
}

bool InferenceHandler::runInference()
{
    // Load image from file
    int width, height, channel;
    input_data_ = stbi_load(image_path_.c_str(), &width, &height, &channel, channel_);
    if (!input_data_)
    {
        printf("Load image %s failed\n", image_path_.c_str());
        return false;
    }

    img_width_ = width;
    img_height_ = height;
    img_channel_ = channel;

    printf("Loaded image dimensions: %dx%dx%d\n", img_width_, img_height_, img_channel_);

    // Resize image if needed
    if (width != width_ || height != height_)
    {
        resize_buf_ = malloc(width_ * height_ * channel_);
        if (!resize_buf_)
        {
            printf("Malloc resize buffer failed\n");
            return false;
        }

        if (stbir_resize_uint8(input_data_, width, height, 0,
                               (unsigned char *)resize_buf_, width_, height_, 0, channel_) != 1)
        {
            printf("Resize image failed\n");
            return false;
        }
    }
    else
    {
        resize_buf_ = input_data_;
    }

    // Set input data
    rknn_input inputs[1];
    memset(inputs, 0, sizeof(inputs));
    inputs[0].index = 0;
    inputs[0].type = RKNN_TENSOR_UINT8;
    inputs[0].size = width_ * height_ * channel_;
    inputs[0].fmt = RKNN_TENSOR_NHWC;
    inputs[0].buf = resize_buf_;

    int ret = rknn_inputs_set(ctx_, io_num_.n_input, inputs);
    if (ret < 0)
    {
        printf("rknn_input_set fail! ret=%d\n", ret);
        return false;
    }

    // Run inference
    ret = rknn_run(ctx_, nullptr);
    if (ret < 0)
    {
        printf("rknn_run fail! ret=%d\n", ret);
        return false;
    }

    return true;
}

bool InferenceHandler::runInference(unsigned char *image_data, int height, int width, int channel)
{
    img_width_ = width;
    img_height_ = height;
    img_channel_ = channel;

    // Resize image if needed
    if (width != width_ || height != height_ || channel != channel_)
    {
        if (!resize_buf_)
        {
            resize_buf_ = malloc(width_ * height_ * channel_);
        }

        if (!resize_buf_)
        {
            printf("Malloc resize buffer failed\n");
            return false;
        }

        if (stbir_resize_uint8(image_data, width, height, 0,
                               (unsigned char *)resize_buf_, width_, height_, 0, channel_) != 1)
        {
            printf("Resize image failed\n");
            return false;
        }
    }
    else
    {
        resize_buf_ = image_data;
    }

    // Set input data
    rknn_input inputs[1];
    memset(inputs, 0, sizeof(inputs));
    inputs[0].index = 0;
    inputs[0].type = RKNN_TENSOR_UINT8;
    inputs[0].size = width_ * height_ * channel_;
    inputs[0].fmt = RKNN_TENSOR_NHWC;
    inputs[0].buf = resize_buf_;

    int ret = rknn_inputs_set(ctx_, io_num_.n_input, inputs);
    if (ret < 0)
    {
        printf("rknn_input_set fail! ret=%d\n", ret);
        return false;
    }

    // Run inference
    ret = rknn_run(ctx_, nullptr);
    if (ret < 0)
    {
        printf("rknn_run fail! ret=%d\n", ret);
        return false;
    }

    return true;
}

void InferenceHandler::postProcessAndSave()
{
    // Get outputs
    rknn_output outputs[io_num_.n_output];
    memset(outputs, 0, sizeof(outputs) * io_num_.n_output);

    for (int i = 0; i < io_num_.n_output; i++)
    {
        outputs[i].want_float = 1;
    }

    int ret = rknn_outputs_get(ctx_, io_num_.n_output, outputs, NULL);
    if (ret < 0)
    {
        printf("rknn_outputs_get fail! ret=%d\n", ret);
        return;
    }

    // Process MobileNet output (assuming classification task)
    // Find top 5 classes
    for (int i = 0; i < io_num_.n_output; i++)
    {
        // Assuming output is a classification result
        float *buffer = (float *)outputs[i].buf;
        uint32_t sz = outputs[i].size / 4; // float is 4 bytes

        // Find top 5 classes
        uint32_t topClasses[5];
        float topProbs[5];

        // Initialize
        for (int j = 0; j < 5; j++)
        {
            topClasses[j] = 0;
            topProbs[j] = 0.0f;
        }

        // Find top classes
        for (uint32_t cls = 0; cls < sz; cls++)
        {
            float prob = buffer[cls];

            // Check if this probability is higher than current top 5
            for (int j = 0; j < 5; j++)
            {
                if (prob > topProbs[j])
                {
                    // Move down existing entries
                    for (int k = 4; k > j; k--)
                    {
                        topProbs[k] = topProbs[k - 1];
                        topClasses[k] = topClasses[k - 1];
                    }

                    // Insert new top entry
                    topProbs[j] = prob;
                    topClasses[j] = cls;
                    break;
                }
            }
        }

        // Print top 5 classes
        printf("Top 5 Classes:\n");
        for (int j = 0; j < 5; j++)
        {
            printf("%3d: %8.6f\n", topClasses[j], topProbs[j]);
        }
    }

    // Release outputs
    rknn_outputs_release(ctx_, io_num_.n_output, outputs);
}

void InferenceHandler::releaseResources()
{
    // Free allocated memory
    if (input_attrs_)
    {
        delete[] input_attrs_;
        input_attrs_ = nullptr;
    }

    if (output_attrs_)
    {
        delete[] output_attrs_;
        output_attrs_ = nullptr;
    }

    if (model_data_)
    {
        free(model_data_);
        model_data_ = nullptr;
    }

    if (input_data_ && input_data_ != resize_buf_)
    {
        stbi_image_free(input_data_);
        input_data_ = nullptr;
    }

    if (resize_buf_ && resize_buf_ != input_data_)
    {
        free(resize_buf_);
        resize_buf_ = nullptr;
    }

    // Destroy RKNN context
    if (ctx_ > 0)
    {
        rknn_destroy(ctx_);
        ctx_ = 0;
    }

    // Clear vectors
    out_scales_.clear();
    out_zps_.clear();
}
