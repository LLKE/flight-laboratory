import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../BasicComponents" as BC

Popup {
    id: root

    property var parameterDefaults: ({})
    property alias pitchDamping: pitchDampingSlider.value
    property alias elevatorEffectiveness: elevatorEffectivenessSlider.value
    property bool informationVisible: false

    signal applyRequested()

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(parent.width - 32, 720)
    height: Math.min(parent.height - 32, 480)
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
                text: "Inside the Aircraft Pitch Model"
                font.pixelSize: 17
                font.bold: true
            }

            Button {
                text: root.informationVisible ? "Controls" : "Information"
                onClicked: root.informationVisible = !root.informationVisible
            }

            Button {
                text: "Close"
                onClicked: root.close()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !root.informationVisible

            BC.LabelledSlider {
                id: pitchDampingSlider
                title: "Pitch damping"
                from: 0
                to: 2
                value: root.parameterDefaults.pitch_damping
                Layout.fillWidth: true
            }

            BC.LabelledSlider {
                id: elevatorEffectivenessSlider
                title: "Elevator effectiveness"
                from: 0
                to: 2
                value: root.parameterDefaults.elevator_effectiveness
                Layout.fillWidth: true
            }

            Item {
                Layout.fillHeight: true
            }

            Button {
                text: "Rerun"
                Layout.alignment: Qt.AlignRight
                onClicked: root.applyRequested()
            }
        }

        ScrollView {
            id: detailScroll

            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.informationVisible
            clip: true
            contentWidth: availableWidth

            ColumnLayout {
                width: detailScroll.availableWidth
                spacing: 12

                Label {
                    Layout.fillWidth: true
                    text: "The controller output drives the elevator input. The model calculates acceleration, then updates pitch rate and pitch angle in sequence."
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 90
                        Layout.preferredHeight: 142
                        radius: 6
                        color: "#252A30"
                        border.color: "#D6DEE8"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Label {
                                Layout.fillWidth: true
                                text: "Elevator input"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "δeₖ = uₖ"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Label {
                        text: "→"
                        font.pixelSize: 22
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 105
                        Layout.preferredHeight: 142
                        radius: 6
                        color: "#303944"
                        border.color: "#90A4AE"
                        border.width: 2

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Label {
                                Layout.fillWidth: true
                                text: "Pitch acceleration"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "αₖ = K · δeₖ − D · qₖ₋₁"
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Label {
                        text: "→"
                        font.pixelSize: 22
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 105
                        Layout.preferredHeight: 142
                        radius: 6
                        color: "#303944"
                        border.color: "#90A4AE"
                        border.width: 2

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Label {
                                Layout.fillWidth: true
                                text: "Pitch rate"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "qₖ = qₖ₋₁ + αₖ · Δt"
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Label {
                        text: "→"
                        font.pixelSize: 22
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 105
                        Layout.preferredHeight: 142
                        radius: 6
                        color: "#303944"
                        border.color: "#90A4AE"
                        border.width: 2

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Label {
                                Layout.fillWidth: true
                                text: "Pitch angle"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "θₖ = θₖ₋₁ + qₖ · Δt"
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "The angle update uses the newly calculated pitch rate (semi-implicit Euler integration)."
                    wrapMode: Text.WordWrap
                    color: "#AEBAC7"
                }
            }
        }
    }
}