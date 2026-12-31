import QtQuick
import qs.config

// The time, with seconds sliding out while `seconds` is set. On the left and
// right edge the hours, minutes and seconds are below each other.
BarItem {
  id: root
  required property date time
  property bool seconds: false
  property real unfolded: seconds ? 1 : 0
  readonly property bool ticking: unfolded > 0   // also while they fold away
  Behavior on unfolded { Ease { duration: Motion.flow } }
  // Hours only count to 12 in a format with AM or PM, which is cut off again.
  readonly property string hours: Appearance.clock24 ? "HH" : "h"
  glow: 4
  lift: 0

  Grid {
    columns: root.vertical ? 1 : 4
    horizontalItemAlignment: Grid.AlignHCenter
    RollingText { text: Qt.formatTime(root.time, (root.vertical ? root.hours : root.hours + ":mm") + (Appearance.clock24 ? "" : " AP")).split(" ")[0] }
    RollingText { visible: root.vertical; text: Qt.formatTime(root.time, "mm") }
    Item {
      width: tail.implicitWidth * (root.vertical ? 1 : root.unfolded)
      height: tail.implicitHeight * (root.vertical ? root.unfolded : 1)
      clip: true
      RollingText { id: tail; text: Qt.formatTime(root.time, root.vertical ? "ss" : ":ss") }
    }
    RollingText {
      visible: !Appearance.clock24
      text: (root.vertical ? "" : " ") + Qt.formatTime(root.time, "AP")
      size: root.vertical ? 11 : 14
    }
  }
}
