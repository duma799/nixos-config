import QtQuick
import QtQuick.Layouts
import qs.config

// A line of plain text, or two ends of one when `value` is set.
RowLayout {
  id: root
  property string text
  property string value: ""
  property bool dim: true

  Layout.fillWidth: true
  Layout.leftMargin: 6
  Layout.rightMargin: 6

  Text {
    Layout.fillWidth: true
    text: root.text
    elide: Text.ElideRight
    color: root.dim ? Theme.fgDim : Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 11
  }
  Text {
    visible: root.value !== ""
    text: root.value
    color: Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 11
  }
}
