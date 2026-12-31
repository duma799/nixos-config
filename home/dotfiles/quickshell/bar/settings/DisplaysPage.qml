import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.controls
import qs.services

Page {
  Component.onCompleted: Controls.refreshAwake()

  Card {
    title: "Connected"
    gap: 14
    Repeater {
      model: Quickshell.screens
      SettingRow {
        required property var modelData
        readonly property var monitor: Hyprland.monitorFor(modelData)
        readonly property real rate: monitor?.lastIpcObject?.refreshRate ?? 0
        glyph: modelData.name.startsWith("eDP") ? "󰌢" : "󰍹"
        title: modelData.name.startsWith("eDP") ? "Built-in display" : modelData.model || modelData.name
        note: `${monitor?.width} × ${monitor?.height}` + (rate ? `, ${Math.round(rate)} Hz` : "") + `, scaled to ${Math.round((monitor?.scale ?? 1) * 100)} %`
      }
    }
  }
  Card {
    title: "Brightness"
    visible: Brightness.device !== ""
    Slider { barHeight: 28; glyph: "󰃠"; value: Brightness.value; onMoved: v => Brightness.set(v) }
  }
  Card {
    gap: 14
    SettingRow {
      glyph: "󰖔"
      title: "Night Light"
      note: "Warmer colors, easier on the eyes in the evening"
      hasSwitch: true
      checked: Controls.nightLight
      onToggled: Controls.toggleNightLight()
    }
    // From 6000 K, which is nearly white, to a candle
    Slider {
      readonly property int coolest: 6000
      readonly property int warmest: 2500
      barHeight: 28
      glyph: "󰈸"
      muted: !Controls.nightLight
      value: (coolest - Controls.warmth) / (coolest - warmest)
      onMoved: v => Controls.setWarmth(Math.round((coolest - v * (coolest - warmest)) / 100) * 100)
    }
  }
  Card {
    SettingRow {
      glyph: "󰅶"
      title: "Keep Awake"
      note: "The screen neither turns off nor locks by itself"
      hasSwitch: true
      checked: Controls.awake
      onToggled: Controls.toggleAwake()
    }
  }
}
