import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

Page {
  id: root
  Component.onCompleted: Input.refresh()
  readonly property var now: Input.now

  // A slider from `low` to `high` in steps, with its value at the end
  component Range: ColumnLayout {
    id: range
    required property string name
    property string label
    property real low
    property real high
    property real step
    property var words: value => String(value)
    readonly property real value: root.now[name] ?? low
    spacing: 5
    Note { text: range.label; value: range.words(range.value); dim: false }
    Slider {
      value: (range.value - range.low) / (range.high - range.low)
      onMoved: v => Input.set(range.name, Number((Math.round((range.low + v * (range.high - range.low)) / range.step) * range.step).toFixed(3)))
    }
  }
  component Toggle: SettingRow {
    required property string name
    hasSwitch: true
    checked: root.now[name] ?? false
    onToggled: Input.set(name, !checked)
  }

  Card {
    title: "Pointer"
    gap: 14
    Range { name: "sensitivity"; label: "Speed"; low: -1; high: 1; step: 0.05; words: value => (value > 0 ? "+" : "") + Math.round(value * 100) + " %" }
    Toggle { name: "natural_scroll"; glyph: "󰍽"; title: "Natural scrolling with a mouse"; note: "The page follows the wheel, as on a Mac" }
  }
  Card {
    title: "Touchpad"
    gap: 14
    Range { name: "touchpad:scroll_factor"; label: "Scrolling speed"; low: 0.05; high: 1; step: 0.05; words: value => Math.round(value * 100) + " %" }
    Toggle { name: "touchpad:natural_scroll"; glyph: "󱨾"; title: "Natural scrolling"; note: "The page follows the fingers" }
    Toggle { name: "touchpad:tap-to-click"; glyph: "󰝁"; title: "Tap to click" }
    Toggle { name: "touchpad:clickfinger_behavior"; glyph: "󰍿"; title: "Right click with two fingers"; note: "Else the right corner of the touchpad does it" }
    Toggle { name: "touchpad:disable_while_typing"; glyph: "󰌌"; title: "Ignore it while typing" }
  }
  Card {
    title: "Keyboard"
    gap: 14
    Range { name: "repeat_delay"; label: "Hold a key to repeat it"; low: 150; high: 1000; step: 25; words: value => `after ${value} ms` }
    Range { name: "repeat_rate"; label: "How fast it repeats"; low: 5; high: 80; step: 1; words: value => `${value} a second` }
  }
  Card {
    title: "Keyboard layouts"
    SettingRow { title: "Switch with fn or Ctrl+Space"; note: "Up to four" }
    Repeater {
      model: Input.layouts
      SettingRow {
        id: layout
        required property string modelData
        required property int index
        glyph: "󰌌"
        title: Input.layoutName(modelData)
        IconButton { visible: layout.index > 0; glyph: "󰁝"; onClicked: { const all = Array.from(Input.layouts); all.splice(layout.index - 1, 0, all.splice(layout.index, 1)[0]); Input.set("kb_layout", all.join(",")) } }
        IconButton { visible: Input.layouts.length > 1; glyph: "󰅖"; onClicked: Input.set("kb_layout", Input.layouts.filter(code => code !== layout.modelData).join(",")) }
      }
    }
    TextBox { id: search; visible: Input.layouts.length < 4; Layout.fillWidth: true; hint: "Add a layout: type a language" }
    Repeater {
      model: search.text.length < 2 ? [] : Input.allLayouts.filter(layout => !Input.layouts.includes(layout.code) && (layout.name + " " + layout.code).toLowerCase().includes(search.text.toLowerCase())).slice(0, 5)
      MenuRow {
        required property var modelData
        glyph: "󰐕"
        text: modelData.name
        onClicked: { Input.set("kb_layout", [...Input.layouts, modelData.code].join(",")); search.clear() }
      }
    }
  }
}
