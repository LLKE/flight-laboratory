#ifndef CONTROLLER_H
#define CONTROLLER_H

#include "disturbances.h"

class Controller {

public: 
    float controlCommand() const { return _control_command; }
    virtual float getControlCommand(const float setpoint, const float actual, const float dt) { calcControlCommand(setpoint, actual, dt); return _control_command; };

protected:
    virtual void calcControlCommand(const float setpoint, const float measurement, const float dt) = 0;

    virtual void reset() = 0;

    float _control_command {};

    WhiteNoise _measurement_noise {};
};
#endif // CONTROLLER_H>