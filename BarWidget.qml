pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "jonaprieto.timer"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property string version: "0.3.0"
  readonly property var presets: [5, 10, 15, 20, 25]

  property alias totalMs: saved.totalMs
  property alias pausedMs: saved.pausedMs
  property alias endsAt: saved.endsAt
  property real now: Date.now()
  property bool opened: false
  property bool menuOpen: false

  readonly property bool active: totalMs > 0
  readonly property bool running: endsAt > 0
  readonly property real leftMs: running ? Math.max(0, endsAt - now) : pausedMs
  readonly property int leftSeconds: Math.ceil(leftMs / 1000)

  function close() {
    opened = false
    menuOpen = false
  }

  function toggleMenu() {
    var opening = !menuOpen
    close()
    menuOpen = opening
  }

  function open() {
    close()
    opened = true
  }

  function quit() {
    stop()
    bar.run("omarchy plugin disable " + moduleName)
  }

  function save(total, paused, end) {
    now = Date.now()
    totalMs = total
    pausedMs = paused
    endsAt = end
    stateFile.writeAdapter()
  }

  function start(minutes) {
    save(minutes * 60000, 0, Date.now() + minutes * 60000)
  }
  function startCustom() {
    if (!customField.acceptableInput)
      return
    start(Number(customField.text))
  }

  function stepCustom(direction) {
    var steps = Number(customField.text) / 5
    var minutes = (direction > 0 ? Math.floor(steps) + 1 : Math.ceil(steps) - 1) * 5
    customField.text = String(Math.max(1, Math.min(999, minutes)))
  }

  function stop() {
    save(0, 0, 0)
  }

  function togglePause() {
    if (running)
      save(totalMs, Math.max(1, endsAt - Date.now()), 0)
    else if (active)
      save(totalMs, 0, Date.now() + pausedMs)
  }

  function finish() {
    if (!bar || bar.moduleWidgets(moduleName)[0] !== root)
      return
    var minutes = Math.round(totalMs / 60000)
    var body = strings.tn("done.body", minutes).arg(Commons.I18n.formatNumber(minutes))
    stop()
    bar.run("omarchy-notification-send -g 󰔛 " + Util.shellQuote(strings.t("done.title")) + " " + Util.shellQuote(body))
  }

  function twoDigits(value) {
    return (value < 10 ? Commons.I18n.formatNumber(0) : "") + Commons.I18n.formatNumber(value)
  }

  function clockText(separator) {
    return twoDigits(Math.floor(leftSeconds / 60)) + separator + twoDigits(leftSeconds % 60)
  }

  onEndsAtChanged: now = Date.now()

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  FileView {
    id: stateFile
    path: Quickshell.env("XDG_RUNTIME_DIR") + "/jonaprieto.timer.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()

    JsonAdapter {
      id: saved
      property real totalMs: 0
      property real pausedMs: 0
      property real endsAt: 0
    }
  }

  Timer {
    running: root.running
    repeat: true
    interval: Math.max(1, root.leftMs % 1000 || 1000)
    onTriggered: {
      root.now = Date.now()
      if (root.leftMs === 0)
        root.finish()
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: !root.active ? "󰔛" : root.vertical ? root.clockText("\n") : (root.running ? "󰔛 " : "󰏤 ") + root.clockText(":")
    tooltipText: strings.t("title")
    onPressed: function (mouseButton) {
      if (mouseButton === Qt.RightButton)
        root.toggleMenu()
      else if (root.opened)
        root.close()
      else
        root.open()
    }
  }

  PopupCard {
    id: menu
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.menuOpen
    padding: Style.space(8)
    contentWidth: menu.fittedContentWidth(Style.space(160))
    contentHeight: menu.fittedContentHeight(menuColumn.implicitHeight)

    Column {
      id: menuColumn
      width: parent.width

      PopupMenuRow {
        visible: root.active
        text: strings.t(root.running ? "pause" : "resume")
        onTriggered: {
          root.close()
          root.togglePause()
        }
      }

      PopupMenuRow {
        visible: root.active
        text: strings.t("stop")
        onTriggered: {
          root.close()
          root.stop()
        }
      }

      PopupMenuRow {
        text: strings.t("quit")
        onTriggered: {
          root.close()
          root.quit()
        }
      }
    }
  }

  KeyboardPanel {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.opened
    contentWidth: popup.fittedContentWidth(Style.space(360))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)
    focusTarget: customField

    Column {
      id: column
      width: parent.width
      spacing: Style.space(14)

      Text {
        textFormat: Text.PlainText
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.clockText(":")
        color: Commons.Color.popups.text
        opacity: root.running ? 1 : 0.5
        font.family: Style.font.family
        font.pixelSize: Style.space(48)
        font.bold: true
      }

      Rectangle {
        width: parent.width
        height: Style.space(4)
        radius: height / 2
        color: Style.selectedFillFor(Commons.Color.popups.text, Commons.Color.accent)

        Rectangle {
          anchors.left: parent.left
          width: root.active ? parent.width * Math.min(1, root.leftMs / root.totalMs) : 0
          height: parent.height
          radius: parent.radius
          color: Commons.Color.accent
        }
      }

      Row {
        id: presetRow
        width: parent.width
        spacing: Style.space(6)

        Repeater {
          model: root.presets

          Button {
            required property int modelData
            width: (presetRow.width - presetRow.spacing * (root.presets.length - 1)) / root.presets.length
            horizontalPadding: Style.space(4)
            bordered: true
            foreground: Commons.Color.popups.text
            selected: root.totalMs === modelData * 60000
            text: strings.t("preset").arg(Commons.I18n.formatNumber(modelData))
            onClicked: root.start(modelData)
          }
        }
      }

      Column {
        width: parent.width
        spacing: Style.space(6)

        Text {
          textFormat: Text.PlainText
          anchors.left: parent.left
          text: strings.t("custom")
          color: Commons.Color.popups.text
          opacity: 0.7
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
        }

        Row {
          id: customRow
          width: parent.width
          spacing: Style.space(6)

          Button {
            id: customLess
            bordered: true
            foreground: Commons.Color.popups.text
            text: "−"
            onClicked: root.stepCustom(-1)
          }

          TextField {
            id: customField
            width: customRow.width - customRow.spacing * 3 - customLess.width - customMore.width - customStart.width
            height: customStart.height
            foreground: Commons.Color.popups.text
            horizontalAlignment: TextInput.AlignHCenter
            text: "30"
            inputMethodHints: Qt.ImhDigitsOnly
            validator: IntValidator {
              bottom: 1
              top: 999
            }
            onActiveFocusChanged: if (activeFocus)
              selectAll()
            onAccepted: root.startCustom()
            Keys.onEscapePressed: root.close()
          }

          Button {
            id: customMore
            bordered: true
            foreground: Commons.Color.popups.text
            text: "+"
            onClicked: root.stepCustom(1)
          }

          Button {
            id: customStart
            bordered: true
            foreground: Commons.Color.popups.text
            enabled: customField.acceptableInput
            opacity: enabled ? 1 : 0.4
            iconText: "󰐊"
            text: strings.t("start")
            onClicked: root.startCustom()
          }
        }
      }

      Row {
        id: controlRow
        width: parent.width
        spacing: Style.space(6)
        enabled: root.active
        opacity: root.active ? 1 : 0.4

        Button {
          width: (controlRow.width - controlRow.spacing) / 2
          bordered: true
          foreground: Commons.Color.popups.text
          iconText: root.active && !root.running ? "󰐊" : "󰏤"
          text: strings.t(root.active && !root.running ? "resume" : "pause")
          onClicked: root.togglePause()
        }

        Button {
          width: (controlRow.width - controlRow.spacing) / 2
          bordered: true
          foreground: Commons.Color.popups.text
          iconText: "󰓛"
          text: strings.t("stop")
          onClicked: root.stop()
        }
      }

      Text {
        textFormat: Text.PlainText
        anchors.right: parent.right
        text: "v" + root.version
        color: Commons.Color.popups.text
        opacity: 0.5
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }
  }
}
