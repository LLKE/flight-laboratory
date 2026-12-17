#include <QtTest>

#include <cmath>

#include "adapters/pid_lab_adapter.h"

class TestPidLabAdapter : public QObject
{
    Q_OBJECT

private slots:
    void forwardsValidParametersAndUpdatesModelProperties()
    {
        PidLabAdapter adapter;
        QSignalSpy modelParamsChangedSpy(&adapter, &PidLabAdapter::modelParamsChanged);
        QSignalSpy controllerErrorSpy(
            &adapter, &PidLabAdapter::controllerConfigurationError);
        QVERIFY(modelParamsChangedSpy.isValid());
        QVERIFY(controllerErrorSpy.isValid());

        QVERIFY(adapter.setControllerParams(
            {{"kp", 1.2}, {"ki", 0.03}, {"kd", 0.2}}));
        QVERIFY(adapter.setModelParams(
            {{"pitch_damping", 0.75}, {"elevator_effectiveness", 0.6}}));

        QCOMPARE(adapter.pitchDamping(), 0.75);
        QCOMPARE(adapter.elevatorEffectiveness(), 0.6);
        QCOMPARE(modelParamsChangedSpy.count(), 1);
        QCOMPARE(controllerErrorSpy.count(), 0);
    }

    void rejectsInvalidControllerParametersWithErrorSignal()
    {
        PidLabAdapter adapter;
        QSignalSpy errorSpy(&adapter, &PidLabAdapter::controllerConfigurationError);
        QVERIFY(errorSpy.isValid());

        QVERIFY(!adapter.setControllerParams({{"kp", QStringLiteral("not a number")}}));
        QCOMPARE(errorSpy.count(), 1);
        QVERIFY(!errorSpy.constFirst().at(0).toString().isEmpty());

        QVERIFY(!adapter.setControllerParams(
            {{"kp", 1.0}, {"ki", 0.0}, {"kd", 0.0}, {"unsupported", 1.0}}));
        QCOMPARE(errorSpy.count(), 2);
        QVERIFY(errorSpy.constLast().at(0).toString().contains(QStringLiteral("Unsupported")));
    }

    void rejectsInvalidModelAndScenarioParametersWithoutChangingModelProperties()
    {
        PidLabAdapter adapter;
        QSignalSpy modelErrorSpy(&adapter, &PidLabAdapter::modelConfigurationError);
        QSignalSpy scenarioErrorSpy(&adapter, &PidLabAdapter::scenarioConfigurationError);
        QVERIFY(modelErrorSpy.isValid());
        QVERIFY(scenarioErrorSpy.isValid());

        const double originalDamping = adapter.pitchDamping();
        const double originalEffectiveness = adapter.elevatorEffectiveness();
        QVERIFY(!adapter.setModelParams({{"pitch_damping", 0.8}}));
        QCOMPARE(modelErrorSpy.count(), 1);
        QCOMPARE(adapter.pitchDamping(), originalDamping);
        QCOMPARE(adapter.elevatorEffectiveness(), originalEffectiveness);

        QVERIFY(!adapter.configureScenario({{"magnitude", QStringLiteral("bad")}}));
        QCOMPARE(scenarioErrorSpy.count(), 1);
        QVERIFY(!scenarioErrorSpy.constFirst().at(0).toString().isEmpty());
    }

    void rejectsUnknownTypesAndLeavesCurrentTypesUnchanged()
    {
        PidLabAdapter adapter;
        QSignalSpy controllerErrorSpy(
            &adapter, &PidLabAdapter::controllerConfigurationError);
        QSignalSpy scenarioErrorSpy(&adapter, &PidLabAdapter::scenarioConfigurationError);
        QVERIFY(controllerErrorSpy.isValid());
        QVERIFY(scenarioErrorSpy.isValid());

        adapter.setControlLoopType(QStringLiteral("unknown"));
        adapter.setScenarioType(QStringLiteral("unknown"));

        QCOMPARE(adapter.controlLoopType(), QStringLiteral("pid"));
        QCOMPARE(adapter.scenarioType(), QStringLiteral("pitch-step"));
        QCOMPARE(controllerErrorSpy.count(), 1);
        QCOMPARE(scenarioErrorSpy.count(), 1);
    }

    void publishesSteppedStateAndResetThroughQtSignals()
    {
        PidLabAdapter adapter;
        QSignalSpy steppedSpy(&adapter, &FlightLabAdapter::engineStepped);
        QSignalSpy resetSpy(&adapter, &FlightLabAdapter::engineReset);
        QSignalSpy setpointSpy(&adapter, &PidLabAdapter::setpointChanged);
        QSignalSpy responseSpy(&adapter, &PidLabAdapter::responseChanged);
        QVERIFY(steppedSpy.isValid());
        QVERIFY(resetSpy.isValid());
        QVERIFY(setpointSpy.isValid());
        QVERIFY(responseSpy.isValid());

        adapter.setDt(0.001);
        QTRY_VERIFY_WITH_TIMEOUT(steppedSpy.count() > 0, 1000);
        adapter.setDt(60.0);

        QVERIFY(std::abs(adapter.setpoint() - 30.0) < 1e-6);
        QVERIFY(std::isfinite(adapter.response()));
        QCOMPARE(setpointSpy.constLast().at(0).toDouble(), adapter.setpoint());
        QCOMPARE(responseSpy.constLast().at(0).toDouble(), adapter.response());

        adapter.restartEngine();

        QCOMPARE(resetSpy.count(), 1);
        QCOMPARE(adapter.setpoint(), 0.0);
        QCOMPARE(adapter.response(), 0.0);
        QCOMPARE(adapter.controlEffort(), 0.0);
        QCOMPARE(adapter.accumulatedControlEffort(), 0.0);
        QCOMPARE(setpointSpy.constLast().at(0).toDouble(), 0.0);
        QCOMPARE(responseSpy.constLast().at(0).toDouble(), 0.0);
    }
};

QTEST_GUILESS_MAIN(TestPidLabAdapter)

#include "test_pid_lab_adapter.moc"
