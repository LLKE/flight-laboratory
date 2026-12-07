# Architecture

Flight Laboratory is a Qt Quick application with a QML front end and a C++ simulation back end. QML presents presets and displays their state. The back end advances each preset's simulation and supplies the state shown by the UI.

## Conceptual architecture

The UI presents a selection of presets. Each preset has its own UI, adapter, and engine: the adapter translates UI actions and configuration into engine requests, then exposes engine state and events in a form that preset's UI can use. The engine coordinates the pure C++ components required by that preset.

```mermaid
flowchart TD
    UI["User Interface"] --> Selection["Preset Selection"]

    Selection --> PresetAUI["Preset A UI"]
    PresetAUI -->|"actions and configuration"| PresetAAdapter["Preset A Adapter"]
    PresetAAdapter -->|"translated requests"| PresetAEngine["Preset A Engine"]
    PresetAEngine -->|"references and coordinates"| PresetAComponents["Pure C++ components<br/>required by Preset A"]
    PresetAComponents -.->|"results"| PresetAEngine
    PresetAEngine -.->|"state and events"| PresetAAdapter
    PresetAAdapter -.->|"UI-ready data and notifications"| PresetAUI

    Selection --> PresetBUI["Preset B UI"]
    PresetBUI -->|"actions and configuration"| PresetBAdapter["Preset B Adapter"]
    PresetBAdapter -->|"translated requests"| PresetBEngine["Preset B Engine"]
    PresetBEngine -->|"references and coordinates"| PresetBComponents["Pure C++ components<br/>required by Preset B"]
    PresetBComponents -.->|"results"| PresetBEngine
    PresetBEngine -.->|"state and events"| PresetBAdapter
    PresetBAdapter -.->|"UI-ready data and notifications"| PresetBUI
```

## Current structure

The application currently contains the PID Lab preset. `Main.qml` provides the preset selector and loads the PID Lab UI. The UI creates a `PidLabAdapter`, which owns a `PidLabEngine`. The adapter is the QML-facing boundary; the engine coordinates the simulation.

```mermaid
flowchart LR
    Main["Main.qml<br/>preset selection"] --> PIDLab["PIDLab.qml<br/>PID Lab UI"]
    PIDLab -->|"properties, invokable methods,<br/>signals"| PidLabAdapter["PidLabAdapter"]
    PidLabAdapter -. "derives from" .-> FlightLabAdapter["FlightLabAdapter<br/>timer and engine lifecycle"]
    FlightLabAdapter -->|"owns; calls step(dt) / reset()"| PidLabEngine["PidLabEngine"]
    PidLabEngine --> Scenario["Scenario<br/>PitchStepScenario"]
    Scenario --> Pilot["PitchStepPilot"]
    PidLabEngine --> Loop["ControlLoop<br/>pidControlLoop"]
    Loop --> Controller["PIDController"]
    Loop --> Model["PitchModel"]
    PidLabEngine --> Metrics["ResponseMetrics"]
    PidLabEngine -->|"published state"| PidLabAdapter
    PidLabAdapter -->|"property notifications"| PIDLab
```

`FlightLabAdapter` is the common Qt object that owns an engine through the `FlightLabEngine` interface. It runs a `QTimer`, calls `step(dt)` on each timeout, and provides reset/restart behavior. Its default timestep is `0.01` seconds. `PidLabAdapter` derives from it, constructs a `PidLabEngine`, exposes PID Lab values and operations to QML, and translates between QML values and the engine's C++ parameter types. It also emits property-change notifications and configuration errors.

`PidLabEngine` implements the engine interface for PID Lab. It owns a control loop, a scenario, and response metrics. It maintains the preset's current response, setpoint, control effort, accumulated effort, and response metrics.

## Simulation update flow

The following diagram shows one timer-driven update. State and configuration changes travel in both directions across the adapter boundary, while the control calculation runs in C++.

```mermaid
sequenceDiagram
    participant UI as PIDLab.qml
    participant Adapter as PidLabAdapter
    participant Timer as FlightLabAdapter timer
    participant Engine as PidLabEngine
    participant Scenario as Pitch-step scenario
    participant ControlLoop as pidControlLoop
    participant PID as PIDController
    participant Model as PitchModel

    Timer->>Engine: step(dt)
    Engine->>Scenario: advance(dt)
    Scenario-->>Engine: reference and optional reference-change event
    Engine->>ControlLoop: update(reference, dt)
    ControlLoop->>Model: getPrevValue()
    Model-->>ControlLoop: previous pitch measurement
    ControlLoop->>PID: getControlCommand(reference, measurement, dt)
    PID-->>ControlLoop: control command
    ControlLoop->>Model: getValue(control command, dt)
    Model-->>ControlLoop: updated pitch response
    ControlLoop-->>Engine: response
    Engine->>Engine: update state, effort, and response metrics
    Engine-->>Adapter: step returns
    Adapter->>Engine: state()
    Engine-->>Adapter: PidLabState
    Adapter-->>UI: property notifications and values
```

For each update, `PidLabEngine` advances the scenario to obtain the reference, then passes that reference and `dt` to the control loop. `pidControlLoop` reads the pitch model's previous value as the measurement, asks the PID controller for a command, and applies that command to the model. The resulting pitch is returned to the engine. The engine tracks control effort and observes the response for metrics. The adapter publishes the resulting values; the QML UI uses them for the artificial horizon, graph, and telemetry displays.

The adapter also passes user changes in the other direction. For example, PID Lab sends controller gains, pitch-model parameters, and scenario settings through `PidLabAdapter`. The adapter converts and validates these inputs before forwarding them to `PidLabEngine`; errors are exposed as adapter signals. Resetting the engine resets the loop, scenario, and response metrics.

## Extension points

The code separates the UI boundary, engine orchestration, scenario generation, and control-loop implementation so that the project can be expanded. New adapters can provide a QML-facing interface for an engine. New engines can implement `FlightLabEngine` and coordinate the logic for another preset. A new preset can also add its QML UI and connect it to the appropriate adapter and engine.

The control side has further interfaces: `ControlLoop` defines the engine-facing loop contract, and `Scenario` defines the reference-generation contract. A new control loop can combine a controller and model appropriate to its use; a new scenario can provide another reference signal. These are extension points, not automatic discovery mechanisms: new QML types, engines, loop types, or scenarios must be registered or wired into the relevant application code. At present, PID Lab constructs `PidLabEngine` directly in `PidLabAdapter`, and `ScenarioFactory` creates the supported scenario type.

See [Components](components.md) for a summary of the current UI and back-end components.
