import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Bar bell + searchable notification list, rebuilt for quattro.
//
// Omarchy's own notification bar widget was removed from core in fc4caf3c and
// republished as omacom.notification-center, but that plugin still binds to
// service.pendingModel / service.pastModel, which no longer exist.
//
// Since 1702cf0b a third-party bar-widget gets no notifications service at
// all: bar.shell.firstPartyServiceFor() only answers for full-bar ("bar" kind)
// plugins, and even then proxies just doNotDisturb / setDoNotDisturb. So this
// talks to the service the way any outside client does:
//
//   live      -> live.json, the cards on screen (JSON array, ts in seconds)
//   history   -> history.json, closed cards newest first (same row shape plus
//                closed_ts), written by the Omapager engine
//   dnd       -> `omarchy-shell notifications isDnd` / `toggleDnd`
//   dismiss   -> `omarchy-shell notifications dismiss|dismissAll`
//
// Search, the hidden-key dismissal trick, and the polled refresh are lifted
// from Shavanced/omarchy-notification-center-plugin (MIT), which solves the
// same problem against the same API.
//
// Live rows win the dedupe, because a toast still on screen is also already
// archived, and the live copy is the one the service can still act on.
Panel {
  id: root
  moduleName: "obsy.notification-center"
  ipcTarget: "obsy.notification-center"
  manageIpc: false

  property bool dnd: false
  // Unread == still on screen. Once a toast expires or is dismissed it stops
  // counting, which is the only "unread" the rewritten service still models.
  property var liveEntries: []
  readonly property int liveCount: liveEntries.length

  // Rows live in stateDir/live.json and stateDir/history.json (see above).
  readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/omarchy/notifications"
  readonly property string liveFile: stateDir + "/live.json"
  readonly property string historyFile: stateDir + "/history.json"
  readonly property int historyLimit: Math.max(1, Number(setting("limit", 10)) || 10)

  property string query: ""
  property var rows: []
  // The service exposes no per-entry history removal, so a dismissed archive
  // row is remembered here instead. Without this the row returns on the next
  // refresh, because refresh re-reads the files the row still lives in.
  property var hiddenKeys: ({})

  readonly property bool hasRows: rows.length > 0
  readonly property bool searching: query.trim() !== ""

  readonly property color foreground: bar ? bar.foreground : Commons.Color.foreground
  readonly property color dim: Qt.darker(foreground, 1.55)
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family

  // 󰂚 bell, 󰂛 bell-off. The bar shows DND state at a glance so silencing is
  // never invisible.
  readonly property string bellGlyph: dnd ? "󰂛" : "󰂚"

  // One process per tick reads everything: live toasts, DND and history,
  // split by marker lines.
  function refresh() {
    if (pollProc.running) return
    pollProc.command = ["bash", "-c",
      "cat \"$1\" 2>/dev/null\n" +
      "echo @@dnd\n" +
      "omarchy-shell notifications isDnd 2>/dev/null\n" +
      "echo @@hist\n" +
      "cat \"$2\" 2>/dev/null\n" +
      "true", "--", root.liveFile, root.historyFile]
    pollProc.running = true
  }

  function parseArray(raw) {
    try {
      var value = JSON.parse(String(raw || "").trim() || "[]")
      return Array.isArray(value) ? value.filter(function(e) { return e && typeof e === "object" }) : []
    } catch (e) {
      // Torn write: keep the previous rows until the next poll.
      return []
    }
  }

  function applyPoll(text) {
    var parts = String(text || "").split(/^@@(?:dnd|hist)$/m)
    root.liveEntries = parseArray(parts[0])
    root.dnd = String(parts[1] || "").trim() === "on"
    root.lastRaw = parts[2] || ""
    root.rebuild()
  }

  // Run an omarchy-shell IPC call and re-read once it has landed.
  function ipc(args) {
    if (cmdProc.running) return
    cmdProc.command = ["omarchy-shell", "-q", "notifications"].concat(args)
    cmdProc.running = true
  }

  function rowKey(e) {
    return String(e.key || "") + ":" + String(e.timestamp || 0)
  }

  // Strip the inline <img> markup senders embed, and for Chromium-derived
  // apps the leading origin they prepend to every body.
  function sanitizeBody(body, app, appIcon) {
    var text = String(body || "").replace(/<img[^>]*>/gi, "")
    var id = (String(app || "") + " " + String(appIcon || "")).toLowerCase()
    var chromium = id.indexOf("chrom") >= 0 || id.indexOf("brave") >= 0 || id.indexOf("edge") >= 0
    if (!chromium) return text
    return text
      .replace(/^\s*<a\b[^>]*>\s*(?:https?:\/\/|www\.)?(?:[a-z0-9-]+\.)+[a-z]{2,}(?::\d+)?(?:\/[^<\s]*)?\s*<\/a>\s*/i, "")
      .replace(/^\s*(?:https?:\/\/|www\.)?(?:[a-z0-9-]+\.)+[a-z]{2,}(?::\d+)?(?:\/\S*)?\s+/i, "")
  }

  function matches(row) {
    var needle = root.query.trim().toLowerCase()
    if (needle === "") return true
    return [row.app, row.summary, row.body].join(" ").toLowerCase().indexOf(needle) >= 0
  }

  function normalize(e, live) {
    var app = String(e.app || e.appName || "")
    return {
      app: app,
      appIcon: String(e.appIcon || ""),
      summary: String(e.summary || ""),
      body: sanitizeBody(e.body, app, e.appIcon),
      image: String(e.image || ""),
      glyph: String(e.glyph || ""),
      execArgv: String(e.execArgv || ""),
      urgency: typeof e.urgency === "number" ? e.urgency : 1,
      key: String(e.key || ""),
      timestamp: Math.round(Number(e.ts || e.closed_ts || 0) * 1000),
      live: live === true
    }
  }

  // Live rows first so they claim the dedupe key before the archived copy.
  function rebuild() {
    var out = []
    var seen = ({})

    for (var i = 0; i < liveEntries.length; i++) {
      var lrow = normalize(liveEntries[i], true)
      var lkey = rowKey(lrow)
      if (seen[lkey] || !matches(lrow)) { seen[lkey] = true; continue }
      seen[lkey] = true
      out.push(lrow)
    }

    var archived = parseArray(root.lastRaw)
    for (var j = 0; j < archived.length; j++) {
      var row = normalize(archived[j], false)
      var key = rowKey(row)
      if (seen[key] || root.hiddenKeys[key]) continue
      seen[key] = true
      if (!matches(row)) continue
      out.push(row)
    }

    out.sort(function(a, b) { return b.timestamp - a.timestamp })
    rows = out.slice(0, root.historyLimit + liveCount)
  }

  // Kept so a query change can re-filter without re-reading the files.
  property string lastRaw: ""

  function iconSource(icon) {
    var value = String(icon || "")
    if (value.length === 0) return ""
    if (value.indexOf("file://") === 0 || value.indexOf("image://") === 0) return value
    if (value.charAt(0) === "/") return Util.fileUrl(value)
    return Quickshell.iconPath(value, true)
  }

  function relativeTime(ts) {
    if (!ts) return ""
    var secs = Math.max(0, Math.round((Date.now() - ts) / 1000))
    if (secs < 60) return "now"
    var mins = Math.round(secs / 60)
    if (mins < 60) return mins + "m"
    var hours = Math.round(mins / 60)
    if (hours < 24) return hours + "h"
    return Math.round(hours / 24) + "d"
  }

  function toggleDnd() {
    if (dndProc.running) return
    dndProc.command = ["omarchy-shell", "notifications", "toggleDnd"]
    dndProc.running = true
  }

  function clearAll() {
    // The engine has no "clear history" call, so hide every archived row here
    // (forgotten when the shell restarts) and dismiss what is on screen.
    var hidden = ({})
    var archived = parseArray(lastRaw)
    for (var i = 0; i < archived.length; i++) hidden[rowKey(normalize(archived[i], false))] = true
    hiddenKeys = hidden
    liveEntries = []
    rebuild()
    ipc(["dismissAll"])
  }

  // The sender's --exec command, which the service stores with the row, so it
  // still works from history. Same rules as the service's parseExecArgv.
  function clickCommand(row) {
    try {
      var argv = JSON.parse(row.execArgv)
      var valid = Array.isArray(argv) && argv.length > 0
        && argv.every(function(word) { return typeof word === "string" })
        && argv[0] !== "" && argv[0].charAt(0) !== "-"
      return valid ? argv : null
    } catch (e) {
      return null
    }
  }

  function activateRow(row) {
    var argv = clickCommand(row)
    if (!argv) return dismissRow(row)
    Util.execArgv(argv)
    if (row.live) dismissRow(row)
    root.close()
  }

  function dismissRow(row) {
    if (!row) return
    if (row.live) {
      // The service matches by summary substring, so a same-named sibling
      // toast goes too, and a summary-less one cannot be targeted at all.
      if (row.summary !== "") ipc(["dismiss", row.summary])
    } else {
      var next = Object.assign({}, root.hiddenKeys)
      next[rowKey(row)] = true
      hiddenKeys = next
    }
    rebuild()
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onOpenedChanged: if (opened) {
    query = ""
    refresh()
    Qt.callLater(function() { if (root.opened) searchField.forceActiveFocus() })
  }

  onQueryChanged: rebuild()

  // The service is a separate process with no signal for us, so poll. Slower
  // while closed: only the bell count and DND glyph are on show then.
  Timer {
    interval: root.opened ? 500 : 1500
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  Timer {
    id: settleTimer
    interval: 250
    onTriggered: root.refresh()
  }

  Process {
    id: pollProc
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyPoll(text)
    }
  }

  Process {
    id: cmdProc
    running: false
    onExited: settleTimer.restart()
  }

  Process {
    id: dndProc
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.dnd = text.trim() === "on"
    }
  }

  IpcHandler {
    target: root.ipcTarget
    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
    function refresh(): string { root.refresh(); return "ok" }
    // Also the only way to exercise the filter without a keyboard: a
    // layer-shell panel holds a focus grab, so synthesised keys go to the
    // window underneath and dismiss the panel instead of typing into it.
    function search(q: string): string { root.query = q; return String(root.rows.length) }
    function clear(): string { root.clearAll(); return "ok" }
    function toggleDnd(): string { root.toggleDnd(); return "ok" }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    fontFamily: root.fontFamily
    text: root.bellGlyph
    tooltipText: root.liveCount > 0 ? root.liveCount + " notifications" : "Notifications"
    active: root.dnd
    onPressed: function(buttonCode) {
      if (buttonCode === Qt.RightButton) root.toggleDnd()
      else root.toggle()
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: searchField
    contentWidth: panel.fittedContentWidth(Style.space(420))
    contentHeight: panel.fittedContentHeight(header.implicitHeight + (root.hasRows ? list.anchors.topMargin + rowColumn.implicitHeight : 0), Style.space(560))

    ColumnLayout {
      id: header
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      spacing: Style.space(8)

      RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: Style.space(12)
        Layout.leftMargin: Style.space(16)
        Layout.rightMargin: Style.space(16)
        spacing: Style.space(8)

        PanelSectionHeader {
          Layout.fillWidth: true
          text: root.dnd ? "Notifications — silenced" : "Notifications"
          fontSize: Style.font.subtitle
        }

        PanelActionButton {
          iconText: root.bellGlyph
          tooltipText: root.dnd ? "Allow notifications" : "Silence notifications"
          foreground: root.foreground
          fontFamily: root.fontFamily
          Layout.alignment: Qt.AlignVCenter
          onClicked: root.toggleDnd()
        }

        PanelActionButton {
          iconText: "󰅙"
          tooltipText: "Clear notifications"
          foreground: root.foreground
          fontFamily: root.fontFamily
          // Hidden rather than disabled: with nothing to clear it is not a
          // control that is temporarily unavailable, it is one with no job.
          visible: root.hasRows || root.searching
          Layout.alignment: Qt.AlignVCenter
          onClicked: root.clearAll()
        }
      }

      TextField {
        id: searchField
        Layout.fillWidth: true
        Layout.leftMargin: Style.space(16)
        Layout.rightMargin: Style.space(16)
        placeholderText: "Search notifications"
        foreground: root.foreground
        text: root.query
        onTextChanged: root.query = text
        Keys.onEscapePressed: {
          if (root.query !== "") root.query = ""
          else root.close()
        }
      }

      Text {
        Layout.fillWidth: true
        Layout.leftMargin: Style.space(16)
        Layout.rightMargin: Style.space(16)
        Layout.topMargin: Style.space(8)
        Layout.bottomMargin: Style.space(16)
        visible: !root.hasRows
        text: root.searching ? "No matches." : "Nothing recent."
        textFormat: Text.PlainText
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
      }
    }

    // Only the rows scroll. The panel is sized from the header and rowColumn,
    // never from this Flickable, which just fills what is left.
    Flickable {
      id: list
      anchors.top: header.bottom
      anchors.topMargin: root.hasRows ? Style.space(8) : 0
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      visible: root.hasRows
      contentWidth: width
      contentHeight: rowColumn.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds

      ColumnLayout {
          id: rowColumn
          width: parent.width
          spacing: Style.space(6)

          Repeater {
            model: root.rows

            delegate: BorderSurface {
              id: rowSurface
              required property var modelData

              Layout.fillWidth: true
              Layout.leftMargin: Style.space(12)
              Layout.rightMargin: Style.space(12)

              implicitHeight: rowContent.implicitHeight + Style.space(20)
              color: Commons.Color.notifications.background
              radius: Style.cornerRadius
              borderSpec: Border.surfaceSpec("notifications", "border",
                rowSurface.modelData.live ? Commons.Color.notifications.countdown : Commons.Color.notifications.border, 1)

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                // Left runs the row's own command, or dismisses when it has
                // none; right always dismisses.
                onClicked: function(mouse) {
                  if (mouse.button === Qt.RightButton) root.dismissRow(rowSurface.modelData)
                  else root.activateRow(rowSurface.modelData)
                }
              }

              RowLayout {
                id: rowContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Style.space(12)
                anchors.rightMargin: Style.space(12)
                spacing: Style.space(10)

                Item {
                  Layout.preferredWidth: Style.space(28)
                  Layout.preferredHeight: Style.space(28)
                  Layout.alignment: Qt.AlignTop
                  Layout.topMargin: Style.space(2)
                  visible: rowIcon.status === Image.Ready || rowSurface.modelData.glyph !== ""

                  Image {
                    id: rowIcon
                    anchors.fill: parent
                    source: root.iconSource(rowSurface.modelData.image !== ""
                      ? rowSurface.modelData.image
                      : rowSurface.modelData.appIcon)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                    visible: status === Image.Ready
                  }

                  Text {
                    id: rowGlyph
                    anchors.centerIn: parent
                    visible: rowIcon.status !== Image.Ready
                    text: rowSurface.modelData.glyph
                    textFormat: Text.PlainText
                    color: Commons.Color.notifications.text
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.icon
                  }
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: Style.space(2)

                  RowLayout {
                    Layout.fillWidth: true
                    spacing: Style.space(6)

                    Text {
                      Layout.fillWidth: true
                      text: rowSurface.modelData.summary !== ""
                        ? rowSurface.modelData.summary
                        : rowSurface.modelData.app
                      textFormat: Text.PlainText
                      color: Commons.Color.notifications.text
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.body
                      elide: Text.ElideRight
                      maximumLineCount: 1
                    }

                    Text {
                      text: root.relativeTime(rowSurface.modelData.timestamp)
                      textFormat: Text.PlainText
                      color: root.dim
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.bodySmall
                    }
                  }

                  Text {
                    Layout.fillWidth: true
                    visible: rowSurface.modelData.body !== ""
                    text: rowSurface.modelData.body
                    textFormat: Text.PlainText
                    color: Qt.darker(Commons.Color.notifications.text, 1.15)
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.bodySmall
                    wrapMode: Text.WordWrap
                    elide: Text.ElideRight
                    maximumLineCount: 2
                  }
                }
              }
            }
          }
        }
    }
  }
}
