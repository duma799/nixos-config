import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
  id: root
  signal accepted(string password)
  signal cancelled()

  Layout.fillWidth: true
  implicitHeight: 26
  radius: 8
  color: Theme.highest
  border.color: input.activeFocus ? Theme.primary : "transparent"

  onVisibleChanged: if (visible) { input.clear(); input.forceActiveFocus() }

  TextInput {
    id: input
    anchors.fill: parent
    anchors.leftMargin: 8
    anchors.rightMargin: 8
    verticalAlignment: TextInput.AlignVCenter
    echoMode: TextInput.Password
    clip: true
    color: Theme.fg
    selectionColor: Theme.primary
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 12
    onAccepted: if (text) root.accepted(text)
    Keys.onEscapePressed: root.cancelled()

    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: !input.text
      text: "Password, then Enter"
      color: Theme.fgDim
      opacity: 0.6
      font: input.font
    }
  }
}
