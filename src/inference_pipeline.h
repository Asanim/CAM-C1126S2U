#ifndef INFERENCE_PIPELINE_H
#define INFERENCE_PIPELINE_H

#include "camera_handler.h"
#include "inference_handler.h"
#include <memory>
#include <string>
#include <chrono>

class InferencePipeline
{
public:
    InferencePipeline(const std::string &model_path);
    ~InferencePipeline();

    bool initialize();

    // Run continuous inference using camera input
    bool runCameraMode(const std::string &camera_url);

    // Run benchmark on a single image for multiple iterations
    bool runBenchmarkMode(const std::string &image_path, int iterations);

private:
    std::string model_path_;
    std::unique_ptr<InferenceHandler> handler_;
};

#endif // INFERENCE_PIPELINE_H
