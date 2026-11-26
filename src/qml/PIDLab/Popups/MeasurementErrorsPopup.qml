import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../../BasicComponents" as BC

Popup {
    id: root

    property var parameterDefaults: ({})
    property alias sensorBias: sensorBiasSlider.value
    property alias noiseMagnitude: noiseMagnitudeSlider.value
    property alias noiseVariance: noiseVarianceSlider.value

    signal applyRequested()

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(parent.width - 32, 600)
    height: Math.min(parent.height - 32, 420)
    padding: 16
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: Rectangle {
        color: "#262626"
        border.color: "#666666"
        radius: 4
    }

    contentItem: ColumnLayout {
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true
                text: "Sensor Disturbance"
                font.pixelSize: 17
                font.bold: true
            }

            Button {
                text: "Close"
                onClicked: root.close()
            }
        }

        Label {
            Layout.fillWidth: true
            text: "Measured pitch = true pitch + bias + magnitude × Gaussian noise (variance)."
            wrapMode: Text.WordWrap
        }

        BC.LabelledSlider {
            id: sensorBiasSlider
            title: "Sensor bias"
            unit: "°"
            decimals: 2
            from: -10
            to: 10
            stepSize: 0.1
            value: root.parameterDefaults.sensor_bias
            Layout.fillWidth: true
        }

        BC.LabelledSlider {
            id: noiseMagnitudeSlider
            title: "Measurement noise magnitude"
            decimals: 2
            from: 0
            to: 2.5
            stepSize: 0.1
            value: root.parameterDefaults.measurement_noise_magnitude
            Layout.fillWidth: true
        }

        BC.LabelledSlider {
            id: noiseVarianceSlider
            title: "Measurement noise variance"
            decimals: 2
            from: 0
            to: 10
            stepSize: 0.1
            value: root.parameterDefaults.measurement_noise_variance
            Layout.fillWidth: true
        }

        Button {
            text: "Rerun"
            Layout.alignment: Qt.AlignRight
            onClicked: root.applyRequested()
        }
    }
}
