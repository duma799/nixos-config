import QtQuick
import qs.config
import qs.controls
import qs.services

// One thing that was copied: a text, or a small picture of the picture
MouseArea {
  id: root
  required property var modelData
  readonly property bool current: ListView.isCurrentItem
  signal chosen()
  height: modelData.picture ? 96 : Math.max(44, text.height + 22)
  hoverEnabled: true
  onClicked: chosen()

  Rectangle {
    anchors.fill: parent
    radius: 14
    color: Theme.primary
    opacity: root.containsMouse && !root.current ? 0.12 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  Image {
    id: picture
    anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
    visible: root.modelData.picture !== ""
    width: visible ? 130 : 0
    height: 76
    source: root.modelData.picture ? "file://" + root.modelData.picture : ""
    sourceSize: Qt.size(260, 152)
    fillMode: Image.PreserveAspectFit
    horizontalAlignment: Image.AlignLeft
    asynchronous: true
  }
  Text {
    id: text
    anchors { left: picture.right; right: buttons.left; leftMargin: picture.visible ? 14 : 0; rightMargin: 10; verticalCenter: parent.verticalCenter }
    text: root.modelData.text
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    maximumLineCount: 2
    elide: Text.ElideRight
    color: Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 13
  }
  Row {
    id: buttons
    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
    readonly property bool wanted: root.containsMouse || root.current
    IconButton {
      implicitWidth: 30; implicitHeight: 30
      opacity: buttons.wanted || root.modelData.pinned ? 1 : 0
      glyph: root.modelData.pinned ? "󰐃" : "󰤱"
      color: root.modelData.pinned ? Theme.primary : Theme.fg
      onClicked: Clipboard.pin(root.modelData)
    }
    IconButton {
      implicitWidth: 30; implicitHeight: 30
      opacity: buttons.wanted ? 1 : 0
      glyph: "󰅖"
      onClicked: Clipboard.remove(root.modelData)
    }
  }
}
