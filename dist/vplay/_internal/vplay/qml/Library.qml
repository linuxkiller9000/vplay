import QtQuick
import QtQuick.Layouts

// Phase 6: queue, music mode switch and stream manager in one side panel.
Rectangle {
    id: root
    color: T.BG_A3
    property int tab: 0     // 0 queue, 1 streams
    property var items: []
    function refresh() { items = Player.queueItems(); streamItems = Lib.streams() }
    property var streamItems: []
    onVisibleChanged: if (visible) refresh()
    Connections { target: Player; function onQueueChanged() { root.refresh() } function onSourceChanged() { root.refresh() } }
    Connections { target: Lib; function onStreamsChanged() { root.refresh() } }

    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 10
        RowLayout {
            Layout.fillWidth: true; spacing: 6
            Repeater {
                model: [{icon: "queue", label: "Queue"}, {icon: "streaming", label: "Streams"}]
                delegate: Rectangle {
                    Layout.fillWidth: true; height: 34; radius: 8
                    color: root.tab === index ? T.BG_AccentBright : "transparent"
                    border.color: root.tab === index ? T.Accent_DIm : T.FG_A4
                    Row { anchors.centerIn: parent; spacing: 6
                        Icon { size: 18; name: modelData.icon; onClicked: root.tab = index }
                        Text { text: modelData.label; color: T.FG_2; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
            }
        }

        // Queue
        ListView {
            visible: root.tab === 0
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            model: root.items
            delegate: Rectangle {
                width: ListView.view.width; height: 34; radius: 6
                color: modelData.current ? T.BG_AccentBright : (m.containsMouse ? T.BG_A1 : "transparent")
                Text { x: 10; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 44
                       text: modelData.name; elide: Text.ElideRight; font.pixelSize: 13
                       color: modelData.current ? T.Accent_Bright : T.FG_2 }
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: Player.playIndex(modelData.index) }
                Icon { anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                       size: 16; name: "close"; visible: !modelData.current && m.containsMouse; onClicked: Player.removeAt(modelData.index) }
            }
            Text { visible: parent.count === 0; anchors.centerIn: parent; text: "Queue is empty. Drop files or press O."; color: T.FG_A3; font.pixelSize: 13 }
        }

        // Streams
        ColumnLayout {
            visible: root.tab === 1
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 8
            Rectangle {
                Layout.fillWidth: true; height: 34; radius: 6; color: T.BG_B1; border.color: T.FG_A4
                TextInput {
                    id: url
                    anchors.fill: parent; anchors.margins: 8
                    color: T.FG_1; font.pixelSize: 13; clip: true
                    Text { visible: url.text === ""; text: "https://… stream or playlist URL"; color: T.FG_A3; font.pixelSize: 13 }
                    onAccepted: { Player.openUrl(text) }
                }
            }
            RowLayout {
                spacing: 8
                Rectangle { width: 90; height: 30; radius: 6; color: T.Accent_DIm
                    Text { anchors.centerIn: parent; text: "Play"; color: T.FG_1; font.pixelSize: 13 }
                    MouseArea { anchors.fill: parent; onClicked: Player.openUrl(url.text) } }
                Rectangle { width: 90; height: 30; radius: 6; color: T.BG_A1; border.color: T.FG_A4
                    Text { anchors.centerIn: parent; text: "Save"; color: T.FG_2; font.pixelSize: 13 }
                    MouseArea { anchors.fill: parent; onClicked: { Lib.addStream("", url.text) } } }
            }
            ListView {
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                model: root.streamItems
                delegate: Rectangle {
                    width: ListView.view.width; height: 34; radius: 6
                    color: sm.containsMouse ? T.BG_A1 : "transparent"
                    Text { x: 10; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 44
                           text: modelData.name; elide: Text.ElideRight; color: T.FG_2; font.pixelSize: 13 }
                    MouseArea { id: sm; anchors.fill: parent; hoverEnabled: true; onClicked: Player.openUrl(modelData.url) }
                    Icon { anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                           size: 16; name: "close"; visible: sm.containsMouse; onClicked: Lib.removeStream(index) }
                }
                Text { visible: parent.count === 0; anchors.centerIn: parent; text: "No saved streams"; color: T.FG_A3; font.pixelSize: 13 }
            }
        }
    }
}
