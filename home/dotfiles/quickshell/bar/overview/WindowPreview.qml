import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.config
import qs.controls
import qs.services

// One window in the overview, live, with the logo of its app.
Item {
  id: root
  required property HyprlandToplevel modelData
  required property real scaling
  required property var view
  required property int workspace
  readonly property bool dragging: drag.active

  readonly property var info: modelData.lastIpcObject
  readonly property var monitor: Hyprland.monitorFor(view.screen)
  readonly property real homeX: ((info.at?.[0] ?? 0) - (monitor?.x ?? 0)) * scaling
  readonly property real homeY: ((info.at?.[1] ?? 0) - (monitor?.y ?? 0)) * scaling
  x: homeX + (dragging ? drag.activeTranslation.x : 0)
  y: homeY + (dragging ? drag.activeTranslation.y : 0)
  width: Math.max(24, (info.size?.[0] ?? 0) * scaling)
  height: Math.max(18, (info.size?.[1] ?? 0) * scaling)
  visible: info.size !== undefined
  z: dragging ? 2 : info.floating ? 1 : 0
  scale: dragging ? 0.8 : hover.hovered ? 1.02 : 1
  opacity: dragging ? 0.9 : 1
  Behavior on scale { Ease { duration: Motion.hover } }
  Behavior on x { enabled: !root.dragging && root.view.shown === 1; Ease { duration: Motion.flow } }
  Behavior on y { enabled: !root.dragging && root.view.shown === 1; Ease { duration: Motion.flow } }

  ClippingRectangle {
    anchors.fill: parent
    radius: 8
    color: Theme.bar
    WindowPicture {
      anchors.fill: parent
      window: root.modelData
      needed: root.view.visible
      live: Overview.open
    }
  }
  Rectangle {
    anchors.fill: parent
    radius: 8
    color: "transparent"
    border.width: hover.hovered ? 2 : 1
    border.color: hover.hovered ? Theme.primary : Theme.outline
  }
  Rectangle {
    readonly property int size: Math.max(20, Math.min(40, root.height * 0.3))
    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 6 }
    width: size
    height: size
    radius: size * 0.28
    color: Qt.alpha(Theme.bar, 0.8)
    visible: logo.source != ""
    Image {
      id: logo
      anchors { fill: parent; margins: parent.size * 0.14 }
      source: Apps.iconSource(Apps.iconOfWindow(root.modelData.wayland?.appId || root.info.class || ""))
      sourceSize: Qt.size(64, 64)
      fillMode: Image.PreserveAspectFit
    }
  }

  HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
  TapHandler { onTapped: Overview.focus(root.modelData) }
  TapHandler { acceptedButtons: Qt.MiddleButton; onTapped: Overview.closeWindow(root.modelData) }
  DragHandler {
    id: drag
    target: null
    property int over: 0
    onCentroidChanged: if (active) { over = root.view.idAt(centroid.scenePosition); root.view.over = over === root.workspace ? 0 : over }
    onActiveChanged: {
      if (active) { over = 0; return }
      if (over && over !== root.workspace) Overview.move(root.modelData, over)
      root.view.over = 0
    }
  }
}
