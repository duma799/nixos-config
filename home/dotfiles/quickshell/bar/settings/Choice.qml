import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls

// A setting with a list to choose from, which unfolds below it
ColumnLayout {
  id: root
  property alias glyph: row.glyph
  property alias picture: row.picture
  property alias title: row.title
  property alias note: row.note
  property list<string> names
  property int current: -1
  property string other: ""       // shown when it is none of them
  property bool open: false
  signal chosen(int index)
  Layout.fillWidth: true
  spacing: 4

  SettingRow {
    id: row
    PillButton { text: `${root.names[root.current] ?? root.other}  ${root.open ? "▴" : "▾"}`; onClicked: root.open = !root.open }
  }
  Item {
    Layout.fillWidth: true
    implicitHeight: list.implicitHeight * unfolded
    property real unfolded: root.open ? 1 : 0
    Behavior on unfolded { Ease { duration: Motion.unfold } }
    visible: unfolded > 0
    opacity: unfolded
    clip: true
    ColumnLayout {
      id: list
      anchors { left: parent.left; right: parent.right; leftMargin: 34 }
      spacing: 0
      Repeater {
        model: root.open || parent.parent.unfolded > 0 ? root.names : []
        MenuRow {
          required property string modelData
          required property int index
          text: modelData
          trailing: index === root.current ? "󰄬" : ""
          onClicked: { root.open = false; root.chosen(index) }
        }
      }
    }
  }
}
