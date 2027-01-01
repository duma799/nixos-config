import QtQuick
import qs.config

// A line to type in.
FocusScope {
  id: root
  readonly property alias text: input.text
  property string hint
  property bool secret: false
  property int size: 14
  property alias radius: frame.radius
  signal accepted()
  signal cancelled(var event)   // Escape, which goes on to what is around it unless accepted
  function clear() { input.clear() }
  function take() { input.forceActiveFocus() }

  implicitHeight: 40

  Rectangle {
    id: frame
    anchors.fill: parent
    radius: 12
    color: Theme.highest
    border.color: input.activeFocus ? Theme.primary : Theme.outline
  }
  TextInput {
    id: input
    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
    focus: true
    verticalAlignment: TextInput.AlignVCenter
    echoMode: root.secret ? TextInput.Password : TextInput.Normal
    clip: true
    color: Theme.fg
    selectionColor: Theme.primary
    selectedTextColor: Theme.inkOnPrimary
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: root.size
    onAccepted: root.accepted()
    Keys.onEscapePressed: event => { event.accepted = false; root.cancelled(event) }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: !input.text
      text: root.hint
      color: Theme.fgDim
      opacity: 0.6
      font: input.font
    }
  }
}
