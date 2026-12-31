import QtQuick
import QtQuick.Layouts
import qs.config

// The fixed colors, and before them a symbol for the usual one.
RowLayout {
  id: root
  property string glyph
  property string current      // empty for the usual one
  signal chosen(string color)
  spacing: 0

  Repeater {
    model: ["", "#e5484d", "#f0762b", "#e2b714", "#46a758", "#12a594", "#3e82f7", "#8e5cf5", "#e2559b"]
    Item {
      id: swatch
      required property string modelData
      readonly property bool selected: root.current === modelData
      Layout.fillWidth: true
      implicitHeight: 28

      Rectangle {
        anchors.centerIn: parent
        width: 28
        height: 28
        radius: 14
        color: "transparent"
        border.width: 2
        border.color: Theme.primary
        opacity: swatch.selected ? 1 : 0
        Behavior on opacity { Ease { duration: Motion.control } }
      }
      Rectangle {
        anchors.centerIn: parent
        width: 20
        height: 20
        radius: 10
        color: swatch.modelData || Theme.highest
        scale: area.pressed ? 0.85 : area.containsMouse && !swatch.selected ? 1.15 : 1
        Behavior on scale { Spring {} }
        Text {
          anchors.centerIn: parent
          visible: swatch.modelData === ""
          text: root.glyph
          color: Theme.primary
          font.family: Theme.iconFont
          font.pixelSize: 13
        }
      }
      MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.chosen(swatch.modelData)
      }
    }
  }
}
