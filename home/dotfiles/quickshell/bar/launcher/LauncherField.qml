import QtQuick
import qs.config

// The search field. It keeps the keyboard and passes the keys that move the
// selection on.
Rectangle {
  id: root
  readonly property alias text: input.text
  property string hint: "Search apps"
  signal accepted()
  signal cancelled()
  signal next()
  signal previous()
  signal up()
  signal down()
  signal other(var event)      // any other key, to be taken with event.accepted

  function clear() { input.clear() }

  height: 50
  radius: 16
  color: Theme.highest
  clip: true

  Text {
    id: symbol
    anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
    text: "󰍉"
    color: Theme.primary
    font.family: Theme.iconFont
    font.pixelSize: 20
  }
  TextInput {
    id: input
    anchors { left: symbol.right; right: parent.right; margins: 14; verticalCenter: parent.verticalCenter }
    focus: true
    clip: true
    color: Theme.fg
    selectionColor: Theme.primary
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 17

    onAccepted: root.accepted()
    Keys.onEscapePressed: root.cancelled()
    Keys.onUpPressed: root.up()
    Keys.onDownPressed: root.down()
    Keys.onLeftPressed: root.previous()
    Keys.onRightPressed: root.next()
    Keys.onTabPressed: root.next()
    Keys.onBacktabPressed: root.previous()
    Keys.onPressed: event => {
      root.other(event)
      if (event.accepted || !(event.modifiers & Qt.ControlModifier)) return
      const moves = { [Qt.Key_J]: root.down, [Qt.Key_K]: root.up, [Qt.Key_N]: root.next, [Qt.Key_P]: root.previous }
      if (!moves[event.key]) return
      moves[event.key]()
      event.accepted = true
    }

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
