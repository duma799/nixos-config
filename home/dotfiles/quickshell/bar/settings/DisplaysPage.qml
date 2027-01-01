import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.controls
import qs.services

Page {
  id: root
  Component.onCompleted: { Controls.refreshAwake(); Displays.refresh() }
  Component.onDestruction: Displays.revert()

  // Nobody has to find this button on a screen that went dark: time is enough.
  Card {
    visible: Displays.before !== null
    SettingRow {
      glyph: "󰀦"
      title: "Keep it like this?"
      note: `It goes back in ${Displays.left} seconds`
      PillButton { text: "Go back"; onClicked: Displays.revert() }
      PillButton { text: "Keep"; onClicked: Displays.keep() }
    }
  }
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
  Repeater {
    model: Displays.all.map(display => display.name)
    Card {
      id: card
      required property string modelData
      readonly property var display: Displays.all.find(display => display.name === modelData)
      readonly property var scales: Displays.scalesFor(display.width, display.height)
      // The highest rate of each resolution
      readonly property var modes: display.availableModes.filter((mode, i, all) => all.findIndex(other => other.split("@")[0] === mode.split("@")[0]) === i).slice(0, 12)
      title: `Size on ${modelData.startsWith("eDP") ? "the built-in display" : display.model || modelData}`
      gap: 12
      Segments {
        names: card.scales.map(scale => `${Math.round(card.display.width / scale)} × ${Math.round(card.display.height / scale)}`)
        notes: card.scales.length > 1 ? ({ [names[0]]: "Smallest", [names[names.length - 1]]: "Largest" }) : ({})
        current: card.scales.findIndex(scale => Math.abs(scale - card.display.scale) < 0.01)
        onChosen: index => Displays.change(card.display, { scale: Number(card.scales[index].toFixed(6)) })
      }
      Choice {
        visible: names.length > 1
        glyph: "󰨦"
        title: "Resolution"
        names: card.modes.map(mode => mode.replace("x", " × ").replace(/@(\d+).*/, ", $1 Hz"))
        current: card.modes.findIndex(mode => mode.split("@")[0] === `${card.display.width}x${card.display.height}`)
        onChosen: index => Displays.change(card.display, { mode: card.modes[index].replace("Hz", "") })
      }
      SettingRow { visible: placing.visible; glyph: "󰍹"; title: "Where the laptop is"; note: "Seen from the other display" }
      Segments {
        id: placing
        visible: Displays.all.length > 1 && card.modelData.startsWith("eDP")
        readonly property var other: Displays.all.find(display => display.name !== card.modelData)
        names: ["Left", "Right", "Above", "Below"]
        current: !other ? -1 : card.display.x < other.x ? 0 : card.display.y < other.y ? 2 : card.display.y >= other.y + other.height / other.scale ? 3 : 1
        onChosen: index => Displays.change(card.display, { position: ["auto-left", "auto-right", "auto-up", "auto-down"][index] })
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
