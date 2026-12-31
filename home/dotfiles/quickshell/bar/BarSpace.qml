import Quickshell
import Quickshell.Wayland
import qs.config

// Keeps the space for the bar free. The window of the bar itself covers the
// whole screen, so it cannot do that. With the bar on another edge, windows also
// have to stay below the camera of the laptop.
Scope {
  id: root
  required property ShellScreen screen
  DisplayLook { id: look; screen: root.screen }

  component Space: PanelWindow {
    required property string edge
    required property int size
    screen: root.screen
    anchors { top: edge !== "bottom"; bottom: edge !== "top"; left: edge !== "right"; right: edge !== "left" }
    implicitWidth: size
    implicitHeight: size
    exclusiveZone: size
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "qs-space"
  }
  Space { edge: look.edge; size: look.reach }
  Space { edge: "top"; size: Metrics.barHeight; visible: look.notched && look.edge !== "top" }
}
