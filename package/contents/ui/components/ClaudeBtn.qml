import QtQml 2.15
import QtQuick 2.15
import QtQuick.Layouts 1.15

import org.kde.plasma.plasma5support as Plasma5Support

import "../lib" as Lib

// Opens Claude Desktop, or brings its window forward if it's already running
Lib.CardButton {
    id: claudeBtn

    readonly property bool shown: root.showClaude
    visible: shown

    Layout.fillHeight: true
    Layout.fillWidth: true
    title: i18n("Claude")

    // Claude Desktop's monochrome tray icon matches the other tiles' symbolic icons once tinted;
    // the full-color app icon stands in if a Claude Desktop update moves it
    readonly property url trayIcon: "file:///usr/lib/claude-desktop/resources/TrayIconLinux.png"
    Image {
        id: trayIconProbe
        source: claudeBtn.trayIcon
        visible: false
        sourceSize: Qt.size(1, 1)
    }

    Lib.Icon {
        anchors.fill: parent
        readonly property bool useTrayIcon: trayIconProbe.status === Image.Ready
        source: useTrayIcon ? claudeBtn.trayIcon : "claude-desktop"
        customIcon: useTrayIcon
        iconScale: useTrayIcon ? 0.8 : 1
    }

    onClicked: {
        root.expanded = false;
        // Launching through the desktop file gives startup feedback and its own systemd scope
        executable.connectSource("kstart --application com.anthropic.Claude");
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            disconnectSource(sourceName)
        }
    }
}
