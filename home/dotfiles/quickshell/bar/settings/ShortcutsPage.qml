import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

Page {
  id: root
  property string listening: ""      // which one waits for new keys
  property string trouble: ""
  onListeningChanged: { Shortcuts.listen(listening !== ""); trouble = ""; if (listening) { catcher.forceActiveFocus(); giveUp.restart() } }
  Component.onDestruction: if (listening) Shortcuts.listen(false)
  Timer { id: giveUp; interval: 10000; onTriggered: root.listening = "" }
  Connections { target: Settings.window?.wayland ?? null; function onActivatedChanged() { if (!Settings.window?.wayland?.activated) root.listening = "" } }

  Item {
    id: catcher
    Keys.onPressed: event => {
      if (!root.listening) return
      event.accepted = true
      if ([Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_AltGr, Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_CapsLock].includes(event.key)) return
      const id = root.listening
      const held = [[Qt.MetaModifier, "SUPER"], [Qt.ControlModifier, "CTRL"], [Qt.AltModifier, "ALT"], [Qt.ShiftModifier, "SHIFT"]].filter(([flag]) => event.modifiers & flag).map(([, name]) => name)
      if (!held.length && event.key === Qt.Key_Escape) { root.listening = ""; return }
      if (!held.length && event.key === Qt.Key_Backspace) { root.listening = ""; Shortcuts.setKeys(id, "none"); return }
      const alone = event.key >= Qt.Key_F1 && event.key <= Qt.Key_F35 || event.key === Qt.Key_Print
      if (!alone && !held.some(name => name !== "SHIFT")) { root.trouble = "Hold Cmd, Ctrl or Alt with it"; return }
      const keys = [...held, `code:${event.nativeScanCode}`].join(" + ")
      const owner = Shortcuts.owner(keys, id)
      if (owner) { root.trouble = `Taken by ${owner.text ? `“${owner.text}”` : "another shortcut"}`; return }
      root.listening = ""
      Shortcuts.setKeys(id, keys)
    }
  }
  TextBox { id: search; Layout.fillWidth: true; hint: "Search shortcuts" }
  Note { text: "Click the keys to change them. Backspace takes them away, Esc leaves them." }

  Repeater {
    model: Shortcuts.matching(search.text)
    Card {
      id: section
      required property var modelData
      title: modelData.name
      gap: 6
      Repeater {
        model: section.modelData.rows
        SettingRow {
          id: row
          required property var modelData
          title: modelData.text
          readonly property bool waiting: modelData.binds.some(bind => bind.id === root.listening)
          note: waiting ? root.trouble : ""
          Repeater {
            model: row.modelData.binds
            RowLayout {
              id: bind
              required property var modelData
              readonly property bool waiting: root.listening === modelData.id
              spacing: 2
              IconButton { visible: bind.modelData.keys !== bind.modelData.id && !bind.waiting; glyph: "󰕌"; onClicked: Shortcuts.setKeys(bind.modelData.id, "") }
              MouseArea {
                implicitWidth: caps.visible ? caps.width + 8 : button.width
                implicitHeight: 28
                enabled: !bind.modelData.fixed
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.listening = bind.waiting ? "" : bind.modelData.id
                Rectangle { anchors.fill: parent; radius: 8; color: Theme.primary; opacity: parent.containsMouse && caps.visible ? 0.2 : 0 }
                KeyCaps { id: caps; anchors.centerIn: parent; visible: !bind.waiting && bind.modelData.keys !== "none"; keys: bind.modelData.keys }
                PillButton { id: button; anchors.centerIn: parent; visible: !caps.visible; text: bind.waiting ? "Press the keys…" : "None"; onClicked: root.listening = bind.waiting ? "" : bind.modelData.id }
              }
            }
          }
        }
      }
    }
  }
}
