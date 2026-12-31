import QtQuick
import QtQuick.Layouts
import qs.config

// One line of an app menu.
Item {
  id: root
  property string text
  property string glyph: ""      // in front of the text
  property string trailing: ""   // at the right end
  signal clicked()

  Layout.fillWidth: true
  implicitHeight: 28
  opacity: enabled ? 1 : 0.45

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: Theme.primary
    opacity: area.pressed ? 0.24 : area.containsMouse ? 0.14 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  RowLayout {
    anchors.fill: parent
    anchors.leftMargin: 6
    anchors.rightMargin: 8
    spacing: 6
    Text {
      visible: text !== ""
      text: root.glyph
      color: Theme.fgDim
      font.family: Theme.iconFont
      font.pixelSize: 14
    }
    Text {
      Layout.fillWidth: true
      text: root.text
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 12
    }
    Text {
      visible: text !== ""
      text: root.trailing
      color: Theme.fgDim
      font.family: Theme.iconFont
      font.pixelSize: 13
    }
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    onClicked: root.clicked()
  }
}
