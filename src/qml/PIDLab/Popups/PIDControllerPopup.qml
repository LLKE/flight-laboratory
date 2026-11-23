import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: root

    property real kp: 1.5
    property real ki: 0.05
    property real kd: 0.4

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
                text: "Inside the PID Controller"
                font.pixelSize: 17
                font.bold: true
            }

            Button {
                text: "Close"
                onClicked: root.close()
            }
        }

        ScrollView {
            id: detailScroll

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth

            ColumnLayout {
                width: detailScroll.availableWidth
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        text: "The error is split into three parallel paths. Their outputs are added to form the control command."
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: [
                                {
                                    name: "Proportional",
                                    gain: "Kp = " + root.kp.toFixed(2),
                                    equation: "Pₖ = Kp · eₖ",
                                    color: "#173D5C",
                                    border: "#2196F3"
                                },
                                {
                                    name: "Integral",
                                    gain: "Ki = " + root.ki.toFixed(2),
                                    equation: "Iₖ = Iₖ₋₁ + eₖ · Δt",
                                    color: "#254D3A",
                                    border: "#66BB6A"
                                },
                                {
                                    name: "Derivative",
                                    gain: "Kd = " + root.kd.toFixed(2),
                                    equation: "Dₖ = Kd · (eₖ − eₖ₋₁) / Δt",
                                    color: "#59411F",
                                    border: "#FFB74D"
                                }
                            ]

                            delegate: Rectangle {
                                required property var modelData

                                Layout.fillWidth: true
                                Layout.minimumWidth: 100
                                Layout.preferredHeight: 132
                                radius: 6
                                color: modelData.color
                                border.color: modelData.border
                                border.width: 2

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 6

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.gain
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.equation
                                        wrapMode: Text.WordWrap
                                        horizontalAlignment: Text.AlignHCenter
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 72
                        radius: 6
                        color: "#252A30"
                        border.color: "#90A4AE"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2

                            Label {
                                Layout.fillWidth: true
                                text: "Summed controller output"
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "uₖ = Kp · eₖ + Ki · Iₖ + Kd · (eₖ − eₖ₋₁) / Δt"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }
        }
    }
}