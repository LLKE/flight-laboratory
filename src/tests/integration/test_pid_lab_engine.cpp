#include <QtTest>

#include <cmath>
#include <limits>
#include <string>

#include "flight_lab_engine/pid_lab_engine.h"

namespace
{
bool configureEngine(PidLabEngine &engine,
                    const ControlLoopParams &controllerParams,
                    const ControlModelParams &modelParams,
                    double scenarioMagnitude,
                    std::string &error)
{
    return engine.setControllerParams(controllerParams, error)
        && engine.setModelParams(modelParams, error)
        && engine.configureScenario({{"magnitude", scenarioMagnitude}}, error);
}

bool statesMatch(const PidLabState &left, const PidLabState &right)
{
    constexpr double tolerance = 1e-6;
    return std::abs(left.response - right.response) < tolerance
        && std::abs(left.setpoint - right.setpoint) < tolerance
        && std::abs(left.controlEffort - right.controlEffort) < tolerance
        && std::abs(left.accumulatedControlEffort - right.accumulatedControlEffort) < tolerance
        && std::abs(left.overshoot - right.overshoot) < tolerance
        && std::abs(left.settlingTime - right.settlingTime) < tolerance
        && std::abs(left.steadyStateError - right.steadyStateError) < tolerance
        && left.metricsChanged == right.metricsChanged
        && left.attitudeValid == right.attitudeValid;
}
}

class TestPidLabEngine : public QObject
{
    Q_OBJECT

private slots:
    void firstStepPropagatesScenarioAndControlLoopState()
    {
        PidLabEngine engine;
        std::string error;
        const ControlLoopParams controllerParams {
            {"kp", 0.1}, {"ki", 0.0}, {"kd", 0.0}
        };
        const ControlModelParams modelParams {
            {"pitch_damping", 0.5}, {"elevator_effectiveness", 0.45}
        };
        QVERIFY2(configureEngine(engine, controllerParams, modelParams, 10.0, error),
                 error.c_str());

        engine.step(0.1);
        const PidLabState state = engine.state();

        QVERIFY(std::abs(state.setpoint - 10.0) < 1e-6);
        QVERIFY(std::abs(state.response - 0.0045) < 1e-6);
        QVERIFY(std::abs(state.controlEffort - 1.0) < 1e-6);
        QVERIFY(std::abs(state.accumulatedControlEffort - 0.1) < 1e-6);
        QVERIFY(state.metricsChanged);
        QVERIFY(state.attitudeValid);
    }

    void scenarioConfigurationChangesSetpointAndRejectsInvalidSettings()
    {
        PidLabEngine engine;
        std::string error;
        QVERIFY(engine.configureScenario({{"magnitude", 7.0}}, error));

        engine.step(0.01);
        QCOMPARE(engine.state().setpoint, 7.0);

        error.clear();
        QVERIFY(!engine.configureScenario({{"unknown", 12.0}}, error));
        QVERIFY(!error.empty());

        engine.step(0.01);
        QCOMPARE(engine.state().setpoint, 7.0);
    }

    void rejectedControllerAndModelParametersDoNotChangeBehavior()
    {
        PidLabEngine testedEngine;
        PidLabEngine referenceEngine;
        std::string error;
        const ControlLoopParams controllerParams {
            {"kp", 1.5}, {"ki", 0.05}, {"kd", 0.4}
        };
        const ControlModelParams modelParams {
            {"pitch_damping", 0.5}, {"elevator_effectiveness", 0.45}
        };
        QVERIFY(configureEngine(testedEngine, controllerParams, modelParams, 5.0, error));
        QVERIFY(configureEngine(referenceEngine, controllerParams, modelParams, 5.0, error));

        error.clear();
        QVERIFY(!testedEngine.setControllerParams(
            {{"kp", 10.0}, {"ki", 0.0}, {"kd", 0.0}, {"unknown", 1.0}}, error));
        QVERIFY(!error.empty());

        error.clear();
        QVERIFY(!testedEngine.setModelParams(
            {{"pitch_damping", 0.5},
             {"elevator_effectiveness", std::numeric_limits<double>::infinity()}},
            error));
        QVERIFY(!error.empty());

        testedEngine.step(0.01);
        referenceEngine.step(0.01);
        QVERIFY(statesMatch(testedEngine.state(), referenceEngine.state()));
    }

    void closedLoopUpdatesResponseMetrics()
    {
        PidLabEngine engine;
        std::string error;
        const ControlLoopParams controllerParams {
            {"kp", 1.5}, {"ki", 0.05}, {"kd", 0.4}
        };
        const ControlModelParams modelParams {
            {"pitch_damping", 0.5}, {"elevator_effectiveness", 0.45}
        };
        QVERIFY(configureEngine(engine, controllerParams, modelParams, 5.0, error));

        for (int step = 0; step < 2000; ++step) {
            engine.step(0.01);
        }

        const PidLabState state = engine.state();
        QVERIFY(std::abs(state.response - state.setpoint) < 0.1);
        QVERIFY(state.overshoot > 0.0);
        QVERIFY(state.settlingTime > 0.0);
        QVERIFY(std::abs(state.steadyStateError) < 0.1);
        QVERIFY(state.accumulatedControlEffort > 0.0);
        QVERIFY(state.attitudeValid);
    }

    void resetRestoresFreshSimulationState()
    {
        PidLabEngine engine;
        PidLabEngine freshEngine;
        std::string error;
        const ControlLoopParams controllerParams {
            {"kp", 1.5}, {"ki", 0.05}, {"kd", 0.4}
        };
        const ControlModelParams modelParams {
            {"pitch_damping", 0.5}, {"elevator_effectiveness", 0.45}
        };
        QVERIFY(configureEngine(engine, controllerParams, modelParams, 5.0, error));
        QVERIFY(configureEngine(freshEngine, controllerParams, modelParams, 5.0, error));

        for (int step = 0; step < 1000; ++step) {
            engine.step(0.01);
        }
        engine.reset();

        const PidLabState resetState = engine.state();
        QCOMPARE(resetState.response, 0.0);
        QCOMPARE(resetState.setpoint, 0.0);
        QCOMPARE(resetState.controlEffort, 0.0);
        QCOMPARE(resetState.accumulatedControlEffort, 0.0);
        QCOMPARE(resetState.overshoot, 0.0);
        QCOMPARE(resetState.settlingTime, 0.0);
        QCOMPARE(resetState.steadyStateError, 0.0);
        QVERIFY(resetState.metricsChanged);

        engine.step(0.01);
        freshEngine.step(0.01);
        QVERIFY(statesMatch(engine.state(), freshEngine.state()));
    }
};

QTEST_APPLESS_MAIN(TestPidLabEngine)

#include "test_pid_lab_engine.moc"
