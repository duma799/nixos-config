import QtQuick
import qs.config

// A line of text in which letters that change roll over to the new one.
Row {
  id: root
  property string text
  property int size: 14

  Repeater {
    model: root.text.length
    Item {
      id: letter
      required property int index
      // A space at the end of a text has no width, one that cannot break does.
      readonly property string wanted: root.text.charAt(index).replace(" ", " ")
      property string before: ""
      property string now: ""
      property real rolled: 1

      width: metrics.advanceWidth
      height: next.implicitHeight
      clip: rolling.running
      Behavior on width { enabled: rolling.running; Ease { duration: Motion.roll } }

      Component.onCompleted: now = wanted
      onWantedChanged: {
        if (!wanted || !now) return
        before = now
        now = wanted
        rolling.restart()
      }

      SequentialAnimation {
        id: rolling
        PropertyAction { target: letter; property: "rolled"; value: 0 }
        PauseAnimation { duration: (root.text.length - 1 - letter.index) * Motion.rollStep }
        Spring { target: letter; property: "rolled"; to: 1; duration: Motion.roll }
      }

      TextMetrics { id: metrics; font: next.font; text: letter.now }
      BarText { font.pixelSize: root.size; y: letter.rolled * height; visible: rolling.running; text: letter.before; opacity: 1 - letter.rolled }
      BarText { id: next; font.pixelSize: root.size; y: (letter.rolled - 1) * height; text: letter.now; opacity: letter.rolled }
    }
  }
}
