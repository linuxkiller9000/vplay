import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    height: 32
    color: "transparent"
    property var win

    DragHandler { target: null; onActiveChanged: if (active) root.win.startSystemMove() }
    TapHandler { acceptedButtons: Qt.LeftButton; onDoubleTapped: Ui.toggleMaximize() }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10; anchors.rightMargin: 10
        spacing: 14
        Icon { name: "arrow-left"; size: 20; onClicked: Player.pause() }
        Image { source: Ui.iconUrl("vlc"); sourceSize: Qt.size(40, 40); Layout.preferredWidth: 20; Layout.preferredHeight: 20; visible: false }
        Text { text: Player.title || "vplay"; color: T.FG_2; font.pixelSize: 13; elide: Text.ElideRight; Layout.fillWidth: true }
        Icon { name: "more"; size: 20; onClicked: Ui.overlay = "settings" }
        Icon { name: "pip"; size: 20; onClicked: Ui.togglePip() }
        Icon { name: "fullscreen"; size: 20; onClicked: Ui.toggleFullscreen() }
        Icon { name: "minimize"; size: 20; onClicked: Ui.minimize() }
        Icon { name: "maximize"; size: 20; onClicked: Ui.toggleMaximize() }
        Icon { name: "close"; size: 20; onClicked: Qt.quit() }
    }
}
