#include <QtTest>

#include "control/controllers/pid.h"

class TestPidController : public QObject{
    Q_OBJECT

private slots:
    void appliesProportionalGain()
    {
        PIDController controller({}, 2.0f, 0.0f, 0.0f);

        const float command = controller.getControlCommand(3.0f, 1.0f, 0.1f);

        QCOMPARE(command, 4.0f);
    }

    void appliesIntegralGain() 
    {
        PIDController controller({}, 0.0f, 1.0f, 0.0f);

        const float command = controller.getControlCommand(3.0f, 2.0f, 0.1f);

        QCOMPARE(command, 0.1f);
    }

    void performsIntegration() 
    {
        PIDController controller({}, 0.0f, 1.0f, 0.0f);
        // for i = 1 : 3 ...

        const float command_1 = controller.getControlCommand(3.0f, 2.0f, 0.1f);
        const float command_2 = controller.getControlCommand(3.0f, 2.0f, 0.1f);
        const float command_3 = controller.getControlCommand(3.0f, 2.0f, 0.1f);

        QCOMPARE(command_3, 0.3f);
    }

    void appliesDerivativeGain() 
    {
        PIDController controller({}, 0.0f, 0.0f, 0.1f);
        const float command = controller.getControlCommand(3.0f, 2.0f, 0.1f);
        // const float command = controller.getControlCommand(3.0f, 2.5f, 0.1f)

        QCOMPARE(command, 1.0f);
    }

    void appliesDerivativeGainOverTime() 
    {
        PIDController controller({}, 0.0f, 0.0f, 0.1f);
        
        // used only to generate an _error_prev in the controller 
        const float command_prev = controller.getControlCommand(3.0f, 2.0f, 0.1f);
        const float command = controller.getControlCommand(3.0f, 2.5f, 0.1f);

        QCOMPARE(command, -0.5f);
    }

    void resetClearsState()
    {
        PIDController controller({}, 2.0f, 1.0f, 1.0f);

        const float command_prev = controller.getControlCommand(3.0f, 2.0f, 0.1f);
        const float command = controller.getControlCommand(3.0f, 2.5f, 0.1f);

        controller.reset();

        const float command_after_reset = controller.getControlCommand(3.0f, 1.0f, 0.1f); // cmd = 2 * 2 + 1 * 0.2 + 1.0 * 2 / 0.1 = 24.2

        QCOMPARE(command_after_reset, 24.2f);
    }

};
QTEST_APPLESS_MAIN(TestPidController)

#include "test_core.moc"