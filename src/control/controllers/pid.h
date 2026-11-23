#ifndef PID_H
#define PID_H
#include <vector>
#include <iostream>

#include "controller.h"

class PIDController : public Controller
{
public:
    PIDController(std::vector<float> actuator_constraints, float p, float i, float d);

    void setControlParams(const float p, const float i, const float d);
    void reset();

private:
    void calcControlCommand(const float setpoint, const float measurement, const float dt) override;

    float _p;
    float _i;
    float _d;

    const std::vector<float> _actuator_constraints {};

    float _error_prev {};
    float _integral {};

};

#endif // PID_H
