import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.config
import qs.controls
import qs.services

// One notification, as a pop-up or in the center. A click runs its default
// action, the cross dismisses it for good.
Rectangle {
  id: root
  required property Notification notification
  property bool popup: false
  signal activated()   // clicked, whether or not there was an action to run

  readonly property bool critical: notification.urgency === NotificationUrgency.Critical
  readonly property var buttons: notification.actions.filter(a => a.identifier !== "default" && a.text)
  // Pictures could be loaded from the internet, so only simple tags are left in the
  // text. What looks like another one after that is shown as it is.
  readonly property string body: notification.body
    .replace(/<(?!\/?(?:b|i|u|a|br)\b)\/?[a-z][^<>]*>/gi, "")
    .replace(/<(?!\/?(?:b|i|u|a|br)\b[^<>]*>)/gi, "&lt;").trim()
  function local(source) { return /^(file:|image:|\/(?!\/))/.test(source) ? source : "" }
  readonly property string picture: {
    if (local(notification.image)) return notification.image
    DesktopEntries.applications.values   // look again once the apps are loaded
    return local(Apps.iconSource(notification.appIcon || DesktopEntries.heuristicLookup(notification.desktopEntry || notification.appName)?.icon))
  }

  // Dismissed notifications are gone at once, but still move out of view.
  RetainableLock { object: root.notification; locked: true }

  implicitHeight: content.implicitHeight + 20
  radius: popup ? Metrics.panelRadius : 12
  color: popup ? Theme.bar : Qt.alpha(Theme.primary, area.containsMouse ? 0.18 : 0.10)
  border.width: popup || critical ? 1 : 0
  border.color: critical ? Theme.error : Theme.outline
  Behavior on color { ColorAnimation { duration: Motion.control } }

  HoverHandler { id: hover }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      root.activated()
      Notifications.defaultAction(root.notification)?.invoke()
    }
  }

  RowLayout {
    id: content
    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
    spacing: 10

    ClippingRectangle {
      Layout.alignment: Qt.AlignTop
      implicitWidth: 30
      implicitHeight: 30
      radius: 8
      color: picture.status === Image.Ready ? "transparent" : Theme.highest

      Image {
        id: picture
        anchors.fill: parent
        source: root.picture
        sourceSize: Qt.size(60, 60)
        fillMode: Image.PreserveAspectCrop
        asynchronous: !source.toString().startsWith("image://icon")   // see Apps.iconSource
      }
      Text {
        anchors.centerIn: parent
        visible: picture.status !== Image.Ready
        text: "󰂚"
        color: root.critical ? Theme.error : Theme.fg
        font.family: Theme.iconFont
        font.pixelSize: 15
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2

      RowLayout {
        Layout.fillWidth: true
        spacing: 6
        Text {
          Layout.fillWidth: true
          text: root.notification.summary
          textFormat: Text.PlainText
          elide: Text.ElideRight
          color: Theme.fg
          font.family: Theme.font
          font.pixelSize: 12
          font.weight: Theme.strong
        }
        // The time gives way to the cross while pointing at the card.
        Item {
          implicitWidth: Math.max(time.implicitWidth, 18)
          implicitHeight: 18
          Text {
            id: time
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            visible: !hover.hovered
            text: Notifications.receivedAt(root.notification)
            color: Theme.fgDim
            opacity: 0.8
            font.family: Theme.font
            font.weight: Theme.regular
            font.pixelSize: 10
          }
          IconButton {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            visible: hover.hovered
            implicitWidth: 18
            implicitHeight: 18
            glyph: "󰅖"
            size: 11
            onClicked: root.notification.dismiss()
          }
        }
      }

      Text {
        Layout.fillWidth: true
        visible: root.body !== ""
        text: root.body
        textFormat: Text.StyledText
        wrapMode: Text.Wrap
        elide: Text.ElideRight
        maximumLineCount: root.popup ? 3 : 5
        color: Theme.fgDim
        linkColor: Theme.primary
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 11
      }

      Flow {
        Layout.fillWidth: true
        Layout.topMargin: 4
        visible: root.buttons.length > 0
        spacing: 6
        Repeater {
          model: root.buttons
          PillButton {
            required property NotificationAction modelData
            text: modelData.text
            onClicked: { root.activated(); modelData.invoke() }
          }
        }
      }
    }
  }
}
