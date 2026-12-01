import QtQuick

Item {
    id: root
    property string name: ""
    property int size: 24
    property bool hovered: false
    signal clicked()
    width: size; height: size
    Image {
        anchors.fill: parent
        source: root.name ? Ui.iconUrl(root.name) : ""
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        opacity: ma.containsMouse ? 1.0 : 0.85
        smooth: true
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
