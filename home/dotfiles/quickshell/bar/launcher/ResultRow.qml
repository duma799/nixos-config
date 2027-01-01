import QtQuick
import qs.config
import qs.services

// Something the launcher found that is not an app
MouseArea {
  id: root
  required property var modelData
  required property int index
  property bool current: false
  height: Metrics.launcherRow
  hoverEnabled: true

  Rectangle {
    anchors.fill: parent
    radius: 14
    color: Theme.primary
    opacity: root.current ? 0.28 : root.containsMouse ? 0.12 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  Item {
    id: symbol
    anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
    width: 26
    height: 26
    Image {
      anchors.fill: parent
      source: Apps.iconSource(root.modelData.icon)
      sourceSize: Qt.size(64, 64)
      mipmap: true
    }
    Text {
      anchors.centerIn: parent
      text: root.modelData.glyph ?? ""
      color: Theme.primary
      font.family: Theme.iconFont
      font.pixelSize: 20
    }
  }
  Text {
    id: title
    anchors { left: symbol.right; leftMargin: 14; verticalCenter: parent.verticalCenter }
    width: Math.min(implicitWidth, root.width * 0.55)
    text: root.modelData.title
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: root.current ? Theme.primary : Theme.fg
    font.family: Theme.font
    font.weight: root.modelData.kind === "sum" ? Theme.strong : Theme.regular
    font.pixelSize: root.modelData.kind === "sum" ? 17 : 14
  }
  Text {
    anchors { left: title.right; leftMargin: 16; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
    horizontalAlignment: Text.AlignRight
    text: root.modelData.note
    textFormat: Text.PlainText
    elide: Text.ElideMiddle
    color: Theme.fgDim
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 12
  }
}
