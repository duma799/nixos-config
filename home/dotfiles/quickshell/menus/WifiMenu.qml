import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 2

  readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property bool on: Networking.wifiEnabled
  property string asking: ""
  property string failed: ""

  Component.onCompleted: if (wifi) wifi.scannerEnabled = true
  Component.onDestruction: if (wifi) wifi.scannerEnabled = false

  readonly property var networks: {
    const best = {}
    for (const n of (wifi?.networks.values ?? [])) {
      if (!n.name) continue
      const b = best[n.name]
      if (!b || n.connected || (!b.connected && n.signalStrength > b.signalStrength)) best[n.name] = n
    }
    return Object.values(best).sort((a, b) =>
      (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength))
  }

  function bars(s) {
    if (s > 1) s /= 100
    return ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.max(0, Math.min(4, Math.round(s * 4)))]
  }
  function secured(n) { return n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe }
  function status(n) {
    if (n.state === ConnectionState.Connecting) return "Connecting…"
    if (n.state === ConnectionState.Disconnecting) return "Disconnecting…"
    if (n.connected) return "Connected"
    if (root.failed === n.name) return "Couldn't connect"
    return n.known ? "Saved" : ""
  }
  function choose(n) {
    root.failed = ""
    if (n.connected) return
    if (n.known || !secured(n)) { root.asking = ""; n.connect() }
    else root.asking = root.asking === n.name ? "" : n.name
  }

  Header {
    title: "Wi-Fi"
    hasSwitch: true
    checked: root.on
    onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
  }

  Text {
    visible: !root.on || !root.wifi
    Layout.fillWidth: true
    Layout.margins: 6
    text: !root.wifi ? "No Wi-Fi device." : "Wi-Fi is off."
    color: Theme.fgDim
    font.family: Theme.font
    font.pixelSize: 12
  }

  SectionLabel {
    visible: root.on && !!root.wifi
    text: root.networks.length ? "Networks" : "Searching…"
  }

  Flickable {
    visible: root.on && !!root.wifi
    Layout.fillWidth: true
    Layout.preferredHeight: Math.min(list.implicitHeight, 360)
    contentHeight: list.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    ColumnLayout {
      id: list
      width: parent.width
      spacing: 2

      Repeater {
        model: root.on ? root.networks : []
        ColumnLayout {
          id: entry
          required property var modelData
          Layout.fillWidth: true
          spacing: 2

          Connections {
            target: entry.modelData
            function onConnectionFailed(reason) {
              root.failed = entry.modelData.name
              if (reason === ConnectionFailReason.NoSecrets) root.asking = entry.modelData.name
            }
          }

          ListItem {
            glyph: root.bars(modelData.signalStrength)
            label: modelData.name
            sublabel: root.status(modelData)
            active: modelData.connected
            busy: modelData.stateChanging
            trailing: root.secured(modelData) && !modelData.known ? "󰌾" : ""
            onClicked: root.choose(modelData)
          }

          Rectangle {
            visible: root.asking === modelData.name
            Layout.fillWidth: true
            Layout.leftMargin: 46
            Layout.rightMargin: 6
            Layout.bottomMargin: 4
            implicitHeight: 32
            radius: 8
            color: Theme.highest
            border.width: 1
            border.color: pass.activeFocus ? Theme.primary : "transparent"

            onVisibleChanged: if (visible) { pass.text = ""; pass.forceActiveFocus() }

            TextInput {
              id: pass
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              verticalAlignment: TextInput.AlignVCenter
              echoMode: TextInput.Password
              color: Theme.fg
              selectionColor: Theme.primary
              font.family: Theme.font
              font.pixelSize: 13
              onAccepted: if (text.length) {
                root.asking = ""
                root.failed = ""
                entry.modelData.connectWithPsk(text)
              }
              Keys.onEscapePressed: root.asking = ""

              Text {
                visible: !pass.text
                anchors.verticalCenter: parent.verticalCenter
                text: "Password, then Enter"
                color: Theme.fgDim
                opacity: 0.6
                font: pass.font
              }
            }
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
