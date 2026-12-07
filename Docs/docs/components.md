# Components

Flight Laboratory is divided into a QML UI and a C++ back end. The UI talks to the back end through adapters; engines coordinate preset behavior, and control loops perform the control calculation. See [Architecture](architecture.md) for diagrams of the component structure and update flow.

## UI

### Main window and preset

`src/qml/Main.qml` contains the application window, preset selector, and loader. The current implemented preset is PID Lab, whose UI is in `src/qml/PIDLab/PIDLab.qml`.

### PID Lab displays

The PID Lab UI uses the back-end values exposed by `PidLabAdapter`:

- `src/qml/ArtificialHorizion.qml` displays pitch and roll attitude. PID Lab supplies the simulated pitch response, a roll value of zero, and an attitude-validity flag.
- `src/qml/BasicComponents/TelemetryDisplay.qml` displays a titled numeric value with a unit and configurable decimal precision. PID Lab uses it for pitch, response metrics, and control effort.

Other reusable QML pieces, including labelled sliders, titled frames, and PID Lab popups, are under `src/qml/BasicComponents` and `src/qml/PIDLab`.

## Back End

### Adapters

`FlightLabAdapter` (`src/adapters/flight_lab_adapter.h`) is the common Qt-facing base. It owns a `FlightLabEngine`, advances it on a timer, and provides timestep and restart behavior. `PidLabAdapter` (`src/adapters/pid_lab_adapter.h`) supplies the PID Lab interface to QML: it exposes simulation state as properties, accepts parameter changes through invokable methods, translates QML values to C++ types, and reports configuration errors through signals.

### Engines

`FlightLabEngine` (`src/flight_lab_engine/flight_lab_engine.h`) defines the `step(dt)` and `reset()` contract. `PidLabEngine` (`src/flight_lab_engine/pid_lab_engine.h`) implements it for PID Lab. It coordinates the scenario and control loop, records the current simulation state, and updates response metrics.

### Scenarios and virtual pilots

The engine asks a `Scenario` (`src/flight_lab_engine/scenario.h`) for a reference on each step. `ScenarioFactory` currently creates `PitchStepScenario`, which uses `PitchStepPilot` to generate the pitch setpoint. The scenario also reports reference changes for response-metric tracking.

### Control loops, controllers, and models

`ControlLoop` (`src/control/loops/control_loop.h`) defines the interface used by the engine. PID Lab currently uses `pidControlLoop` (`src/control/loops/pid_control_loop.h`), which contains both a `PIDController` and a `PitchModel`.

On each loop update, the loop reads the model's previous pitch as the measurement. The PID controller compares it with the scenario reference and computes a control command. The loop applies that command to the pitch model and returns the model's new pitch response to the engine.

`PIDController` (`src/control/controllers/pid.h`) computes a discrete PID command from the setpoint, measurement, and timestep. `PitchModel` (`src/models/pitch_model.h`) updates the simulated pitch and pitch rate from the control command, elevator effectiveness, and pitch damping.

### Response metrics

`ResponseMetrics` observes reference changes and the resulting response to provide overshoot, settling-time, and steady-state-error values. The engine includes these values in the state published through the adapter.

## Extending the components

The adapter, engine, scenario, and control-loop interfaces are extension points for future work. A new preset can add its QML UI and an adapter/engine pair; an engine can implement `FlightLabEngine`, and new control-loop or scenario implementations can be wired into the engine. These additions require explicit registration or selection in the application code; they are not discovered automatically. The current PID Lab adapter constructs `PidLabEngine` directly, and the current scenario factory supports the pitch-step scenario.
