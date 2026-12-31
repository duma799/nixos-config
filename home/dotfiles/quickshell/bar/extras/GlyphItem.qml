import QtQuick
import qs.config
import qs.items

// A symbol in the bar, with a short text beside it if there is one.
BarItem {
  id: root
  property string glyph
  property string text
  property color tint: Theme.fg

  Grid {
    columns: root.vertical ? 1 : 2
    spacing: root.vertical ? 1 : 4
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
    Item {
      width: 16
      height: 14
      Text {
        anchors.centerIn: parent
        text: root.glyph
        color: root.tint
        font.family: Theme.iconFont
        font.pixelSize: 15
        Behavior on color { ColorAnimation { duration: Motion.flow } }
      }
    }
    RollingText { visible: root.text !== ""; text: root.text; size: root.vertical ? 11 : 13 }
  }
}
