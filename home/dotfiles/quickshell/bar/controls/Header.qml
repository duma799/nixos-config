import QtQuick
import QtQuick.Layouts
import qs.config

RowLayout {
  id: root
  property string title
  property string trailing: ""
  property bool hasSwitch: false
  property bool checked: false
  signal toggled()

  Layout.fillWidth: true
  Layout.leftMargin: 6
  Layout.rightMargin: 4
  Layout.bottomMargin: 2
  spacing: 8

  Text {
    text: root.title
    textFormat: Text.PlainText
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: 13
    font.weight: Theme.strong
    Layout.fillWidth: true
  }
  Text {
    visible: root.trailing !== ""
    text: root.trailing
    color: Theme.fgDim
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 12
  }
  Switch {
    visible: root.hasSwitch
    checked: root.checked
    onToggled: root.toggled()
  }
}
