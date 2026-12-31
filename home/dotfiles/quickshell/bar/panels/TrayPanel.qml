import QtQml
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.controls

// The menu of a tray app. A submenu takes the place of the list, and its title
// leads back.
ColumnLayout {
  id: root
  property var barItem: null       // the TrayItem it belongs to, set by Panel.qml
  property var submenus: []        // the submenus that were entered, innermost last
  signal closeRequested()
  spacing: 1

  readonly property var app: barItem?.app ?? null
  readonly property var submenu: submenus[submenus.length - 1] ?? null
  onAppChanged: submenus = []

  QsMenuOpener {
    id: opener
    menu: root.submenu ?? root.app?.menu ?? null
  }
  // A menu is dropped once nothing has it open, and its submenus with it.
  QsMenuOpener { menu: root.app?.menu ?? null }
  Instantiator {
    model: ScriptModel { values: root.submenus }
    QsMenuOpener { required property var modelData; menu: modelData }
  }

  Header { visible: !root.submenu; title: root.app?.tooltipTitle || root.app?.title || root.app?.id || "" }
  MenuRow {
    visible: root.submenu !== null
    glyph: "󰅁"
    text: root.submenu?.text ?? ""
    onClicked: root.submenus = root.submenus.slice(0, -1)
  }

  Repeater {
    model: opener.children
    Loader {
      id: slot
      required property QsMenuEntry modelData
      Layout.fillWidth: true
      sourceComponent: modelData.isSeparator ? line : row

      Component { id: line; ColumnLayout { Separator {} } }
      Component {
        id: row
        MenuRow {
          readonly property bool checked: slot.modelData.checkState === Qt.Checked
          enabled: slot.modelData.enabled
          text: slot.modelData.text
          trailing: slot.modelData.hasChildren ? "󰅂" : checked ? "󰄬" : ""
          onClicked: {
            if (slot.modelData.hasChildren) { root.submenus = [...root.submenus, slot.modelData]; return }
            slot.modelData.triggered()
            root.closeRequested()
          }
        }
      }
    }
  }
}
