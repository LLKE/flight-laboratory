#include <QtTest>

#include <cmath>

#include "models/pitch_model.h"

class TestPitchModel : public QObject
{
    Q_OBJECT

private slots:
    void calculatesPitchAcrossTimesteps()
    {
        PitchModel model(2.0f, 0.5f);

        const double firstPitch = model.getValue(1.0f, 0.1f);
        const double secondPitch = model.getValue(1.0f, 0.1f);

        QVERIFY(std::abs(firstPitch - 0.02) < 1e-5);
        QVERIFY(std::abs(secondPitch - 0.059) < 1e-5);
    }

    void resetClearsPitchAndPitchRate()
    {
        PitchModel model(2.0f, 0.5f);
        model.getValue(1.0f, 0.1f);
        model.getValue(1.0f, 0.1f);

        model.reset();

        QCOMPARE(model.getPrevValue(), 0.0);

        const double pitchAfterReset = model.getValue(1.0f, 0.1f);
        QVERIFY(std::abs(pitchAfterReset - 0.02) < 1e-5);
    }

    void zeroInputFromRestKeepsPitchAtZero()
    {
        PitchModel model(2.0f, 0.5f);

        const double pitch = model.getValue(0.0f, 0.1f);

        QCOMPARE(pitch, 0.0);
    }

    void negativeInputProducesNegativePitch()
    {
        PitchModel model(2.0f, 0.5f);

        const double pitch = model.getValue(-1.0f, 0.1f);

        QVERIFY(std::abs(pitch - (-0.02)) < 1e-5);
    }

    void dampingSlowsPitchRate()
    {
        PitchModel model(2.0f, 0.5f);

        const double pitchAfterInput = model.getValue(1.0f, 0.1f);
        const double pitchAfterInputStops = model.getValue(0.0f, 0.1f);

        QVERIFY(std::abs(pitchAfterInput - 0.02) < 1e-5);
        QVERIFY(std::abs(pitchAfterInputStops - 0.039) < 1e-5);
    }

    void zeroDampingKeepsPitchRateConstantWithoutInput()
    {
        PitchModel model(2.0f, 0.0f);

        const double pitchAfterInput = model.getValue(1.0f, 0.1f);
        const double pitchAfterInputStops = model.getValue(0.0f, 0.1f);

        QVERIFY(std::abs(pitchAfterInput - 0.02) < 1e-5);
        QVERIFY(std::abs(pitchAfterInputStops - 0.04) < 1e-5);
    }

    void resetRetainsModelParameters()
    {
        PitchModel model(2.0f, 0.5f);
        model.getValue(1.0f, 0.1f);

        model.reset();

        QCOMPARE(model.elevatorEffectiveness(), 2.0f);
        QCOMPARE(model.pitchDamping(), 0.5f);
        QVERIFY(std::abs(model.getValue(1.0f, 0.1f) - 0.02) < 1e-5);
        QVERIFY(std::abs(model.getValue(0.0f, 0.1f) - 0.039) < 1e-5);
    }
};

QTEST_APPLESS_MAIN(TestPitchModel)

#include "test_pitch_model.moc"
