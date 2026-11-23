#include "pid.h"

PIDController::PIDController(std::vector<float> actuator_constraints, float p, float i, float d)
    : _actuator_constraints(actuator_constraints), _p(p), _i(i), _d(d)
{}

void PIDController::calcControlCommand(const float setpoint, const float measurement, const float dt) {
    const float error = setpoint - (measurement + _measurement_noise.getValue());
    _integral += error * dt;
    
    _control_command = _p * error + _i * _integral + _d * (error - _error_prev) / dt;
    _error_prev = error;
}

void PIDController::setControlParams(const float p, const float i, const float d) {
    _p = p;
    _i = i;
    _d = d;
}

void PIDController::reset()
{
    _control_command = 0.0f;
    _error_prev = 0.0f;
    _integral = 0.0f;
}
