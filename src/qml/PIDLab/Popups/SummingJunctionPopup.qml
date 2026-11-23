import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: root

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