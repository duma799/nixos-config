import QtQuick
import QtQuick.Layouts
import qs.controls
import qs.services

ColumnLayout {
  signal closeRequested()
  spacing: 6

  Header { title: "Brightness"; trailing: Math.round(Brightness.value * 100) + "%" }
  Slider { glyph: "󰃠"; value: Brightness.value; onMoved: v => Brightness.set(v) }
  Header {
    Layout.topMargin: 4
    title: "Night Light"
    hasSwitch: true
    checked: Controls.nightLight
    onToggled: Controls.toggleNightLight()
  }
}
