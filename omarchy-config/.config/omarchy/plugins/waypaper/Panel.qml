import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Bar button + popup driving waypaper-engine through its CLI.
//   left = popup · right = random · middle = next · scroll = previous/next
// prev/next walk the daemon's history; random just sets any gallery image.
Panel {
  id: root
  moduleName: "obsy.waypaper"
  ipcTarget: "obsy.waypaper"
  manageIpc: false

  property string imageName: ""
  property string imagePath: ""
  property bool playlistActive: false
  property bool playlistPaused: false

  readonly property color foreground: bar ? bar.foreground : Commons.Color.foreground
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family

  // One-shot daemon command, then re-read state. Dropped while one is running.
  function run(args) {
    if (cmdProc.running) return
    cmdProc.command = ["waypaper-daemon"].concat(args)
    cmdProc.running = true
  }
  function previous() { run(["wallpaper", "previous"]) }
  function next() { run(["wallpaper", "next"]) }
  function random() { run(["wallpaper", "random"]) }
  function togglePlaylist() { run(["playlist", root.playlistPaused ? "resume-all" : "pause-all"]) }

  function refresh() {
    if (pollProc.running) return
    pollProc.command = ["bash", "-c",
      "waypaper-daemon --json wallpaper current 2>/dev/null\n" +
      "echo @@playlists\n" +
      "waypaper-daemon --json playlist active 2>/dev/null"]
    pollProc.running = true
  }

  function applyPoll(text) {
    var parts = String(text || "").split(/^@@playlists$/m)
    try {
      var cur = JSON.parse(parts[0])
      root.imageName = cur.image_name || ""
      root.imagePath = cur.image_path || ""
    } catch (e) {
      root.imageName = ""
      root.imagePath = ""
    }
    try {
      var pls = JSON.parse(parts[1])
      root.playlistActive = pls.length > 0
      root.playlistPaused = pls.length > 0 && pls.every(function(p) { return p.paused === true })
    } catch (e) {
      root.playlistActive = false
      root.playlistPaused = false
    }
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Component.onCompleted: refresh()
  onOpenedChanged: if (opened) refresh()

  // ponytail: slow poll; switch to `waypaper-daemon events` if it feels laggy
  Timer {
    interval: 15000
    running: true
    repeat: true
    onTriggered: root.refresh()
  }

  Process {
    id: cmdProc
    onExited: root.refresh()
  }

  Process {
    id: pollProc
    stdout: StdioCollector {
      onStreamFinished: root.applyPoll(text)
    }
  }

  IpcHandler {
    target: root.ipcTarget
    function toggle(): void { root.toggle() }
    function next(): string { root.next(); return "ok" }
    function previous(): string { root.previous(); return "ok" }
    function random(): string { root.random(); return "ok" }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    fontFamily: root.fontFamily
    text: "󰋩"
    tooltipText: root.imageName !== "" ? root.imageName : "Waypaper"
    onPressed: function(buttonCode) {
      if (buttonCode === Qt.RightButton) root.random()
      else if (buttonCode === Qt.MiddleButton) root.next()
      else root.toggle()
    }
    onWheelMoved: function(delta) {
      if (delta > 0) root.previous()
      else if (delta < 0) root.next()
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    borderSpec: Border.none()
    contentWidth: Style.space(300)
    contentHeight: column.implicitHeight + panel.padding * 2

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onMoveRequested: function(dx, dy) {
        if (dx < 0) root.previous()
        else if (dx > 0) root.next()
      }
      onActivateRequested: root.random()
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onTextKey: function(t) {
        if (t === "r") root.random()
        else if (t === " " && root.playlistActive) root.togglePlaylist()
      }
    }

    ColumnLayout {
      id: column
      width: parent.width
      spacing: Style.space(10)

      Image {
        Layout.fillWidth: true
        Layout.preferredHeight: Style.space(300) * 9 / 16
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        source: root.imagePath !== "" ? "file://" + root.imagePath : ""
        sourceSize.width: 600
      }

      AppText {
        Layout.fillWidth: true
        text: root.imageName !== "" ? root.imageName : "No wallpaper set"
        color: root.foreground
        font.family: root.fontFamily
        elide: Text.ElideMiddle
        horizontalAlignment: Text.AlignHCenter
      }

      RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Style.space(12)

        PanelActionButton {
          iconText: "󰒮"
          tooltipText: "Previous (history)"
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.previous()
        }
        PanelActionButton {
          iconText: "󰒝"
          tooltipText: "Random"
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.random()
        }
        PanelActionButton {
          iconText: "󰒭"
          tooltipText: "Next (history)"
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.next()
        }
        PanelActionButton {
          visible: root.playlistActive
          iconText: root.playlistPaused ? "󰐊" : "󰏤"
          tooltipText: root.playlistPaused ? "Resume playlist" : "Pause playlist"
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.togglePlaylist()
        }
      }
    }
  }
}
