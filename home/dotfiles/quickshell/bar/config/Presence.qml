import QtQuick

// How much of something is there: `shown` springs from 0 to 1 when it is
// created and returns to 0 once `here` is false. Then it is `gone`.
QtObject {
  id: root
  property bool here: true
  property real shown: 0
  signal gone()

  Behavior on shown {
    id: change
    NumberAnimation {
      duration: change.targetValue ? Motion.appear : Motion.leave
      easing.type: Easing.BezierSpline
      easing.bezierCurve: change.targetValue ? Motion.iconCurve : Motion.closeCurve
    }
  }
  Component.onCompleted: shown = Qt.binding(() => here ? 1 : 0)
  onShownChanged: if (shown === 0 && !here) gone()
}
