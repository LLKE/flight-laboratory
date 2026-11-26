#include "pid_control_loop.h"

#include <cmath>
#include <iostream>
#include <limits>

pidControlLoop::pidControlLoop(){}

float pidControlLoop::update(float setpoint, double dt) {
    const float measurement = _model.getPrevValue();
    const float control_command = _pid_controller.getControlCommand(setpoint, measurement, dt);
    const float pitch_value = _model.getValue(control_command, dt) + _measurement_noise.getValue() + _measurement_bias;

    return pitch_value;
}

bool pidControlLoop::updateControllerParams(const ControlLoopParams &params, std::string &error) {
    const char *const names[] = {"kp", "ki", "kd"};
    for (const auto &[name, value] : params) {
        (void)value;
        if (name != "kp" && name != "ki" && name != "kd") {
            error = "Unsupported PID controller parameter: " + name;
            return false;
        }
    }

    float values[3];
    int index = 0;
    for (const char *name : names) {
        const auto it = params.find(name);
        if (it == params.end()) {
            error = "Missing PID controller parameter: " + std::string(name);
            return false;
        }
        const double value = it->second;
        if (!std::isfinite(value) || std::abs(value) > std::numeric_limits<float>::max()) {
            error = "Invalid PID controller parameter: " + std::string(name);
            return false;
        }
        values[index++] = static_cast<float>(value);
    }

    _pid_controller.setControlParams(values[0], values[1], values[2]);
    return true;
}

bool pidControlLoop::updateModelParams(const ControlModelParams &params, std::string &error)
{
    for (const auto &[name, value] : params) {
        (void)value;
        if (name != "pitch_damping" && name != "elevator_effectiveness"
            && name != "sensor_bias" && name != "measurement_noise_magnitude"
            && name != "measurement_noise_variance") {
            error = "Unsupported control model parameter: " + name;
            return false;
        }
    }

    const char *const names[] = {
        "pitch_damping",
        "elevator_effectiveness",
        "sensor_bias",
        "measurement_noise_magnitude",
        "measurement_noise_variance"
    };
    float values[5];
    int index = 0;
    for (const char *name : names) {
        const auto it = params.find(name);
        if (it == params.end()) {
            error = "Missing control model parameter: " + std::string(name);
            return false;
        }
        const double value = it->second;
        if (!std::isfinite(value) || std::abs(value) > std::numeric_limits<float>::max()) {
            error = "Invalid control model parameter: " + std::string(name);
            return false;
        }
        if ((std::string(name) == "measurement_noise_magnitude"
             || std::string(name) == "measurement_noise_variance") && value < 0.0) {
            error = "Control model parameter must be non-negative: " + std::string(name);
            return false;
        }
        values[index++] = static_cast<float>(value);
    }

    _model.setPitchDamping(values[0]);
    _model.setElevatorEffectiveness(values[1]);
    _measurement_bias = values[2];
    _measurement_noise.setMagnitude(values[3]);
    _measurement_noise.setVariance(values[4]);
    return true;
}

void pidControlLoop::reset()
{
    _pid_controller.reset();
    _model.reset();
}