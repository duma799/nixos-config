import QtQuick

// The livelier animation: a little too far, then back.
NumberAnimation {
  duration: Motion.glide
  easing.type: Easing.BezierSpline
  easing.bezierCurve: Motion.iconCurve
}
