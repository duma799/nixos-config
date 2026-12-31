import QtQuick
import qs.config
import qs.items
import qs.services

// The logo of one app. It pops up from below when the first window of the app
// opens and sinks away with the last one, while its neighbours make room.
Item {
  id: root
  required property string app           // the name of its icon, empty if it has none
  property alias here: presence.here
  signal gone()

  width: Metrics.appCell * Math.max(0, presence.shown)
  height: Metrics.workspaceHeight

  Presence { id: presence; onGone: root.gone() }

  Upright {
    anchors.centerIn: parent
    opacity: Math.max(0, Math.min(1, presence.shown))
    scale: 0.2 + 0.8 * presence.shown

    Item {
      width: Metrics.appIcon
      height: Metrics.appIcon
      transform: Translate { y: (1 - presence.shown) * 14 }

      Image {
        anchors.fill: parent
        source: Apps.iconSource(root.app)
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
        mipmap: true
      }
      Text {
        anchors.centerIn: parent
        visible: root.app === ""
        text: "󰖯"
        color: Theme.fg
        font.family: Theme.iconFont
        font.pixelSize: Metrics.appIcon
      }
    }
  }
}
