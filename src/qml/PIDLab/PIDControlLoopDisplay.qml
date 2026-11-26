import QtQuick

import QtQuick.Controls
import QtQuick.Layouts

import "../BasicComponents" as BC
import "Popups" as PIDPopups

Item {
    id: root

    property var parameterDefaults: ({})

    property alias kp: pidControllerPopup.kp
    property alias ki: pidControllerPopup.ki
    property alias kd: pidControllerPopup.kd
    property alias setpointMagnitude: summingJunctionPopup.setpointMagnitude
    property alias pitchDamping: aircraftPitchModelPopup.pitchDamping
    property alias elevatorEffectiveness: aircraftPitchModelPopup.elevatorEffectiveness
    property alias sensorBias: sensorDisturbancePopup.sensorBias
    property alias measurementNoiseMagnitude: sensorDisturbancePopup.noiseMagnitude
    property alias measurementNoiseVariance: sensorDisturbancePopup.noiseVariance

    signal applyRequested()
    signal tuningGuideRequested()

    BC.TitledFrame {
        id: frame

        anchors.fill: parent
        title: "PID Control Loop"

        Item {
            id: diagram

            anchors.fill: parent

            readonly property real signalY: height * 0.44
            readonly property real feedbackY: height * 0.81
            readonly property real outputStartX: plantBlock.x + plantBlock.width
            readonly property real outputEndX: width * 0.98
            readonly property real outputMidX: (outputStartX + outputEndX) / 2

            PIDSignalArrow {
                startX: diagram.width * 0.04
                startY: summingJunction.y + summingJunction.height / 2
                endX: summingJunction.x
                endY: summingJunction.y + summingJunction.height / 2
            }

            PIDSignalArrow {
                startX: summingJunction.x + summingJunction.width
                startY: summingJunction.y + summingJunction.height / 2
                endX: pidBlock.x
                endY: pidBlock.y + pidBlock.height / 2
            }

            PIDSignalArrow {
                startX: pidBlock.x + pidBlock.width
                startY: pidBlock.y + pidBlock.height / 2
                endX: plantBlock.x
                endY: plantBlock.y + plantBlock.height / 2
            }

            PIDSignalArrow {
                startX: diagram.outputStartX
                startY: plantBlock.y + plantBlock.height / 2
                endX: diagram.outputEndX
                endY: diagram.signalY
            }

            PIDSignalArrow {
                startX: diagram.outputMidX
                startY: diagram.signalY
                bend1Enabled: true
                bend1X: diagram.outputMidX
                bend1Y: diagram.feedbackY
                endX: sensorDisturbanceJunction.x + sensorDisturbanceJunction.width
                endY: diagram.feedbackY
            }

            PIDSignalArrow {
                startX: sensorDisturbanceJunction.x
                startY: diagram.feedbackY
                bend1Enabled: true
                bend1X: summingJunction.x + summingJunction.width / 2
                bend1Y: diagram.feedbackY
                endX: summingJunction.x + summingJunction.width / 2
                endY: summingJunction.y + summingJunction.height
            }

            PIDSignalArrow {
                startX: sensorDisturbanceJunction.x + sensorDisturbanceJunction.width / 2
                startY: sensorDisturbanceLabel.y + sensorDisturbanceLabel.height
                endX: sensorDisturbanceJunction.x + sensorDisturbanceJunction.width / 2
                endY: sensorDisturbanceJunction.y
            }

            Text {
                x: diagram.width * 0.03
                y: diagram.height * 0.32
                width: diagram.width * 0.12
                text: "Setpoint\nr(t)"
                color: "#D6DEE8"
                font.pixelSize: Math.max(9, Math.min(12, diagram.width / 32))
                horizontalAlignment: Text.AlignHCenter
            }

            Rectangle {
                id: summingJunction

                x: diagram.width * 0.19 - width / 2
                y: diagram.signalY - height / 2
                width: Math.min(diagram.width * 0.1, diagram.height * 0.18)
                height: width
                radius: width / 2
                color: "#252A30"
                border.color: "#D6DEE8"
                border.width: 2

                HoverHandler {
                    id: summingJunctionHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: summingJunctionPopup.open()
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.12
                    text: "+"
                    color: "#FFFFFF"
                    font.pixelSize: Math.max(10, parent.width * 0.34)
                    font.bold: true
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.52
                    text: "−"
                    color: "#FFFFFF"
                    font.pixelSize: Math.max(10, parent.width * 0.34)
                    font.bold: true
                }

            }

            PIDPopups.SummingJunctionPopup {
                id: summingJunctionPopup
                parameterDefaults: root.parameterDefaults
                onApplyRequested: root.applyRequested()
            }

            Text {
                x: diagram.width * 0.245
                y: pitchLabel.y
                width: diagram.width * 0.07
                text: "e(t)"
                color: "#D6DEE8"
                font.pixelSize: Math.max(8, Math.min(11, diagram.width / 36))
                horizontalAlignment: Text.AlignHCenter
            }

            BC.DiagramBlock {
                id: pidBlock

                text: "PID Controller\nKp: " + root.kp.toFixed(2)
                        + "\nKi: " + root.ki.toFixed(2)
                        + "\nKd: " + root.kd.toFixed(2)

                x: diagram.width * 0.32
                y: diagram.signalY - height / 2
                width: diagram.width * 0.2
                height: diagram.height * 0.22
                color: "#173D5C"
                border.color: pidBlockHover.hovered ? "#64B5F6" : "#2196F3"
                border.width: 2
                onActivated: pidControllerPopup.open()

                HoverHandler {
                    id: pidBlockHover
                    cursorShape: Qt.PointingHandCursor
                }

            }

            PIDPopups.PIDControllerPopup {
                id: pidControllerPopup
                parameterDefaults: root.parameterDefaults
                onApplyRequested: root.applyRequested()
                onTuningGuideRequested: root.tuningGuideRequested()
            }

            Text {
                x: diagram.width * 0.56
                y: pitchLabel.y
                width: diagram.width * 0.09
                text: "u(t)"
                color: "#D6DEE8"
                font.pixelSize: Math.max(8, Math.min(11, diagram.width / 36))
                horizontalAlignment: Text.AlignHCenter
            }

            BC.DiagramBlock {
                id: plantBlock

                text: "Aircraft\nPitch Model"

                x: diagram.width * 0.65
                y: diagram.signalY - height / 2
                width: diagram.width * 0.2
                height: diagram.height * 0.22
                radius: 5
                color: "#303944"
                border.color: plantBlockHover.hovered ? "#CFD8DC" : "#90A4AE"
                border.width: 2
                onActivated: aircraftPitchModelPopup.open()

                HoverHandler {
                    id: plantBlockHover
                    cursorShape: Qt.PointingHandCursor
                }

            }

            PIDPopups.AircraftPitchModelPopup {
                id: aircraftPitchModelPopup
                parameterDefaults: root.parameterDefaults
                onApplyRequested: root.applyRequested()
            }

            Rectangle {
                id: sensorDisturbanceJunction

                x: diagram.width * 0.56 - width / 2
                y: diagram.feedbackY - height / 2
                width: Math.min(diagram.width * 0.1, diagram.height * 0.18)
                height: width
                radius: width / 2
                color: "#252A30"
                border.color: "#D6DEE8"
                border.width: 2

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: sensorDisturbancePopup.open()
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.12
                    text: "+"
                    color: "#FFFFFF"
                    font.pixelSize: Math.max(10, parent.width * 0.34)
                    font.bold: true
                }

            }

            PIDPopups.MeasurementErrorsPopup {
                id: sensorDisturbancePopup
                parameterDefaults: root.parameterDefaults
                onApplyRequested: root.applyRequested()
            }

            Text {
                id: sensorDisturbanceLabel

                x: diagram.width * 0.46
                y: diagram.height * 0.56
                width: diagram.width * 0.2
                height: diagram.height * 0.12
                text: "Sensor\nDisturbance"
                color: "#D6DEE8"
                font.pixelSize: Math.max(8, Math.min(10, diagram.width / 40))
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                id: pitchLabel

                x: diagram.outputMidX - width / 2
                y: diagram.signalY - height - diagram.height * 0.04
                width: diagram.width * 0.18
                text: "Pitch θ(t)"
                color: "#D6DEE8"
                font.pixelSize: Math.max(8, Math.min(11, diagram.width / 36))
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                x: diagram.width * 0.55
                y: diagram.height * 0.83
                width: diagram.width * 0.24
                text: "Negative feedback"
                color: "#AEBAC7"
                font.pixelSize: Math.max(8, Math.min(11, diagram.width / 36))
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                x: diagram.width * 0.2
                y: diagram.height * 0.94
                width: diagram.width * 0.6
                text: "Click a summing point or block for details and settings"
                color: "#AEBAC7"
                font.pixelSize: Math.max(8, Math.min(10, diagram.width / 40))
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}