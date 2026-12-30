import QtQuick
import QtQuick.Layouts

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
  Layout.bottomMargin: 4
  spacing: 8

  Text {
    text: root.title
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: 15
    font.weight: Font.DemiBold
    Layout.fillWidth: true
  }
  Text {
    visible: root.trailing !== ""
    text: root.trailing
    color: Theme.fgDim
    font.family: Theme.font
    font.pixelSize: 14
  }
  Switch {
    visible: root.hasSwitch
    checked: root.checked
    onToggled: root.toggled()
  }
}
