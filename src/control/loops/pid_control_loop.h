#ifndef PID_CONTROL_LOOP_H
#define PID_CONTROL_LOOP_H

#include "control/loops/control_loop.h"
#include "control/controllers/pid.h"
#include "models/pitch_model.h"
#include "pid_lab_defaults.h"

// Generates an output that can be displayed in front end.
class pidControlLoop : public ControlLoop {

public:
    pidControlLoop();
    
    float update(float setpoint, double dt) override;
    float controlCommand() const override { return _pid_controller.controlCommand(); }
    bool updateControllerParams(const ControlLoopParams &params, std::string &error) override;
    bool updateModelParams(const ControlModelParams &params, std::string &error) override;
    void reset() override;

private:
    PIDController _pid_controller {
        {},
        PidLabDefaults::kp,
        PidLabDefaults::ki,
        PidLabDefaults::kd
    };
    PitchModel _model {
        PidLabDefaults::elevator_effectiveness,
        PidLabDefaults::pitch_damping
    };

    // Rudimentary measurement errors
    WhiteNoise _measurement_noise {};
    float _measurement_bias {PidLabDefaults::sensor_bias};
};

#endif