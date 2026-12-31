import QtQuick
import QtQuick.Shapes
import qs.config

// A piece of the bar that hangs from the top edge of the screen. Its ends are
// either slanted and rounded, or flat for where it meets the side of the screen.
Shape {
  id: root
  required property color fill
  property bool leftEnd: false
  property bool rightEnd: false
  height: Metrics.barHeight
  preferredRendererType: Shape.CurveRenderer

  ShapePath {
    fillColor: root.fill
    strokeWidth: -1
    PathSvg {
      readonly property real w: root.width
      path: (root.leftEnd ? "M 0 0 C 6.6 0 14.02 5 16.5 11.12 L 21.73 24.03 C 24.17 30.06 31.49 35 38 35" : "M 0 0 L 0 35")
        + (root.rightEnd ? ` L ${w - 38} 35 C ${w - 31.49} 35 ${w - 24.17} 30.06 ${w - 21.73} 24.03`
          + ` L ${w - 16.5} 11.12 C ${w - 14.02} 5 ${w - 6.6} 0 ${w} 0 Z` : ` L ${w} 35 L ${w} 0 Z`)
    }
  }
}
