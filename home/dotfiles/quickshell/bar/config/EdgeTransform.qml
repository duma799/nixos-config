import QtQuick

// The bar is laid out as if it hung from the top edge: x runs along the edge and
// y away from it. This turns such an area to the edge that was chosen.
Matrix4x4 {
  required property string edge
  required property real size      // of the screen, across the bar

  matrix: edge === "bottom" ? Qt.matrix4x4(1, 0, 0, 0,  0, -1, 0, size,  0, 0, 1, 0,  0, 0, 0, 1)
    : edge === "left" ? Qt.matrix4x4(0, 1, 0, 0,  1, 0, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)
    : edge === "right" ? Qt.matrix4x4(0, -1, 0, size,  1, 0, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)
    : Qt.matrix4x4()
}
