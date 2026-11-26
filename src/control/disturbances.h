#ifndef DISTURBANCES_H
#define DISTURBANCES_H

#include <cmath>
#include <cstdint>
#include <random>
#include <stdexcept>

#include "pid_lab_defaults.h"

// ========== Sensor Disturbances ==========

struct WhiteNoise {

public: 
    WhiteNoise()
        : WhiteNoise(std::random_device{}())
    {}

    explicit WhiteNoise(const std::uint32_t seed)
        : _engine(seed), _distribution(0.0f, std::sqrt(_variance))
    {}

    void setMagnitude (const float magnitude) {
        if (!std::isfinite(magnitude) || magnitude < 0.0f) {
            throw std::invalid_argument("White noise magnitude must be finite and non-negative");
        }
        _magnitude = magnitude;
    }

    void setVariance (const float variance) {
        if (!std::isfinite(variance) || variance < 0.0f) {
            throw std::invalid_argument("White noise variance must be finite and non-negative");
        }
        _variance = variance;
        _distribution.param(
            std::normal_distribution<float>::param_type(0.0f, std::sqrt(_variance)));
        _distribution.reset();
    }

    float getValue () {
        return _magnitude * _distribution(_engine);
    }

private: 

    float _magnitude {PidLabDefaults::measurement_noise_magnitude};
    float _variance {PidLabDefaults::measurement_noise_variance};
    std::mt19937 _engine;
    std::normal_distribution<float> _distribution;
};

struct SensorBias {};


// ========== Environmental Influences ==========
// struct W



#endif // DISTURBANCES_H