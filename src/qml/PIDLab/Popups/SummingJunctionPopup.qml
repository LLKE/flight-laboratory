import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../BasicComponents" as BC

Popup {
    id: root

    property var parameterDefaults: ({})
    property alias setpointMagnitude: setpointSlider.value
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
                text: "Error at the Summing Junction"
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
                id: setpointSlider
                title: "Pitch setpoint magnitude"
                from: 0
                to: 45
                value: root.parameterDefaults.magnitude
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
                    text: "The setpoint is compared with the previous pitch measurement:"
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 76
                    radius: 6
                    color: "#252A30"
                    border.color: "#D6DEE8"

                    Label {
                        anchors.fill: parent
                        anchors.margins: 12
                        text: "eₖ = rₖ − θₖ₋₁"
                        font.pixelSize: 22
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "This error is the input to the proportional, integral, and derivative paths."
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}