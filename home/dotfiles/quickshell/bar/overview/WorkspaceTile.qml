import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.config

// One workspace in the overview: a small screen with its windows in place.
Item {
  id: root
  required property int workspace
  required property var windows
  required property var view         // the overview it is in
  property bool active: false
  property bool selected: false
  property bool target: false        // a window is held over it
  signal chosen()

  readonly property real scaling: width / view.width
  readonly property bool dragging: Array.from(held.children).some(child => child.dragging === true)
  z: dragging ? 1 : 0                // its window has to pass over the others

  ClippingRectangle {
    id: desk
    anchors.fill: parent
    radius: 16
    color: Theme.highest
    Image {
      anchors.fill: parent
      source: root.view.visible ? "file://" + Quickshell.env("HOME") + "/.config/hypr/" + root.wallpaper : ""
      sourceSize.width: 640
      cache: false                   // the name stays when the picture changes
      asynchronous: true
      fillMode: Image.PreserveAspectCrop
    }
    Rectangle { anchors.fill: parent; color: "black"; opacity: area.containsMouse || root.target ? 0.05 : 0.25 }
  }
  readonly property string wallpaper: Appearance.separate
    ? "wallpaper-on/" + Appearance.keyOf(view.screen).replace(/\//g, "_") : "wallpaper-current"

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.chosen()
  }

  Item {
    id: held
    anchors.fill: parent
    Repeater {
      model: ScriptModel { values: root.windows; objectProp: "address" }
      WindowPreview { scaling: root.scaling; view: root.view; workspace: root.workspace }
    }
  }

  Rectangle {
    anchors { fill: parent; margins: -3 }
    radius: 19
    color: "transparent"
    border.width: root.selected || root.target ? 3 : 1
    border.color: root.selected || root.target ? Theme.primary : Theme.outline
  }
  Text {
    anchors { horizontalCenter: parent.horizontalCenter; top: parent.bottom; topMargin: 6 }
    text: root.workspace
    color: root.active ? Theme.primary : Theme.fgDim
    font.family: Theme.font
    font.weight: root.active ? Theme.heavy : Theme.regular
    font.pixelSize: 13
  }
}
