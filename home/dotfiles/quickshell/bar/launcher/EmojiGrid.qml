import QtQuick
import qs.config
import qs.controls
import qs.services

// Emoji by name, after a colon in the launcher
GridView {
  id: grid
  signal chosen(string emoji)
  readonly property int columns: 14
  cellWidth: width / columns
  cellHeight: cellWidth
  boundsBehavior: Flickable.StopAtBounds
  keyNavigationWraps: true
  clip: true
  model: Finder.foundEmoji
  onModelChanged: currentIndex = 0
  highlightMoveDuration: Motion.control
  highlight: Rectangle { radius: 14; color: Qt.alpha(Theme.primary, 0.28) }
  Scroll { view: grid }
  delegate: MouseArea {
    id: cell
    required property var modelData
    required property int index
    width: grid.cellWidth
    height: grid.cellHeight
    hoverEnabled: true
    onEntered: grid.currentIndex = index
    onClicked: grid.chosen(modelData[0])
    Text {
      anchors.centerIn: parent
      text: cell.modelData[0]
      font.family: "Noto Color Emoji"
      font.pixelSize: 30
    }
  }
}
