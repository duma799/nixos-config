import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// The ways to leave: with the arrows and Enter, by letter, or by click. Those
// that would lose open work ask for a second time.
Dialog {
  id: root
  cardWidth: tiles.implicitWidth + Metrics.dialogPadding * 2
  property int current: 0
  property int armed: -1      // waits for its second time
  onOpening: { current = 0; armed = -1 }
  onDismissed: close()
  onCurrentChanged: armed = -1

  readonly property var choices: [
    { label: "Lock", key: Qt.Key_L, glyph: "󰌾", command: ["loginctl", "lock-session"] },
    { label: "Sleep", key: Qt.Key_S, glyph: "󰒲", command: ["systemctl", "suspend"] },
    { label: "Log Out", key: Qt.Key_O, glyph: "󰍃", command: ["uwsm", "stop"], asks: "log out" },
    { label: "Restart", key: Qt.Key_R, glyph: "󰜉", command: ["systemctl", "reboot"], asks: "restart" },
    { label: "Shut Down", key: Qt.Key_P, glyph: "󰐥", command: ["systemctl", "poweroff"], asks: "shut down" },
  ]
  function choose(index) {
    current = index
    if (choices[index].asks && armed !== index) { armed = index; return }
    close()
    leaving.command = choices[index].command
    leaving.restart()
  }
  // First the menu goes away, or it would be there again after unlocking.
  Timer {
    id: leaving
    property list<string> command
    interval: Motion.dialogClose + 60
    onTriggered: Quickshell.execDetached(command)
  }

  // For the keyboard shortcut: qs -c bar ipc call power toggle
  IpcHandler {
    target: "power"
    function toggle(): void { if (root.open) root.close(); else root.show() }
  }

  Column {
    width: parent.width
    spacing: 14
    focus: true
    Keys.onPressed: event => {
      const count = root.choices.length
      const letter = root.choices.findIndex(choice => choice.key === event.key)
      const chosen = letter >= 0 ? letter : [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key) ? root.current : -1
      // A key that is held down is not a second time.
      if (chosen >= 0) { if (!event.isAutoRepeat) root.choose(chosen) }
      else if ([Qt.Key_Right, Qt.Key_Tab, Qt.Key_Down].includes(event.key)) root.current = (root.current + 1) % count
      else if ([Qt.Key_Left, Qt.Key_Backtab, Qt.Key_Up].includes(event.key)) root.current = (root.current + count - 1) % count
      else return
      event.accepted = true
    }

    Row {
      id: tiles
      spacing: 10
      Repeater {
        model: root.choices
        Rectangle {
          id: tile
          required property var modelData
          required property int index
          readonly property bool selected: root.current === index
          readonly property bool armed: root.armed === index
          readonly property color ink: armed ? Theme.bar : selected ? Theme.inkOnPrimary : Theme.fg
          width: 104
          height: 104
          radius: 20
          color: armed ? Theme.error : selected ? Theme.primary : Theme.highest
          scale: area.pressed ? 0.95 : 1
          Behavior on color { ColorAnimation { duration: Motion.control } }
          Behavior on scale { Ease { duration: Motion.press } }

          Text {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 22 }
            text: tile.modelData.glyph
            color: tile.selected ? tile.ink : Theme.primary
            font.family: Theme.iconFont
            font.pixelSize: 34
          }
          Text {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 }
            text: tile.modelData.label
            color: tile.ink
            font.family: Theme.font
            font.weight: Theme.strong
            font.pixelSize: 13
          }
          MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: root.current = tile.index   // not on entering, the card may open under the pointer
            onClicked: root.choose(tile.index)
          }
        }
      }
    }
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.armed >= 0 ? `Once more to ${root.choices[root.armed].asks}. Open work will be lost.` : "L, S, O, R or P, or the arrows and Enter"
      color: root.armed >= 0 ? Theme.error : Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 12
    }
  }
}
