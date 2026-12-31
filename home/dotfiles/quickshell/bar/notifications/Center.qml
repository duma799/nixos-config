import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.controls
import qs.services

// The sidebar with everything that has not been dismissed, grouped by app. It
// slides in from the right edge of the screen, or from behind a bar on the side.
FocusScope {
  id: root
  property bool open: false
  property bool fromLeft: false
  property int beside: 0        // room for the bar at that edge
  signal closeRequested()

  property real shown: open ? 1 : 0
  Behavior on shown {
    id: sliding
    NumberAnimation {
      duration: sliding.targetValue ? Motion.open : Motion.close
      easing.type: Easing.BezierSpline
      easing.bezierCurve: sliding.targetValue ? Motion.openCurve : Motion.closeCurve
    }
  }

  width: Metrics.notificationWidth
  readonly property real way: (width + Metrics.screenMargin) * shown
  x: fromLeft ? beside + way - width : parent.width - beside - way
  visible: shown > 0

  onOpenChanged: if (open) forceActiveFocus()
  Keys.onEscapePressed: closeRequested()

  Rectangle {
    anchors.fill: parent
    radius: Metrics.panelRadius
    color: Theme.bar
    border.color: Theme.outline
    MouseArea { anchors.fill: parent }
  }

  ColumnLayout {
    anchors.fill: parent
    anchors.margins: Metrics.panelPadding
    spacing: 6

    Header {
      title: "Notifications"
      trailing: Notifications.all.length || ""
    }
    RowLayout {
      Layout.fillWidth: true
      Layout.leftMargin: 6
      Layout.rightMargin: 4
      Text {
        Layout.fillWidth: true
        text: "Do not disturb"
        color: Theme.fgDim
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 12
      }
      Switch { checked: Notifications.quiet; onToggled: Notifications.quiet = !Notifications.quiet }
    }
    Separator {}

    Item {
      Layout.fillWidth: true
      Layout.fillHeight: true

      Text {
        anchors.centerIn: parent
        opacity: Notifications.all.length ? 0 : 1
        Behavior on opacity { Ease { duration: Motion.flow } }
        text: "No notifications"
        color: Theme.fgDim
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 12
      }
      Flickable {
        id: scrolled
        anchors.fill: parent
        contentHeight: groups.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Scroll { view: scrolled }

        Column {
          id: groups
          width: parent.width
          spacing: 8
          Repeater {
            // Only while it can be seen, and in the order of their newest one.
            model: Lingering {
              id: apps
              current: root.visible ? [...new Set(Notifications.all.map(n => n.appName))] : []
            }
            NotificationGroup {
              required property string modelData
              app: modelData
              settled: root.shown === 1
              here: apps.has(modelData)
              onGone: apps.drop(modelData)
              width: groups.width
              onActivated: root.closeRequested()
            }
          }
        }
      }
    }

    FooterButton {
      visible: Notifications.all.length > 0
      text: "Clear All"
      onClicked: Notifications.clear(Notifications.all)
    }
  }
}
