import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls

// One setting: what it is, what it does, and at the end a switch or something else
RowLayout {
  id: root
  property string glyph
  property string picture: ""   // instead of the glyph
  property string title
  property string note
  property bool hasSwitch: false
  property bool checked: false
  default property alias content: end.data
  signal toggled()

  Layout.fillWidth: true
  spacing: 14

  Text {
    visible: root.glyph !== ""
    Layout.preferredWidth: 22
    horizontalAlignment: Text.AlignHCenter
    text: root.glyph
    color: Theme.primary
    font.family: Theme.iconFont
    font.pixelSize: 19
  }
  Image {
    visible: root.picture !== ""
    Layout.preferredWidth: 26
    Layout.preferredHeight: 26
    source: root.picture
    sourceSize: Qt.size(64, 64)
    mipmap: true
  }
  ColumnLayout {
    Layout.fillWidth: true
    spacing: 1
    Text {
      Layout.fillWidth: true
      text: root.title
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.strong
      font.pixelSize: 13
    }
    Text {
      Layout.fillWidth: true
      visible: text !== ""
      text: root.note
      textFormat: Text.PlainText
      wrapMode: Text.Wrap
      color: Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 11
    }
  }
  RowLayout { id: end; spacing: 4 }
  Switch { visible: root.hasSwitch; checked: root.checked; onToggled: root.toggled() }
}
