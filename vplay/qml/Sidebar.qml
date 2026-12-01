import QtQuick

// Phase 5 placeholder: four-tab quick settings sidebar (Subtitles, Audio, Video, Playback).
Rectangle {
    color: T.BG_A3
    Column {
        anchors.fill: parent; anchors.margins: 16; spacing: 12
        Text { text: "Quick settings"; color: T.FG_1; font.pixelSize: 16 }
        Text { text: "Subtitles, Audio, Video, Playback (coming in phase 5)"; color: T.FG_A2; font.pixelSize: 13; wrapMode: Text.Wrap; width: parent.width }
    }
}
