import QtQuick
import QtQuick.Layouts
import qs.config

// A large switch: filled while it is on, with its state below its name.
Rectangle {
  id: root
  property string glyph
  property string label
  property string status
  property bool on: false
  signal clicked()

  Layout.fillWidth: true
  Layout.preferredWidth: 1     // all of the same width
  implicitHeight: 52
  radius: 14
  color: on ? Theme.primary : Theme.highest
  scale: area.pressed ? 0.96 : 1
  Behavior on color { ColorAnimation { duration: Motion.control } }
  Behavior on scale { Ease { duration: Motion.press } }

  readonly property color ink: on ? Theme.inkOnPrimary : Theme.fg

  Rectangle {
    anchors.fill: parent
    radius: parent.radius
    color: root.on ? Theme.inkOnPrimary : Theme.primary
    opacity: area.containsMouse ? 0.12 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  RowLayout {
    anchors { fill: parent; leftMargin: 14; rightMargin: 10 }
    spacing: 12
    Text {
      Layout.preferredWidth: 20
      horizontalAlignment: Text.AlignHCenter
      text: root.glyph
      color: root.on ? Theme.inkOnPrimary : Theme.primary
      font.family: Theme.iconFont
      font.pixelSize: 18
    }
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      Text {
        Layout.fillWidth: true
        text: root.label
        elide: Text.ElideRight
        color: root.ink
        font.family: Theme.font
        font.weight: Theme.strong
        font.pixelSize: 12
      }
      Text {
        Layout.fillWidth: true
        text: root.status
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: root.ink
        opacity: 0.75
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 10
      }
    }
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
