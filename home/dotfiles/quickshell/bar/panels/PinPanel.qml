import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

// The menu of a pinned app: its windows, what else it can open, and its place.
ColumnLayout {
  id: root
  property var barItem: null       // the PinItem it belongs to, set by Panel.qml
  signal closeRequested()
  spacing: 1

  readonly property string app: barItem?.app ?? ""
  readonly property var entry: barItem?.entry ?? null
  readonly property var windows: barItem?.windows ?? []
  readonly property int place: Pins.ids.indexOf(app)
  readonly property bool vertical: barItem?.vertical ?? false

  Header { title: root.entry?.name ?? "" }
  Repeater {
    model: root.windows
    MenuRow {
      required property var modelData
      glyph: "󰖯"
      text: modelData.title || root.entry?.name || ""
      onClicked: { root.closeRequested(); Workspaces.focusWindow(modelData) }
    }
  }
  Separator { visible: root.windows.length > 0 }

  MenuRow {
    glyph: "󰐕"
    text: root.windows.length ? "New window" : "Open"
    onClicked: { Apps.launch(root.entry); root.closeRequested() }
  }
  Repeater {
    model: Array.from(root.entry?.actions ?? []).filter(action => action.id !== "new-window")
    MenuRow {
      required property var modelData
      glyph: "󰅂"
      text: modelData.name
      onClicked: { Apps.run(root.entry, modelData.command); root.closeRequested() }
    }
  }
  Separator {}

  MenuRow {
    visible: root.place > 0
    glyph: root.vertical ? "󰁝" : "󰁍"
    text: root.vertical ? "Move up" : "Move left"
    onClicked: { Pins.move(root.app, -1); root.closeRequested() }
  }
  MenuRow {
    visible: root.place >= 0 && root.place < Pins.ids.length - 1
    glyph: root.vertical ? "󰁅" : "󰁔"
    text: root.vertical ? "Move down" : "Move right"
    onClicked: { Pins.move(root.app, 1); root.closeRequested() }
  }
  MenuRow {
    glyph: "󰐄"
    text: "Unpin"
    onClicked: { const app = root.app; root.closeRequested(); Pins.toggle(app) }
  }
  MenuRow {
    visible: root.windows.length > 0
    glyph: "󰅖"
    text: root.windows.length > 1 ? "Close all windows" : "Close window"
    onClicked: { const windows = root.windows; root.closeRequested(); windows.forEach(Overview.closeWindow) }
  }
}
