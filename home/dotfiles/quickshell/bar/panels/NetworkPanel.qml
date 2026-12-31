import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs.config
import qs.controls

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 2
  property int listHeight: 250     // before it scrolls

  readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property bool wired: Networking.devices.values.some(d => d.type === DeviceType.Wired && d.connected)
  readonly property bool on: !!wifi && Networking.wifiEnabled

  property string selected: ""   // the network that shows its password field or buttons
  property string failed: ""     // the last one that did not connect
  readonly property bool keepOpen: selected !== ""   // typing needs the keyboard

  // One entry per name: the connected access point, else the strongest.
  readonly property var networks: {
    const best = {}
    for (const n of on ? wifi.networks.values : []) {
      const other = best[n.name]
      if (n.name && (!other || n.connected || (!other.connected && n.signalStrength > other.signalStrength))) best[n.name] = n
    }
    return Object.values(best).sort((a, b) =>
      (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength))
  }

  // Not at once: starting a scan would make the opening stutter, and passing
  // over the bar should not start one every time.
  Timer { running: root.on; interval: Motion.open + 200; onTriggered: root.wifi.scannerEnabled = true }
  Component.onDestruction: if (wifi) wifi.scannerEnabled = false

  function needsPassword(n) { return !n.known && n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe }
  function status(n) {
    if (n.state === ConnectionState.Connecting) return "Connecting…"
    if (n.state === ConnectionState.Disconnecting) return "Disconnecting…"
    if (n.connected) return "Connected"
    if (failed === n.name) return "Couldn't connect"
    return n.known ? "Saved" : ""
  }
  function choose(n) {
    failed = ""
    if (n.connected || needsPassword(n)) selected = selected === n.name ? "" : n.name
    else { selected = ""; n.connect() }
  }

  Header {
    title: "Wi-Fi"
    hasSwitch: !!root.wifi
    checked: root.on
    onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
  }

  Note { visible: root.wired; text: "Ethernet"; value: "Connected" }
  Note {
    visible: !root.on || !root.networks.length
    text: !root.wifi ? "No Wi-Fi device" : !root.on ? "Wi-Fi is off" : "Searching…"
  }

  Flickable {
    id: scrolled
    visible: root.networks.length > 0
    Layout.fillWidth: true
    Layout.preferredHeight: Math.min(list.implicitHeight, root.listHeight)
    contentHeight: list.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    Scroll { view: scrolled }

    ColumnLayout {
      id: list
      width: parent.width
      spacing: 2

      Repeater {
        // Keeps the rows, and a half typed password, when the list changes.
        model: ScriptModel { values: root.networks }
        ColumnLayout {
          id: entry
          required property var modelData
          readonly property bool open: root.selected === modelData.name
          Layout.fillWidth: true
          spacing: 2

          Connections {
            target: entry.modelData
            function onConnectionFailed(reason) {
              root.failed = entry.modelData.name
              if (reason === ConnectionFailReason.NoSecrets) root.selected = entry.modelData.name
            }
          }

          ListItem {
            glyph: ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.round(entry.modelData.signalStrength * 4)] ?? "󰤯"
            label: entry.modelData.name
            sublabel: root.status(entry.modelData)
            active: entry.modelData.connected
            busy: entry.modelData.stateChanging
            trailing: root.needsPassword(entry.modelData) ? "󰌾" : ""
            onClicked: root.choose(entry.modelData)
          }

          PasswordField {
            visible: entry.open && !entry.modelData.connected
            Layout.leftMargin: 38
            Layout.rightMargin: 6
            Layout.bottomMargin: 4
            onAccepted: password => { root.selected = ""; entry.modelData.connectWithPsk(password) }
            onCancelled: root.selected = ""
          }
          RowLayout {
            visible: entry.open && entry.modelData.connected
            Layout.leftMargin: 30
            spacing: 2
            FooterButton { text: "Disconnect"; onClicked: { root.selected = ""; entry.modelData.disconnect() } }
            FooterButton { text: "Forget"; onClicked: { root.selected = ""; entry.modelData.forget() } }
          }
        }
      }
    }
  }

  Separator {}
  FooterButton {
    text: "Network Settings…"
    onClicked: {
      Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--class", "TUI.float", "-e", "nmtui"])
      root.closeRequested()
    }
  }
}
