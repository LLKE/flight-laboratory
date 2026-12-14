#include <QtTest>

#include <cmath>
#include <string>

#include "control/loops/pid_control_loop.h"

namespace
{
constexpr double timeStep = 0.01;

bool configureStableLoop(pidControlLoop &loop, std::string &error)
{
    return loop.updateControllerParams(
               {{"kp", 1.5}, {"ki", 0.05}, {"kd", 0.4}}, error)
        && loop.updateModelParams(
               {{"pitch_damping", 0.5}, {"elevator_effectiveness", 0.45}}, error);
}
}

class TestPidControlLoop : public QObject
{
    Q_OBJECT

private slots:
    void firstResponseFollowsSetpointDirection()
    {
        pidControlLoop positiveLoop;
        pidControlLoop negativeLoop;
        std::string error;
        QVERIFY2(configureStableLoop(positiveLoop, error), error.c_str());
        QVERIFY2(configureStableLoop(negativeLoop, error), error.c_str());

        const float positiveResponse = positiveLoop.update(1.0f, timeStep);
        const float negativeResponse = negativeLoop.update(-1.0f, timeStep);

        QVERIFY(positiveLoop.controlCommand() > 0.0f);
        QVERIFY(positiveResponse > 0.0f);
        QVERIFY(negativeLoop.controlCommand() < 0.0f);
        QVERIFY(negativeResponse < 0.0f);
    }

    void tracksConstantSetpoint()
    {
        pidControlLoop loop;
        std::string error;
        QVERIFY2(configureStableLoop(loop, error), error.c_str());

        float response = 0.0f;
        for (int step = 0; step < 2000; ++step) {
            response = loop.update(5.0f, timeStep);
        }

        QVERIFY(std::abs(response - 5.0f) < 0.1f);
        QVERIFY(std::abs(loop.controlCommand()) < 0.05f);
    }

    void reversesResponseWhenSetpointChangesDirection()
    {
        pidControlLoop loop;
        std::string error;
        QVERIFY2(configureStableLoop(loop, error), error.c_str());

        float response = 0.0f;
        for (int step = 0; step < 1000; ++step) {
            response = loop.update(5.0f, timeStep);
        }
        QVERIFY(response > 0.0f);

        const float responseAfterReversal = loop.update(-5.0f, timeStep);
        QVERIFY(loop.controlCommand() < 0.0f);
        QVERIFY(responseAfterReversal < response);

        for (int step = 1; step < 2000; ++step) {
            response = loop.update(-5.0f, timeStep);
        }
        QVERIFY(std::abs(response - (-5.0f)) < 0.1f);
    }

    void resetMatchesFreshLoop()
    {
        pidControlLoop usedLoop;
        pidControlLoop freshLoop;
        std::string error;
        QVERIFY2(configureStableLoop(usedLoop, error), error.c_str());
        QVERIFY2(configureStableLoop(freshLoop, error), error.c_str());

        for (int step = 0; step < 250; ++step) {
            usedLoop.update(5.0f, timeStep);
        }
        usedLoop.reset();

        const float resetResponse = usedLoop.update(1.0f, timeStep);
        const float freshResponse = freshLoop.update(1.0f, timeStep);

        QVERIFY(std::abs(resetResponse - freshResponse) < 1e-6f);
        QVERIFY(std::abs(usedLoop.controlCommand() - freshLoop.controlCommand()) < 1e-6f);
    }
};

QTEST_APPLESS_MAIN(TestPidControlLoop)

#include "test_pid_control_loop.moc"
