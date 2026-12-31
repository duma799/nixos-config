import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

// One picture in the wallpaper picker, with its name while it is selected.
MouseArea {
  id: root
  required property var modelData
  property real shown: 1   // 0 to 1 while the picker opens, and a bit past it
  readonly property bool current: GridView.isCurrentItem
  readonly property bool used: Wallpapers.current === modelData.path

  width: Metrics.wallpaperCell
  height: Metrics.wallpaperCellHeight
  hoverEnabled: true
  cursorShape: Qt.PointingHandCursor

  Item {
    anchors { fill: parent; margins: 6 }
    opacity: Math.min(1, root.shown)
    scale: (0.5 + 0.5 * root.shown) * (root.pressed ? 0.95 : 1)
    transform: Translate { y: (1 - root.shown) * 70 }

    ClippingRectangle {
      anchors.fill: parent
      radius: 14
      color: Theme.highest

      Image {
        id: picture
        anchors.fill: parent
        source: Wallpapers.ready[root.modelData.path] ? root.modelData.thumb : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        scale: root.current || root.containsMouse ? 1.06 : 1
        Behavior on opacity { Ease { duration: Motion.flow } }
        Behavior on scale { Ease { duration: Motion.flow } }
      }
      Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 26
        color: Qt.alpha(Theme.bar, 0.85)
        transform: Translate {
          y: root.current || root.containsMouse ? 0 : 26
          Behavior on y { Ease { duration: Motion.hover } }
        }
        Text {
          anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
          verticalAlignment: Text.AlignVCenter
          horizontalAlignment: Text.AlignHCenter
          text: root.modelData.name
          textFormat: Text.PlainText
          elide: Text.ElideRight
          color: Theme.fg
          font.family: Theme.font
          font.weight: Theme.regular
          font.pixelSize: 11
        }
      }
    }
    Rectangle {
      anchors.fill: parent
      radius: 14
      color: "transparent"
      border.width: root.current ? 3 : 1
      border.color: root.current ? Theme.primary : Theme.outline
    }
    // On the one in use
    Rectangle {
      anchors { right: parent.right; top: parent.top; margins: 8 }
      width: 20
      height: 20
      radius: 10
      color: Theme.primary
      scale: root.used ? 1 : 0
      visible: scale > 0
      Behavior on scale { Spring {} }
      Text {
        anchors.centerIn: parent
        text: "󰄬"
        color: Theme.inkOnPrimary
        font.family: Theme.iconFont
        font.pixelSize: 13
      }
    }
  }
}
