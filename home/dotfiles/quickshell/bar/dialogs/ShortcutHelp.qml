import QtQuick
import Quickshell.Io
import qs.config
import qs.controls
import qs.services

// All shortcuts at once, which can be searched. They are changed in the settings.
Dialog {
  id: root
  cardWidth: Math.min(1180, (screen?.width ?? 1280) - 80)
  onDismissed: close()
  onOpening: { field.clear(); field.take(); view.contentY = 0 }

  // qs -c bar ipc call shortcuts toggle
  IpcHandler {
    target: "shortcuts"
    function toggle(): void { if (root.open) root.close(); else root.show() }
  }

  // Each section goes to the column that is the shortest so far.
  readonly property int columns: 3
  readonly property var spread: {
    const lists = Array.from({ length: columns }, () => ({ size: 0, sections: [] }))
    for (const section of Shortcuts.matching(field.text)) {
      const shortest = lists.reduce((best, list) => list.size < best.size ? list : best)
      shortest.sections.push(section)
      shortest.size += section.rows.length + 1.8
    }
    return lists.map(list => list.sections)
  }

  Column {
    width: parent.width
    spacing: 16
    TextBox { id: field; width: parent.width; focus: true; hint: "Search shortcuts"; onCancelled: root.close() }
    Flickable {
      id: view
      width: parent.width
      height: Math.min(contentHeight, (root.screen?.height ?? 900) - 260)
      contentHeight: lists.height
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      Scroll { view: view }
      Row {
        id: lists
        spacing: 32
        Repeater {
          model: root.visible ? root.spread : []
          Column {
            id: list
            required property var modelData
            width: (view.width - lists.spacing * (root.columns - 1)) / root.columns
            spacing: 18
            Repeater {
              model: list.modelData
              Column {
                id: section
                required property var modelData
                width: list.width
                spacing: 7
                Text {
                  text: section.modelData.name
                  color: Theme.primary
                  font.family: Theme.font
                  font.weight: Theme.strong
                  font.pixelSize: 13
                }
                Repeater {
                  model: section.modelData.rows
                  Item {
                    id: row
                    required property var modelData
                    readonly property var binds: modelData.binds.filter(bind => bind.keys !== "none").slice(0, 2)
                    width: section.width
                    height: Math.max(22, keys.height)
                    Text {
                      anchors { left: parent.left; right: keys.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                      text: row.modelData.text
                      wrapMode: Text.Wrap
                      maximumLineCount: 2
                      elide: Text.ElideRight
                      color: Theme.fg
                      font.family: Theme.font
                      font.weight: Theme.regular
                      font.pixelSize: 12
                    }
                    Column {
                      id: keys
                      anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                      spacing: 3
                      Repeater {
                        model: row.binds
                        KeyCaps { required property var modelData; anchors.right: parent.right; keys: modelData.keys }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
    Text {
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      text: root.spread[0].length ? "Change them in Settings, under Shortcuts" : "No shortcut like that"
      color: Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 12
    }
  }
}
