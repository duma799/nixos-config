import QtQuick
import Quickshell
import qs.config
import qs.services

// One app in the grid. A right click pins it to the bar or takes it off again,
// and so does the button that comes up in its corner. It can also be dragged there.
MouseArea {
  id: root
  required property DesktopEntry modelData
  property real shown: 1   // 0 to 1 while the launcher opens, and a bit past it
  readonly property bool current: GridView.isCurrentItem
  readonly property bool pinned: Pins.has(modelData.id)
  signal launched()
  signal dragged(point at)         // in the window
  signal dropped()

  width: Metrics.launcherCell
  height: Metrics.launcherCell
  hoverEnabled: true
  acceptedButtons: Qt.LeftButton | Qt.RightButton
  onClicked: mouse => {
    if (moving) return
    if (mouse.button === Qt.RightButton) Pins.toggle(modelData.id); else launched()
  }
  preventStealing: true            // the list would scroll along
  property bool moving: false
  property point start
  onPressed: mouse => { moving = false; start = Qt.point(mouse.x, mouse.y) }
  onPositionChanged: mouse => {
    if (!(pressedButtons & Qt.LeftButton)) return
    if (!moving && Math.hypot(mouse.x - start.x, mouse.y - start.y) < 12) return
    moving = true
    dragged(mapToItem(null, mouse.x, mouse.y))
  }
  onReleased: if (moving) dropped()
  onCanceled: if (moving) dropped()

  Rectangle {
    anchors.fill: parent
    radius: 18
    color: Theme.primary
    opacity: root.containsMouse && !root.current ? 0.12 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }

  Item {
    anchors.fill: parent
    opacity: Math.min(1, root.shown) * (Pins.dragged === root.modelData.id ? 0.35 : 1)
    scale: 0.4 + 0.6 * root.shown
    transform: Translate { y: (1 - root.shown) * 70 }

    Item {
      id: picture
      anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 16 }
      width: Metrics.launcherIcon
      height: Metrics.launcherIcon
      scale: root.pressed ? 0.9 : root.current ? 1.1 : 1
      Behavior on scale { Spring {} }

      Image {
        id: icon
        anchors.fill: parent
        source: Apps.iconSource(root.modelData.icon)
        sourceSize: Qt.size(128, 128)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        mipmap: true
      }
      // Apps without an icon get their first letter.
      Rectangle {
        anchors.fill: parent
        visible: icon.status === Image.Null || icon.status === Image.Error
        radius: 16
        color: Theme.highest
        Text {
          anchors.centerIn: parent
          text: root.modelData.name.charAt(0).toUpperCase()
          color: Theme.primary
          font.family: Theme.font
          font.weight: Theme.strong
          font.pixelSize: 28
        }
      }
    }

    Text {
      anchors { left: parent.left; right: parent.right; margins: 8; bottom: parent.bottom; bottomMargin: 13 }
      horizontalAlignment: Text.AlignHCenter
      text: root.modelData.name
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: root.current ? Theme.primary : Theme.fg
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 13
    }
  }

  Rectangle {
    anchors { right: parent.right; top: parent.top; margins: 8 }
    width: 26
    height: 26
    radius: 13
    color: root.pinned ? Theme.primary : Theme.highest
    readonly property bool wanted: root.pinned || root.containsMouse || corner.containsMouse
    opacity: wanted ? Math.min(1, root.shown) : 0
    scale: corner.pressed ? 0.85 : corner.containsMouse ? 1.12 : 1
    Behavior on opacity { enabled: root.shown === 1; Ease { duration: Motion.control } }
    Behavior on scale { Ease { duration: Motion.press } }
    Text {
      anchors.centerIn: parent
      text: root.pinned ? "󰐃" : "󰤱"
      color: root.pinned ? Theme.inkOnPrimary : Theme.fg
      font.family: Theme.iconFont
      font.pixelSize: 14
    }
    MouseArea {
      id: corner
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: Pins.toggle(root.modelData.id)
    }
  }
}
