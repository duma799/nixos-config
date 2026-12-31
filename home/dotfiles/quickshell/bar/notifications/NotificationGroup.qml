import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.config
import qs.controls
import qs.services

// All notifications of one app in the center, the newest few until expanded.
Column {
  id: root
  required property string app
  property bool expanded: false
  property bool settled: false     // the center is open, so what comes now is new
  property alias here: presence.here
  signal activated()
  signal gone()

  readonly property int folded: 3
  readonly property int gap: 6
  readonly property var notifications: Notifications.all.filter(n => n.appName === app)

  Presence { id: presence; shown: root.settled ? 0 : 1; onGone: root.gone() }
  opacity: Math.min(1, presence.shown)

  RowLayout {
    width: parent.width
    SectionLabel { text: root.app || "Other" }
    IconButton {
      implicitWidth: 20
      implicitHeight: 20
      glyph: "󰅖"
      size: 11
      onClicked: Notifications.clear(root.notifications)
    }
  }
  Repeater {
    model: Lingering {
      id: cards
      current: root.expanded ? root.notifications : root.notifications.slice(0, root.folded)
    }
    // Room for the card and the gap above it, which opens and closes.
    Item {
      id: slot
      required property Notification modelData
      width: root.width
      height: (card.height + root.gap) * Math.max(0, room.shown)

      Presence {
        id: room
        here: cards.has(slot.modelData)
        shown: root.settled ? 0 : 1
        onGone: cards.drop(slot.modelData)
      }
      NotificationCard {
        id: card
        y: root.gap
        width: parent.width
        notification: slot.modelData
        opacity: Math.min(1, room.shown)
        scale: 0.85 + 0.15 * room.shown
        onActivated: if (Notifications.defaultAction(slot.modelData)) root.activated()
      }
    }
  }
  Item {
    visible: root.notifications.length > root.folded
    width: more.width
    height: more.height + root.gap
    PillButton {
      id: more
      y: root.gap
      text: root.expanded ? "Show less" : `${root.notifications.length - root.folded} more`
      onClicked: root.expanded = !root.expanded
    }
  }
}
