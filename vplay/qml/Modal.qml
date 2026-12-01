import QtQuick
import QtQuick.Layouts

// Phase 7: hotkeys dialog, settings and first-run onboarding in one modal.
Rectangle {
    id: root
    property string page: "hotkeys"        // hotkeys | settings | welcome
    color: "#CC000000"
    visible: Ui.overlay !== ""
    z: 100
    MouseArea { anchors.fill: parent; onClicked: Ui.overlay = "" }

    readonly property var keys: [
        ["Space", "Play / pause"], ["Left / Right", "Seek 5 seconds"], ["Up / Down", "Volume"],
        ["F or double click", "Fullscreen"], ["N / P", "Next / previous"], ["O", "Open file"],
        ["L", "Queue and streams"], ["S", "Quick settings"], ["K", "Hotkeys"], ["Esc", "Close panel / leave fullscreen"]]

    Rectangle {
        anchors.centerIn: parent
        width: 520; height: 440; radius: 12
        color: T.BG_A3; border.color: T.FG_A4
        MouseArea { anchors.fill: parent }          // swallow clicks
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 20; spacing: 12
            RowLayout {
                spacing: 8
                Repeater {
                    model: [{id: "hotkeys", t: "Hotkeys"}, {id: "settings", t: "Settings"}, {id: "welcome", t: "Welcome"}]
                    delegate: Rectangle {
                        width: 100; height: 30; radius: 6
                        color: Ui.overlay === modelData.id ? T.BG_AccentBright : "transparent"
                        border.color: Ui.overlay === modelData.id ? T.Accent_DIm : T.FG_A4
                        Text { anchors.centerIn: parent; text: modelData.t; color: T.FG_2; font.pixelSize: 13 }
                        MouseArea { anchors.fill: parent; onClicked: Ui.overlay = modelData.id }
                    }
                }
                Item { Layout.fillWidth: true }
                Icon { name: "close"; size: 20; onClicked: Ui.overlay = "" }
            }
            // hotkeys
            ListView {
                visible: Ui.overlay === "hotkeys"
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                model: root.keys
                delegate: Item {
                    width: ListView.view.width; height: 32
                    Text { x: 4; text: modelData[0]; color: T.Accent_Bright; font.pixelSize: 14; width: 170; anchors.verticalCenter: parent.verticalCenter }
                    Text { x: 190; text: modelData[1]; color: T.FG_2; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                }
            }
            // settings
            ColumnLayout {
                visible: Ui.overlay === "settings"
                Layout.fillWidth: true; Layout.fillHeight: true; spacing: 14
                Text { text: "Playback engine: " + Ui.backendLabel; color: T.FG_2; font.pixelSize: 14 }
                Text { text: "Restart with --backend vlc or --backend qt to switch."; color: T.FG_A2; font.pixelSize: 12 }
                RowLayout { spacing: 10
                    Text { text: "Controls hide while playing"; color: T.FG_2; font.pixelSize: 14; Layout.fillWidth: true }
                    Rectangle { width: 44; height: 24; radius: 12; color: Ui.autoHide ? T.Accent_Main : T.FG_A4
                        Rectangle { width: 18; height: 18; radius: 9; y: 3; x: Ui.autoHide ? 23 : 3; color: T.FG_1 }
                        MouseArea { anchors.fill: parent; onClicked: Ui.autoHide = !Ui.autoHide } } }
                RowLayout { spacing: 10
                    Text { text: "Default volume"; color: T.FG_2; font.pixelSize: 14; Layout.fillWidth: true }
                    Text { text: "-"; color: T.FG_1; font.pixelSize: 20; MouseArea { anchors.fill: parent; onClicked: Ui.defaultVolume = Ui.defaultVolume - 5 } }
                    Text { text: Ui.defaultVolume; color: T.FG_1; font.pixelSize: 14 }
                    Text { text: "+"; color: T.FG_1; font.pixelSize: 20; MouseArea { anchors.fill: parent; onClicked: Ui.defaultVolume = Ui.defaultVolume + 5 } } }
                Item { Layout.fillHeight: true }
            }
            // welcome
            ColumnLayout {
                visible: Ui.overlay === "welcome"
                Layout.fillWidth: true; Layout.fillHeight: true; spacing: 10
                Text { text: "Welcome to vplay"; color: T.FG_1; font.pixelSize: 20 }
                Text { Layout.fillWidth: true; wrapMode: Text.Wrap; color: T.FG_2; font.pixelSize: 14
                       text: "Drop a file on the window or press O to open one. Hover the seek bar for a frame preview. The speaker slider is a cone: the right end is 125% volume. Press K any time to see the hotkeys." }
                Item { Layout.fillHeight: true }
                Rectangle { width: 120; height: 34; radius: 8; color: T.Accent_DIm
                    Text { anchors.centerIn: parent; text: "Got it"; color: T.FG_1; font.pixelSize: 14 }
                    MouseArea { anchors.fill: parent; onClicked: { Ui.seenWelcome = true; Ui.overlay = "" } } }
            }
        }
    }
}
