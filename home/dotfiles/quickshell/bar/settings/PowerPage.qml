import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs.controls
import qs.panels
import qs.services

Page {
  Component.onCompleted: Controls.refreshAwake()

  Card { visible: UPower.displayDevice.isPresent; BatteryPanel { Layout.fillWidth: true } }
  Card {
    gap: 16
    SettingRow {
      glyph: "󰅶"
      title: "Keep Awake"
      note: "The screen neither turns off nor locks by itself"
      hasSwitch: true
      checked: Controls.awake
      onToggled: Controls.toggleAwake()
    }
    SettingRow {
      glyph: "󰌾"
      title: "Lock or leave"
      PillButton { text: "Lock"; onClicked: Quickshell.execDetached(["loginctl", "lock-session"]) }
      PillButton { text: "Power menu…"; onClicked: Controls.script("power-menu") }
    }
  }
}
