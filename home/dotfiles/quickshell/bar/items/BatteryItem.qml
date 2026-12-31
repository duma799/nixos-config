import QtQuick
import Quickshell.Services.UPower
import qs.config

BarItem {
  id: root
  panel: "Battery"

  readonly property var battery: UPower.displayDevice
  readonly property int level: Math.round(battery.percentage * 100)
  readonly property bool charging: battery.state === UPowerDeviceState.Charging
    || battery.state === UPowerDeviceState.PendingCharge
  property color tint: charging ? Theme.primary
    : level <= 10 ? Theme.error
    : level <= 20 ? Theme.warn : Theme.fg

  visible: battery.isPresent
  Behavior on tint { ColorAnimation { duration: Motion.flow } }

  Item {
    width: 11
    height: 14

    Rectangle {
      x: 4
      width: 3
      height: 2
      color: Qt.alpha(Theme.fg, 0.6)
    }
    Item {
      y: 2
      width: 11
      height: 12
      Rectangle {
        anchors.fill: parent
        radius: 2
        color: Qt.alpha(root.tint, root.level <= 20 && !root.charging ? 0.3 : 0.45)
      }
      // Clips from the top so the bottom corners stay round at any level.
      Item {
        anchors.bottom: parent.bottom
        width: parent.width
        height: parent.height * Math.min(1, Math.ceil(root.level / 5) / 20)
        Behavior on height { Ease { duration: Motion.flow } }
        clip: true
        Rectangle {
          anchors.bottom: parent.bottom
          width: 11
          height: 12
          radius: 2
          color: root.tint
        }
      }
    }
  }
}
