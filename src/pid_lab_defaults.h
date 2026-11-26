#ifndef PID_LAB_DEFAULTS_H
#define PID_LAB_DEFAULTS_H

namespace PidLabDefaults {

inline constexpr float kp = 1.5f;
inline constexpr float ki = 0.05f;
inline constexpr float kd = 0.4f;
inline constexpr float setpoint_magnitude = 45.0f;
inline constexpr float pitch_damping = 0.5f;
inline constexpr float elevator_effectiveness = 0.45f;
inline constexpr float sensor_bias = 0.0f;
inline constexpr float measurement_noise_magnitude = 0.2f;
inline constexpr float measurement_noise_variance = 5.0f;

}

#endif // PID_LAB_DEFAULTS_H
