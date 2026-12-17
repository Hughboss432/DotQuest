import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

PanelWindow {
    //// Variables
    id: root
    //Themes
    property color colLG: "#3dd1b0"
    property color white: "#ffffff"
    property string fontFamily: "JetBrainsMono Nerd Font"
    property int fontSize: 13
    // System data
    property string kernelVersion: "Linux"
    property int cpuUsage: 0
    property int memUsage: 0
    property int diskUsage: 0
    property int volumeLevel: 0
    property string activeWindow: "Window"
    property string currentLayout: "Tile"

    //// Workspace Bar
    anchors { 
      top: true; 
      left: true; 
      right: true 
    } 
    implicitHeight: 36
    color: "#50040e0d" //80=50%, 40=25%, 00=0%

    //// Metrics Bar
    // CPU
    Process {
        id: cpuProc
        command: ["sh", "-c", "head -1 /proc/stat"]
        stdout: SplitParser {
            onRead: data => {
                var p = data.trim().split(/\s+/)
                var idle = parseInt(p[4]) + parseInt(p[5])
                var total = p.slice(1, 8).reduce((a, b) => a + parseInt(b), 0)
                if (lasCpuTotal > 0) {
                    cpuUsage = Math.round(100 * (1 - (idle - lastCpuIdle) / (total - lasCpuTotal)))
                }
                lasCpuTotal = total
                lastCpuIdle = idle
            }
        }
        Component.onCompleted: running = true
    }
    // Memory
    Process {
        id: memProc
        command: ["sh", "-c", "free | grep Mem"]
        stdout: SplitParser {
            onRead: data => {
                var parts = data.trim().split(/\s+/)
                var total = parseInt(parts[1]) || 1
                var used = parseInt(parts[2]) || 0
                memUsage = Math.round(100 * used / total)
            }
        }
        Component.onCompleted: running = true
    }
    // Disk usage
    Process {
        id: diskProc
        command: ["sh", "-c", "df / | tail -1"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var parts = data.trim().split(/\s+/)
                var percentStr = parts[4] || "0%"
                diskUsage = parseInt(percentStr.replace('%', '')) || 0
            }
        }
        Component.onCompleted: running = true
    }
    // Volume level (wpctl for PipeWire)
    Process {
        id: volProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var match = data.match(/Volume:\s*([\d.]+)/)
                if (match) {
                    volumeLevel = Math.round(parseFloat(match[1]) * 100)
                }
            }
        }
        Component.onCompleted: running = true
    }
    // Active window title
    Process {
        id: windowProc
        command: ["sh", "-c", "hyprctl activewindow -j | jq -r '.title // empty'"]
        stdout: SplitParser {
            onRead: data => {
                if (data && data.trim()) {
                    activeWindow = data.trim()
                }
            }
        }
        Component.onCompleted: running = true
    }
    
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        Text {
            text: "CPU: " + cpuUsage + "%"
            color: "#ffffff"
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.bold: true
        }

        Text {
            text: "Mem: " + memUsage + "%"
            color: "#ffffff"
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.bold: true
        }
    }

    // Refresh every 2 seconds
    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {
            if (!cpuProc.running)
                cpuProc.running = true
            if (!memProc.running)
                memProc.running = true
            if (!diskProc.running)
                disProc.running = true
            if (!volProc.running)
                volProc.running = true
        }
    }

    //// Clock
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
    Text {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "hh:mm:ss")
        color: "#f5e2e5"
    }

    //// Workplace
    Row {
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Repeater {
            model: Hyprland.workspaces

            delegate: Rectangle {
                //required property HyprlandWorkspace modelData
                required property var modelData
                visible: modelData.id > 0
                width: modelData.focused 
                    ? 28 
                    : 12
                height: 12
                radius: 5
                color: modelData.focused 
                    ? colLG 
                    : "#1d3631"

                Behavior on width {
                    NumberAnimation { 
                        duration: 280; 
                        easing.type: Easing.OutCubic 
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: parent.modelData.activate()
                }
            }
        }
    }
}
