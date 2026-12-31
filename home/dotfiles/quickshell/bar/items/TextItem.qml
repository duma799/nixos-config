import QtQuick

// A text in the bar. On the left and right edge its words are below each other.
BarItem {
  id: root
  property string text
  readonly property var lines: vertical ? text.split(" ") : [text]
  glow: 4   // half a space
  lift: 0

  Grid {
    columns: 1
    horizontalItemAlignment: Grid.AlignHCenter
    Repeater {
      model: root.lines.length
      RollingText {
        required property int index
        text: root.lines[index] ?? ""
        size: root.vertical ? 12 : 14
      }
    }
  }
}
