import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

ShellRoot {
    id: root

    property var allGames: []
    property var filteredGames: []
    property int currentIndex: 0
    property string searchQuery: ""

    // Palette matching WehttamSnaps / iNiR Cyberpunk HUD
    readonly property color colBg: "#e6080012"
    readonly property color colCard: "#cc120422"
    readonly property color colCyan: "#00ffd1"
    readonly property color colPink: "#ff007f"
    readonly property color colText: "#eef7f5"
    readonly property color colMuted: "#7a9994"

    function updateFilter() {
        var q = searchQuery.trim().toLowerCase()
        if (q === "") {
            filteredGames = allGames
        } else {
            filteredGames = allGames.filter(function(g) {
                return g.name.toLowerCase().indexOf(q) !== -1 ||
                g.backend.toLowerCase().indexOf(q) !== -1
            })
        }
        currentIndex = 0
    }

    Timer {
        id: quitTimer
        interval: 200
        repeat: false
        onTriggered: Qt.quit()
    }

    function launchDetached(args) {
        Quickshell.execDetached(["setsid", "-f", ...args])
    }

    function launchSelected() {
        if (filteredGames.length === 0 || currentIndex < 0 || currentIndex >= filteredGames.length)
            return

            var game = filteredGames[currentIndex]

            // Focus workspace "3" (DP-1) before launching
            launchDetached(["niri", "msg", "action", "focus-workspace", "3"])

            // Play launch sound & show iDROID notification detached from QuickShell
            launchDetached(["sh", "-c", "sound-system steam-launch >/dev/null 2>&1"])

            var notifyArgs = ["notify-send", "-t", "3000", "iDROID", "Launching: " + game.name]
            if (game.cover) {
                notifyArgs.push("-i", game.cover)
            }
            launchDetached(notifyArgs)

            // Launch game in its own session completely detached from QuickShell
            launchDetached(["sh", "-c", game.run_command + " >/dev/null 2>&1"])

            quitTimer.restart()
    }

    // Load catalog directly from game-launcher --json
    Process {
        id: catalogProc
        command: ["game-launcher", "--json"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.allGames = JSON.parse(this.text)
                    root.updateFilter()
                } catch (e) {
                    console.warn("Failed to parse game-launcher JSON:", e)
                }
            }
        }
    }

    PanelWindow {
        id: overlay
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "#aa04000a"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "ws-game-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Click outside the HUD card to close
        MouseArea {
            anchors.fill: parent
            onClicked: Qt.quit()
        }

        // Main HUD Container
        Rectangle {
            id: hud
            width: Math.min(parent.width - 80, 1340)
            height: 540
            anchors.centerIn: parent
            radius: 16
            color: root.colBg
            border.width: 2
            border.color: root.colCyan

            // Prevent clicks inside the HUD from closing the overlay
            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 26
                spacing: 18

                // ── Top Header & Search Bar ──
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    Text {
                        text: "◈  WEHTTAMSNAPS // iDROID GAME DECK"
                        color: root.colCyan
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    // Search Input Pill
                    Rectangle {
                        Layout.preferredWidth: 320
                        height: 38
                        radius: 8
                        color: "#cc140626"
                        border.width: 1
                        border.color: searchInput.activeFocus ? root.colCyan : root.colPink

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8

                            Text {
                                text: ""
                                color: root.colPink
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                            }

                            TextInput {
                                id: searchInput
                                Layout.fillWidth: true
                                color: root.colText
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                                focus: true
                                clip: true

                                onTextChanged: {
                                    root.searchQuery = text
                                    root.updateFilter()
                                }

                                Keys.onLeftPressed: {
                                    if (root.filteredGames.length > 0)
                                        root.currentIndex = (root.currentIndex - 1 + root.filteredGames.length) % root.filteredGames.length
                                }
                                Keys.onRightPressed: {
                                    if (root.filteredGames.length > 0)
                                        root.currentIndex = (root.currentIndex + 1) % root.filteredGames.length
                                }
                                Keys.onReturnPressed: root.launchSelected()
                                Keys.onEnterPressed: root.launchSelected()
                                Keys.onEscapePressed: Qt.quit()
                            }
                        }
                    }

                    Text {
                        text: root.filteredGames.length + " TITLES"
                        color: root.colMuted
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                    }
                }

                // ── Horizontal 2:3 Portrait Cover Carousel ──
                ListView {
                    id: carousel
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    orientation: ListView.Horizontal
                    spacing: 18
                    clip: true
                    model: root.filteredGames
                    currentIndex: root.currentIndex
                    highlightMoveDuration: 180
                    preferredHighlightBegin: width / 2 - 110
                    preferredHighlightEnd: width / 2 + 110
                    highlightRangeMode: ListView.ApplyRange

                    delegate: Item {
                        id: cardItem
                        width: 210
                        height: carousel.height

                        readonly property bool isSelected: index === root.currentIndex

                        Rectangle {
                            id: card
                            width: isSelected ? 206 : 186
                            height: isSelected ? 360 : 330
                            anchors.centerIn: parent
                            radius: 12
                            color: root.colCard
                            border.width: isSelected ? 3 : 1
                            border.color: isSelected ? root.colCyan : "#3300ffd1"

                            Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Behavior on height { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                spacing: 8

                                // 2:3 Portrait Poster
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 8
                                    color: "#1a0830"
                                    clip: true

                                    Image {
                                        anchors.fill: parent
                                        source: modelData.cover ? ("file://" + modelData.cover) : ""
                                        fillMode: Image.PreserveAspectCrop
                                        smooth: true
                                        asynchronous: true
                                    }

                                    // Fallback Title if No Cover
                                    Text {
                                        visible: !modelData.cover
                                        anchors.centerIn: parent
                                        width: parent.width - 16
                                        text: modelData.name
                                        color: root.colCyan
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 13
                                        font.bold: true
                                        wrapMode: Text.WordWrap
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    // Backend Badge (STEAM / LUTRIS / FAUGUS)
                                    Rectangle {
                                        anchors.top: parent.top
                                        anchors.right: parent.right
                                        anchors.margins: 6
                                        width: badgeText.implicitWidth + 12
                                        height: 20
                                        radius: 5
                                        color: "#dd080012"
                                        border.width: 1
                                        border.color: root.colPink

                                        Text {
                                            id: badgeText
                                            anchors.centerIn: parent
                                            text: modelData.backend.toUpperCase()
                                            color: root.colPink
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 9
                                            font.bold: true
                                        }
                                    }
                                }

                                // Game Title
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.name
                                    color: isSelected ? root.colCyan : root.colText
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 12
                                    font.bold: isSelected
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: root.currentIndex = index
                                onClicked: {
                                    root.currentIndex = index
                                    root.launchSelected()
                                }
                            }
                        }
                    }
                }

                // ── Bottom Status & Controls Bar ──
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: root.filteredGames.length > 0
                        ? ("SELECTED: " + root.filteredGames[root.currentIndex].name + "  [ID: " + root.filteredGames[root.currentIndex].id + "]")
                        : "NO MATCHING GAMES"
                        color: root.colText
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: "←/→ NAVIGATE   ·   TYPE TO FILTER   ·   ENTER LAUNCH   ·   ESC CLOSE"
                        color: root.colMuted
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
