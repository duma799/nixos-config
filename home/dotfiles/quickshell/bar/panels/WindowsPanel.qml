import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.controls
import qs.services

// The windows of a pinned app as they look now. A click goes to one, the cross
// or a middle click closes it.
Grid {
  id: root
  property var barItem: null       // the PinItem it belongs to, set by Panel.qml
  signal closeRequested()

  readonly property var windows: barItem?.windows ?? []
  onWindowsChanged: if (barItem?.windows && !windows.length) closeRequested()
  readonly property bool quick: true
  readonly property int tile: 208
  columns: Math.max(1, Math.min(4, windows.length))
  spacing: 8
  readonly property int wideness: columns * tile + (columns - 1) * spacing + Metrics.panelPadding * 2

  Repeater {
    model: ScriptModel { values: root.windows; objectProp: "address" }
    Item {
      id: tile
      required property var modelData
      readonly property bool front: modelData.address === Pins.front
      width: root.tile
      height: 156

      Rectangle {
        anchors.fill: parent
        anchors.margins: -2
        radius: 10
        color: Theme.primary
        opacity: area.pressed ? 0.3 : hover.hovered ? 0.2 : 0
        Behavior on opacity { Ease { duration: Motion.control } }
      }
      Text {
        anchors { left: parent.left; right: cross.left; leftMargin: 6; rightMargin: 4; verticalCenter: cross.verticalCenter }
        text: tile.modelData.title || tile.modelData.wayland?.appId || ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: tile.front ? Theme.primary : Theme.fg
        font.family: Theme.font
        font.weight: tile.front ? Theme.strong : Theme.regular
        font.pixelSize: 11
      }
      ClippingRectangle {
        id: box
        anchors.centerIn: frame
        width: picture.hasContent ? picture.width : frame.width
        height: picture.hasContent ? picture.height : frame.height
        radius: 6
        color: Theme.highest
        WindowPicture {
          id: picture
          window: tile.modelData
          constraintSize: Qt.size(frame.width, frame.height)
        }
      }
      Item { id: frame; anchors { fill: parent; topMargin: 26; leftMargin: 4; rightMargin: 4; bottomMargin: 4 } }

      HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
      MouseArea {
        id: area
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => {
          if (mouse.button === Qt.MiddleButton) { Overview.closeWindow(tile.modelData); return }
          const window = tile.modelData
          root.closeRequested()
          Workspaces.focusWindow(window)
        }
      }
      IconButton {
        id: cross
        anchors { right: parent.right; top: parent.top; margins: 2 }
        implicitWidth: 20
        implicitHeight: 20
        glyph: "󰅖"
        size: 12
        opacity: hover.hovered ? 1 : 0
        onClicked: Overview.closeWindow(tile.modelData)
      }
    }
  }
}
