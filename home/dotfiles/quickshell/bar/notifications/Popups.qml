import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config
import qs.services

// The notifications that just arrived, newest on top. They come in from the
// right and wait while the pointer is on one of them.
ListView {
  id: root

  width: Metrics.notificationWidth
  height: contentHeight
  spacing: 8
  interactive: false
  model: ScriptModel { values: Notifications.popups }

  HoverHandler {
    onHoveredChanged: Notifications.held = hovered
  }
  Component.onDestruction: Notifications.held = false

  delegate: NotificationCard {
    required property Notification modelData
    notification: modelData
    width: ListView.view.width
    popup: true
    onActivated: Notifications.hide(modelData)
  }

  add: Transition {
    NumberAnimation {
      property: "x"
      from: root.width + Metrics.screenMargin
      to: 0
      duration: Motion.open
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Motion.openCurve
    }
  }
  remove: Transition {
    NumberAnimation {
      property: "x"
      to: root.width + Metrics.screenMargin
      duration: Motion.close
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Motion.closeCurve
    }
  }
  displaced: Transition { Ease { property: "y"; duration: Motion.flow } }
}
