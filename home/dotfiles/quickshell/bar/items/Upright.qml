import QtQuick
import Quickshell

// Turns its content back, so that icons and text stand upright on every edge.
// See config/EdgeTransform.qml.
Item {
  id: root
  default property alias content: inner.data
  readonly property string edge: QsWindow.window?.look?.edge ?? "top"
  readonly property bool vertical: edge === "left" || edge === "right"

  width: vertical ? inner.height : inner.width
  height: vertical ? inner.width : inner.height

  Item {
    id: inner
    width: childrenRect.width
    height: childrenRect.height
    transform: Matrix4x4 {
      matrix: root.edge === "bottom" ? Qt.matrix4x4(1, 0, 0, 0,  0, -1, 0, inner.height,  0, 0, 1, 0,  0, 0, 0, 1)
        : root.edge === "left" ? Qt.matrix4x4(0, 1, 0, 0,  1, 0, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)
        : root.edge === "right" ? Qt.matrix4x4(0, 1, 0, 0,  -1, 0, 0, inner.width,  0, 0, 1, 0,  0, 0, 0, 1)
        : Qt.matrix4x4()
    }
  }
}
