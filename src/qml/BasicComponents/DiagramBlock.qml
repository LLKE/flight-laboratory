import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    property alias text: labelText.text
    signal activated()

    radius: 5
    color: "#173D5C"
    border.color: pidBlockHover.hovered ? "#64B5F6" : "#2196F3"
    border.width: 2

    HoverHandler {
        id: pidBlockHover
        cursorShape: Qt.PointingHandCursor
    }

    Text {
        id: labelText
        anchors.fill: parent
        anchors.margins: 3
        color: "#FFFFFF"
        font.pixelSize: Math.max(8, Math.min(11, root.width / 9))
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        minimumPixelSize: 7
        fontSizeMode: Text.Fit

        visible: root.width + 2 > implicitWidth
    }

    TapHandler {
        onTapped: root.activated()
    }
}