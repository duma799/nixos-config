import QtQuick
import QtQuick.Layouts
import qs.config

// A number of pixels, chosen with a slider.
ColumnLayout {
  id: root
  property string label
  property int value
  property int most
  signal moved(int value)

  Layout.fillWidth: true
  spacing: 4

  component Label: Text {
    color: Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 11
  }
  RowLayout {
    Layout.leftMargin: 6
    Layout.rightMargin: 6
    Label { Layout.fillWidth: true; text: root.label }
    Label { text: root.value ? root.value + " px" : "None"; color: Theme.fgDim }
  }
  Slider {
    barHeight: 18
    step: 1 / root.most
    value: root.value / root.most
    onMoved: v => root.moved(Math.round(v * root.most))
  }
}
