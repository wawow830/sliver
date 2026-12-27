import QtQuick
import Quickshell.Io

Level {
    id: brightness
    property string device: "apple-panel-bl"
    readonly property string sys: `/sys/class/backlight/${device}/`
    property int wanted: -1

    icon: "light_mode"
    value: Math.sqrt(Number(now.text()) / Number(max.text()))
    onMoved: v => {
        wanted = Math.max(1, Math.round(v * v * Number(max.text())))
        set.send()
    }

    FileView { id: max; path: brightness.sys + "max_brightness" }
    FileView {
        id: now
        path: brightness.sys + "brightness"
        watchChanges: true
        onFileChanged: reload()
    }

    Process {
        id: set
        function send() {
            if (running || brightness.wanted < 0)
                return
            const next = brightness.wanted
            brightness.wanted = -1
            exec(["brightnessctl", "-q", "-d", brightness.device, "set", String(next)])
        }
        onExited: send()
    }
}
