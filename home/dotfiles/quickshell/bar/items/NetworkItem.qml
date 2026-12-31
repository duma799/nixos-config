import Quickshell
import Quickshell.Networking

BarItem {
  id: root
  panel: "Network"

  readonly property var devices: Networking.devices.values
  readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi)
    ?.networks.values.find(n => n.connected) ?? null
  readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
  readonly property int strength: wifi ? Math.round(wifi.signalStrength * 100) : 0

  onRightClicked: Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--class", "TUI.float", "-e", "nmtui"])

  Icon {
    width: 16
    height: root.wired && !root.wifi ? 14 : 12
    name: root.wifi ? `wifi-${root.strength >= 67 ? 3 : root.strength >= 34 ? 2 : 1}`
        : root.wired ? "ethernet" : "wifi-0"
  }
}
