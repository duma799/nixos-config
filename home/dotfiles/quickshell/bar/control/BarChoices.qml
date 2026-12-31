import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

// The shape of the bar on one display, where it is and what is on it
ColumnLayout {
  id: root
  required property string display
  spacing: 6

  RowLayout {
    Layout.fillWidth: true
    spacing: 6
    BarPreview { display: root.display; style: "split"; label: "Split" }
    BarPreview { display: root.display; style: "full"; label: "Full" }
    BarPreview { display: root.display; style: "floating"; label: "Floating" }
    BarPreview { display: root.display; style: "center"; label: "Center" }
    BarPreview { display: root.display; style: "bubbles"; label: "Bubbles" }
  }
  Segments {
    Layout.topMargin: 2
    names: ["Top", "Bottom", "Left", "Right"]
    current: Appearance.edges.indexOf(Appearance.edgeOn(root.display))
    onChosen: index => Appearance.setEdge(Appearance.edges[index], root.display)
  }
  // Never less than what can still be read.
  Slider {
    readonly property real lowest: 0.3
    Layout.topMargin: 4
    barHeight: 26
    glyph: "󰗌"
    value: (Appearance.opacityOn(root.display) - lowest) / (1 - lowest)
    onMoved: v => Appearance.setOn(root.display, "opacity", Math.round((lowest + v * (1 - lowest)) * 100) / 100)
  }

  SectionLabel { text: "Items" }
  Flow {
    Layout.fillWidth: true
    spacing: 6
    Repeater {
      model: [
        { name: "Brightness", label: "Brightness", glyph: "󰃠" },
        { name: "Weather", label: "Weather", glyph: "󰖕" },
        { name: "Microphone", label: "Microphone", glyph: "󰍬" },
        { name: "Language", label: "Keyboard Layout", glyph: "󰌌" },
        { name: "Processor", label: "Processor", glyph: "󰻠" },
        { name: "Memory", label: "Memory", glyph: "󰍛" },
        { name: "NightLight", label: "Night Light", glyph: "󰖔" },
        { name: "Awake", label: "Keep Awake", glyph: "󰅶" },
        { name: "Quiet", label: "Do Not Disturb", glyph: "󰂚" },
      ]
      Chip {
        required property var modelData
        visible: modelData.name !== "Brightness" || Brightness.device !== ""
        glyph: modelData.glyph
        label: modelData.label
        on: Appearance.items.includes(modelData.name)
        onClicked: Appearance.toggleItem(modelData.name)
      }
    }
  }
}
