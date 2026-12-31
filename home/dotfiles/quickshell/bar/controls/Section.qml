import QtQuick
import QtQuick.Layouts
import qs.config

// A line that unfolds what belongs to it, with a summary of that at its end.
Item {
  id: root
  property string glyph
  property string title
  property string status
  property bool open: false
  default property alias content: column.data
  signal toggled()

  property real unfolded: open ? 1 : 0
  Behavior on unfolded { Ease { duration: Motion.unfold } }

  Layout.fillWidth: true
  implicitHeight: head.height + (column.implicitHeight + 14) * unfolded

  Rectangle {
    id: head
    width: parent.width
    height: 40
    radius: 12
    color: Theme.highest
    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      color: Theme.primary
      opacity: area.pressed ? 0.24 : area.containsMouse ? 0.14 : 0
      Behavior on opacity { Ease { duration: Motion.control } }
    }
    RowLayout {
      anchors { fill: parent; leftMargin: 14; rightMargin: 12 }
      spacing: 12
      Text {
        Layout.preferredWidth: 18
        horizontalAlignment: Text.AlignHCenter
        text: root.glyph
        color: Theme.primary
        font.family: Theme.iconFont
        font.pixelSize: 16
      }
      Text {
        text: root.title
        color: Theme.fg
        font.family: Theme.font
        font.weight: Theme.strong
        font.pixelSize: 12
      }
      Text {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignRight
        text: root.status
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.fgDim
        opacity: 1 - root.unfolded
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 11
      }
      Text {
        text: "󰅀"
        rotation: root.unfolded * 180
        color: Theme.fgDim
        font.family: Theme.iconFont
        font.pixelSize: 15
      }
    }
    MouseArea {
      id: area
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.toggled()
    }
  }
  Item {
    anchors { top: head.bottom; bottom: parent.bottom; left: parent.left; right: parent.right }
    clip: true
    visible: root.unfolded > 0
    opacity: root.unfolded
    ColumnLayout {
      id: column
      y: 8
      width: parent.width
      spacing: 6
    }
  }
}
