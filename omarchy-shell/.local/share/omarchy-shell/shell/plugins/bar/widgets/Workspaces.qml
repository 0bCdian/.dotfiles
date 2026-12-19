import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  // Every monitor has workspaces 1-10 of its own, which Hyprland numbers in a
  // block of ten per monitor: 1-10, 11-20, and so on (see
  // default/hypr/monitor-workspaces.lua). Each bar shows its own monitor's block,
  // numbered 1-10, and the one that monitor shows, whichever monitor has focus.
  readonly property int slots: 10

  // Fork: "style": "dots" draws each workspace as a dot colored by its state.
  // Dots take workspace numbers as global, as this Hyprland config does, rather
  // than in blocks per monitor: a bar shows the workspaces open on its own
  // monitor. "roman" draws a numeral instead, and "roman-dots" a numeral in the
  // dot. "first": { connector: id } always shows the five workspaces from that
  // id, and one more slot (id 0 here) stands for any others on the monitor, so
  // the widget never changes width. "overview" is a command that slot runs.
  readonly property string look: setting("style", "")
  readonly property bool numerals: look === "roman" || look === "roman-dots"
  readonly property bool dots: look === "dots" || numerals
  readonly property int firstOwn: dots ? Number(setting("first", {})[monitorName]) || 0 : 0
  readonly property var ownIds: firstOwn > 0 ? [0, 1, 2, 3, 4].map(function(i) { return root.firstOwn + i }) : []
  readonly property var extraIds: ownIds.length > 0 ? openIds().filter(function(id) { return root.ownIds.indexOf(id) === -1 }) : []
  readonly property int activeExtra: extraIds.indexOf(activeWorkspaceId()) !== -1 ? activeWorkspaceId() : 0

  function numeral(id) {
    var steps = [[50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]]
    var text = ""
    for (var i = 0; i < steps.length; i++)
      for (; id >= steps[i][0]; id -= steps[i][0]) text += steps[i][1]
    return text
  }

  FontMetrics {
    id: numeralMetrics
    font.family: root.bar ? root.bar.fontFamily : Style.font.family
    font.pixelSize: root.look === "roman-dots" ? Math.round(Style.font.body * 0.8) : Style.font.body
    font.bold: true
  }
  // Room for the widest numeral a slot can show.
  readonly property real ownWidth: ownIds.reduce(function(widest, id) { return Math.max(widest, Math.ceil(numeralMetrics.advanceWidth(root.numeral(id)))) }, 0)
  readonly property string overview: setting("overview", "")
  readonly property string overviewIcon: "\udb81\udd6e"
  readonly property real extraWidth: Math.ceil(Math.max(numeralMetrics.advanceWidth("XVIII"), overview ? numeralMetrics.advanceWidth(overviewIcon + " +88") : 0))

  // The next workspace past the fixed ones, starting over after the last.
  function focusNextExtra() {
    if (extraIds.length > 0) focusWorkspace(extraIds[(extraIds.indexOf(activeExtra) + 1) % extraIds.length])
  }

  readonly property var monitor: {
    var window = root.QsWindow.window
    var screen = window ? window.screen : null
    return screen ? Hyprland.monitorFor(screen) : Hyprland.focusedMonitor
  }
  readonly property string monitorName: root.monitor ? root.monitor.name : ""

  // Connector -> block, from the file Hyprland keeps them in.
  property var blocks: ({})

  function readBlocks(text) {
    var next = {}
    var lines = String(text || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
      var fields = lines[i].split("\t")
      if (fields.length >= 3 && fields[1] !== "") next[fields[1]] = parseInt(fields[0], 10)
    }
    root.blocks = next
  }

  FileView {
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/omarchy/monitors/workspaces"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.readBlocks(text())
    onLoadFailed: root.readBlocks("")
  }

  function blockOf(id) {
    return Math.floor((id - 1) / root.slots)
  }

  function slotOf(id) {
    return (id - 1) % root.slots + 1
  }

  function activeWorkspaceId() {
    return root.monitor && root.monitor.activeWorkspace ? root.monitor.activeWorkspace.id : -1
  }

  // Until Hyprland has written the file, the workspace a monitor shows is in
  // its own block.
  readonly property int block: {
    var block = root.blocks[root.monitorName]
    if (block !== undefined) return block
    var active = root.activeWorkspaceId()
    return active > 0 ? root.blockOf(active) : 0
  }

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }

    return null
  }

  // The first five of the monitor's own, and any of the rest that exist. After
  // them come workspaces that are only visiting: those of a monitor that is
  // unplugged, which had no room to join this one's.
  function openIds() {
    return Hyprland.workspaces.values
      .filter(function(w) { return w.id > 0 && w.monitor && w.monitor.name === root.monitorName })
      .map(function(w) { return w.id })
      .sort(function(left, right) { return left - right })
  }

  function workspaceIds() {
    if (root.ownIds.length > 0) return root.ownIds.concat([0])
    if (root.dots) return root.openIds()

    var base = root.block * root.slots
    var ids = [base + 1, base + 2, base + 3, base + 4, base + 5]
    var guests = []
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id <= 0) continue
      if (root.blockOf(id) === root.block) {
        if (ids.indexOf(id) === -1) ids.push(id)
      } else if (values[i].monitor && values[i].monitor.name === root.monitorName) {
        guests.push(id)
      }
    }

    ids.sort(function(left, right) { return left - right })
    guests.sort(function(left, right) { return left - right })
    return ids.concat(guests)
  }

  function dispatch(expression) {
    Hyprland.dispatch(expression)
  }

  function focusWorkspace(id) {
    if (!root.dots && root.blockOf(id) === root.block) {
      root.dispatch("o.workspaces.focus(" + root.slotOf(id) + ", \"" + root.monitorName + "\")")
    } else {
      root.dispatch("hl.dsp.focus({ workspace = \"" + id + "\" })")
    }
  }

  // A wheel notch moves one entry along the row, and a touchpad adds up its
  // smaller deltas until they make a notch's worth.
  property real wheelAccumulator: 0

  function scrollWorkspaces(delta) {
    var wheel = Util.wheelSteps(root.wheelAccumulator, delta)
    root.wheelAccumulator = wheel.remainder
    if (wheel.steps === 0) return

    // Holds at either end rather than wrapping, so a touchpad swipe that runs
    // long stops on the last workspace.
    var ids = root.ownIds.length > 0
      ? root.ownIds.concat(root.extraIds).sort(function(left, right) { return left - right }) : root.workspaceIds()
    var index = ids.indexOf(root.activeWorkspaceId())
    if (index === -1) return
    var target = ids[Util.clamp(index - wheel.steps, 0, ids.length - 1)]
    if (target !== ids[index]) root.focusWorkspace(target)
  }

  // The workspace each monitor shows carries its layout: a square tiles, a
  // circle scrolls, and a triangle floats. Clicking it cycles to the next one,
  // as Super + L does.
  property string activeMode: "dwindle"
  property bool modeStale: false

  function modeGlyph(mode) {
    if (mode === "scrolling") return "󰝥"
    if (mode === "floating") return "󰔶"
    return "󱓻"
  }

  // A layout only changes through the layout commands, which ask for a refresh,
  // or a config reload, so each workspace's mode is read once and cached rather
  // than running the script on every workspace switch.
  property var modeCache: ({})
  property int modeGeneration: 0
  property int modeProcWorkspace: -1
  property int modeProcGeneration: 0

  function showActiveMode() {
    var mode = root.modeCache[root.activeWorkspaceId()]
    if (mode !== undefined) root.activeMode = mode
    else readMode()
  }

  function readMode() {
    if (modeProc.running) {
      root.modeStale = true
      return
    }
    var id = root.activeWorkspaceId()
    if (id === -1) return
    root.modeProcWorkspace = id
    root.modeProcGeneration = root.modeGeneration
    modeProc.command = ["omarchy-hyprland-workspace-layout-current", String(id)]
    modeProc.running = true
  }

  function refresh() {
    root.modeCache = ({})
    root.modeGeneration++
    readMode()
  }

  // The layout commands act on the focused workspace, so a click on another
  // monitor's bar focuses that monitor first.
  function cycleLayout() {
    if (!root.bar) return
    var command = "omarchy-hyprland-workspace-layout-toggle"
    if (root.monitor && !root.monitor.focused) {
      command = "hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ monitor = \"" + root.monitorName + "\" })") + " >/dev/null && " + command
    }
    root.bar.run(command)
  }

  Component.onCompleted: refresh()
  onMonitorChanged: root.showActiveMode()

  Connections {
    target: root.monitor
    function onActiveWorkspaceChanged() { root.showActiveMode() }
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? String(event.name) : ""
      if (name === "configreloaded") root.refresh()
      // Quickshell credits every workspace switch to the focused monitor, as
      // the event doesn't say which one switched, and misses the workspace a
      // monitor falls back to when its own is moved away. Moving workspaces
      // between monitors switches the others, so ask Hyprland for the truth.
      // A workspace that changes number is only learned by asking too. Every
      // bar shares what Hyprland answers, so one asks after a plain switch.
      var switched = name === "workspacev2" && root.monitor !== null && root.monitor.focused
      if (switched || name === "moveworkspacev2" || name === "changeworkspaceid") {
        Hyprland.refreshMonitors()
        Hyprland.refreshWorkspaces()
      }
    }
  }

  Process {
    id: modeProc
    stdout: StdioCollector {
      onStreamFinished: {
        var mode = text.trim()
        // A read that started before a refresh may predate the change.
        if (!mode || root.modeProcGeneration !== root.modeGeneration) return
        root.modeCache[root.modeProcWorkspace] = mode
        if (root.modeProcWorkspace === root.activeWorkspaceId()) root.activeMode = mode
      }
    }
    onExited: {
      if (!root.modeStale) return
      root.modeStale = false
      // Deferred: the process still reports running while it signals exit.
      Qt.callLater(root.showActiveMode)
    }
  }

  // Super + L and the default layout change the mode without a focus change,
  // so they ask every bar to read it again.
  ShellIpc {
    target: "omarchy.workspaces"

    function refresh(): void { root.broadcast("refresh") }
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.workspaceIds().length
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.workspaceIds()

      WidgetButton {
        id: workspaceButton
        required property int modelData

        // The slot for the workspaces past the fixed ones shows how many there
        // are, or the one the monitor is on.
        readonly property bool overflow: modelData === 0
        readonly property int target: overflow ? root.activeExtra : modelData
        readonly property var workspace: root.workspaceById(target)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool shown: root.monitor !== null && root.monitor.activeWorkspace !== null && root.monitor.activeWorkspace.id === target
        readonly property int slot: root.slotOf(modelData)
        readonly property bool firstGuest: !root.dots && root.blockOf(modelData) !== root.block && index > 0 && root.blockOf(root.workspaceIds()[index - 1]) === root.block
        required property int index

        // A gap sets visiting workspaces apart from the monitor's own.
        Layout.leftMargin: firstGuest && !root.vertical ? Style.space(6) : 0
        Layout.topMargin: firstGuest && root.vertical ? Style.space(6) : 0

        bar: root.bar
        readonly property color barText: root.bar ? root.bar.barForeground : Commons.Color.foreground
        readonly property color stateColor: shown && root.monitor.focused ? Commons.Color.accent
          : shown || occupied ? barText : root.bar && root.bar.seeThrough ? Util.alpha(barText, 0.25) : Commons.Color.bar.background
        // Over its pill: the theme's bar color that stands out from it, since a
        // clear bar may have turned its text dark.
        readonly property color pillText: (stateColor.hslLightness > 0.5) === (Commons.Color.bar.background.hslLightness < 0.5)
          ? Commons.Color.bar.background : Commons.Color.bar.text
        foreground: !root.dots ? barText
          : root.look === "roman-dots" ? (shown || occupied ? pillText : barText)
          : root.look === "roman" && !shown && !occupied ? Util.alpha(barText, 0.45) : stateColor
        keepSpace: overflow
        text: overflow && target === 0
          ? [root.vertical && root.extraIds.length > 0 ? "" : root.overview ? root.overviewIcon : "", root.extraIds.length > 0 ? "+" + root.extraIds.length : ""].filter(Boolean).join(" ") : root.numerals ? root.numeral(target) : root.dots ? "\uf111" : shown ? root.modeGlyph(root.activeMode) : (slot === root.slots ? "0" : String(slot))
        opacity: text === "" ? 0 : root.dots || occupied || shown ? 1 : 0.5
        horizontalMargin: 6
        verticalPadding: 6
        // On a vertical bar, as large as lets the numeral fit across it.
        fontSize: root.look !== "roman-dots" ? Style.font.body
          : Math.round(root.vertical ? Math.min(Style.font.body * 0.7, (root.barSize - Style.space(9)) / (0.6 * Math.max(1, text.length))) : Style.font.body * 0.8)
        readonly property real slotLabelWidth: Math.max(labelWidth, overflow ? root.extraWidth : root.ownWidth)
        fixedWidth: root.vertical ? root.barSize
          : root.look === "roman-dots" ? pill.width + Style.space(6)
          : root.numerals ? slotLabelWidth + Style.space(12) : Style.space(20)

        Rectangle {
          id: pill
          z: -1
          visible: root.look === "roman-dots"
          anchors.centerIn: parent
          height: Math.round(root.barSize * (root.vertical ? 0.56 : 0.64))
          width: root.vertical ? root.barSize - Style.space(5) : Math.max(height, Math.ceil(workspaceButton.slotLabelWidth) + Style.space(9))
          // The overview button is a squarer outline, filled only while it
          // stands for the workspace shown.
          readonly property bool outlined: workspaceButton.overflow && root.overview !== "" && !workspaceButton.shown
          radius: height * (workspaceButton.overflow && root.overview !== "" ? 0.28 : 0.5)
          color: outlined ? "transparent" : workspaceButton.stateColor
          border.width: outlined ? 1 : 0
          border.color: Util.alpha(workspaceButton.barText, 0.6)
        }
        fixedHeight: root.vertical && root.look === "roman-dots" ? pill.height + Style.space(3) : root.barSize
        onPressed: function(button) {
          if (overflow && root.overview && button !== Qt.RightButton) root.bar.run(root.overview)
          else if (overflow) root.focusNextExtra()
          else if (shown && !root.dots) root.cycleLayout()
          else root.focusWorkspace(modelData)
        }
        onWheelMoved: function(delta) { root.scrollWorkspaces(delta) }
      }
    }
  }
}
