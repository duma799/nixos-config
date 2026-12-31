import Quickshell
import Quickshell.Bluetooth
import qs.config

BarItem {
  id: root
  panel: "Bluetooth"

  readonly property bool on: Bluetooth.defaultAdapter?.enabled ?? false
  readonly property var connected: on ? Bluetooth.defaultAdapter.devices.values.filter(d => d.connected) : []

  onRightClicked: Quickshell.execDetached(["uwsm", "app", "--", "blueman-manager"])

  Icon {
    width: 9
    height: 12
    name: "bluetooth"
    color: !root.on ? Qt.alpha(Theme.fg, 0.45) : root.connected.length ? Theme.primary : Theme.fg
  }
}
