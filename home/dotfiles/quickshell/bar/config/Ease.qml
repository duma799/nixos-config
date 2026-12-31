import QtQuick

// The soft animation shared by all small movements.
NumberAnimation {
  easing.type: Easing.BezierSpline
  easing.bezierCurve: Motion.softCurve
}
