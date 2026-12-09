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
};

QTEST_APPLESS_MAIN(TestPidController)

#include "test_core.moc"