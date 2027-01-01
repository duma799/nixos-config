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
    title: "When nobody is there"
    gap: 12
    component Wait: ColumnLayout {
      id: wait
      required property string name
      property alias glyph: line.glyph
      property alias title: line.title
      readonly property list<int> choices: [120, 300, 600, 900, 1800, Idle.never]
      spacing: 8
      SettingRow { id: line; note: Idle.words(Idle.times[wait.name]) }
      Segments {
        names: ["2 min", "5 min", "10 min", "15 min", "30 min", "Never"]
        current: wait.choices.indexOf(Idle.times[wait.name])
        onChosen: index => Idle.set(wait.name, wait.choices[index])
      }
    }
    Wait { name: "lock"; glyph: "󰌾"; title: "Lock the screen" }
    Wait { name: "off"; glyph: "󰍹"; title: "Turn the screen off" }
    Wait { name: "sleep"; glyph: "󰒲"; title: "Go to sleep" }
  }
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
