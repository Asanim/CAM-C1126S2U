#include "inference_pipeline.h"
#include "inference_handler_yolov5.h"
#include <memory>
#include <opencv2/opencv.hpp>
#include <iostream>
#include <chrono>

InferencePipeline::InferencePipeline(const std::string &model_path)
    : model_path_(model_path), handler_(nullptr)
{
}

InferencePipeline::~InferencePipeline()
{
}

bool InferencePipeline::initialize()
{
    handler_ = std::make_unique<YoloV5InferenceHandler>(model_path_.c_str(), nullptr);
    return handler_->initialize();
}

bool InferencePipeline::runCameraMode(const std::string &camera_url)
{
    try
    {
        CameraHandler camera(camera_url.c_str());

        uint8_t *rgb_data = nullptr;
        int width, height, channels;

        while (camera.getNextFrame(&rgb_data, width, height, channels))
        {
            if (!handler_->runInference(rgb_data, height, width, channels))
            {
                std::cerr << "Failed to run inference" << std::endl;
                delete[] rgb_data;
                return false;
            }

            delete[] rgb_data;
        }
        return true;
    }
    catch (const std::exception &e)
    {
        std::cerr << "Error in camera mode: " << e.what() << std::endl;
        return false;
    }
}

bool InferencePipeline::runBenchmarkMode(const std::string &image_path, int iterations)
{
    try
    {
        // Load the image
        cv::Mat image = cv::imread(image_path);
        if (image.empty())
        {
            std::cerr << "Failed to load image: " << image_path << std::endl;
            return false;
        }

        int width = image.cols;
        int height = image.rows;
        int channels = image.channels();

        // Prepare data
        uint8_t *rgb_data = new uint8_t[width * height * channels];
        std::memcpy(rgb_data, image.data, width * height * channels);

        // Run warm-up iteration
        std::cout << "Running warm-up iteration..." << std::endl;
        if (!handler_->runInference(rgb_data, height, width, channels))
        {
            std::cerr << "Failed to run warm-up inference" << std::endl;
            delete[] rgb_data;
            return false;
        }

        // Start timing
        auto start_time = std::chrono::high_resolution_clock::now();

        // Run benchmark iterations
        for (int i = 0; i < iterations; i++)
        {
            if (!handler_->runInference(rgb_data, height, width, channels))
            {
                std::cerr << "Failed to run inference iteration " << i << std::endl;
                delete[] rgb_data;
                return false;
            }
        }

        auto end_time = std::chrono::high_resolution_clock::now();
        auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(end_time - start_time).count();

        // Calculate and display metrics
        double total_seconds = duration / 1000.0;
        double average_ms = duration / static_cast<double>(iterations);
        double fps = iterations / total_seconds;

        std::cout << "==================== Performance Results ====================" << std::endl;
        std::cout << "Total iterations: " << iterations << std::endl;
        std::cout << "Total time: " << total_seconds << " seconds" << std::endl;
        std::cout << "Average inference time: " << average_ms << " ms" << std::endl;
        std::cout << "Throughput: " << fps << " FPS" << std::endl;
        std::cout << "===========================================================" << std::endl;

        delete[] rgb_data;
        return true;
    }
    catch (const std::exception &e)
    {
        std::cerr << "Error in benchmark mode: " << e.what() << std::endl;
        return false;
    }
}
