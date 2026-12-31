pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.config

// Receives the notifications of all apps. Each one is shown as a pop-up for a
// moment and then stays in the notification center until it is dismissed.
Singleton {
  id: root

  property alias popupTime: kept.popupTime // ms, for apps that do not ask for a time
  readonly property int historySize: 50

  readonly property var all: Array.from(server.trackedNotifications.values).reverse()   // newest first
  readonly property var popups: shown.map(id => all.find(n => n.id === id)).filter(n => n)
  property list<int> shown: []             // ids of the pop-ups, newest first
  property bool held: false                // the pointer is on a pop-up, so none may leave
  property bool centerOpen: false
  property alias quiet: saved.quiet        // do not disturb

  function receive(notification) {
    const times = {}
    for (const other of all) times[other.id] = receivedAt(other)
    times[notification.id] = Appearance.time(new Date())
    saved.times = JSON.stringify(times)
    show(notification)
  }
  function show(notification) {
    if (quiet || centerOpen) hide(notification)
    else shown = [notification.id, ...popups.map(n => n.id).filter(id => id !== notification.id)]
  }
  // Only takes the pop-up away, the notification stays in the center.
  function hide(notification) {
    shown = shown.filter(id => id !== notification.id)
    if (notification.transient) notification.expire()
  }
  function hideAll() { popups.forEach(hide) }
  function clear(notifications) { Array.from(notifications).forEach(n => n.dismiss()) }

  function defaultAction(notification) { return notification.actions.find(a => a.identifier === "default") ?? null }
  function receivedAt(notification) { return JSON.parse(saved.times)[notification.id] ?? "" }

  onCenterOpenChanged: if (centerOpen) hideAll()

  onPopupTimeChanged: file.writeAdapter()
  FileView {
    id: file
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/notifications.json"
    blockLoading: true
    printErrors: false   // it does not exist before the first change
    JsonAdapter { id: kept; property int popupTime: 5000 }
  }

  // Survives a reload of the shell while editing it.
  PersistentProperties {
    id: saved
    reloadableId: "notifications"
    property bool quiet: false
    property string times: "{}"   // when each one came, as JSON, since objects are lost in a reload
  }

  NotificationServer {
    id: server
    keepOnReload: true
    actionsSupported: true
    bodyMarkupSupported: true
    imageSupported: true
    persistenceSupported: true

    onNotification: notification => {
      notification.tracked = true
      if (!notification.lastGeneration) root.receive(notification)
      root.clear(root.all.slice(root.historySize))
    }
  }

  // An app can change a notification later on, which counts as a new one.
  Instantiator {
    model: ScriptModel { values: root.all }
    Connections {
      required property Notification modelData
      target: modelData
      function onSummaryChanged() { root.receive(modelData) }
      function onBodyChanged() { root.receive(modelData) }
    }
  }

  Instantiator {
    model: ScriptModel { values: root.popups }
    Timer {
      required property Notification modelData
      readonly property real wanted: modelData.expireTimeout
      interval: wanted > 0 ? wanted : root.popupTime
      running: !root.held && wanted !== 0 && modelData.urgency !== NotificationUrgency.Critical
      onTriggered: root.hide(modelData)
    }
  }

  // For the keyboard shortcuts: qs -c bar ipc call notifications <function>
  IpcHandler {
    target: "notifications"
    function invoke(): void {
      const newest = root.popups[0]
      if (!newest) return
      const action = root.defaultAction(newest)
      if (action) action.invoke()
      else root.hide(newest)
    }
    function dismiss(): void { if (root.popups.length) root.hide(root.popups[0]) }
    function dismissAll(): void { root.hideAll() }
    function restore(): void {
      const last = root.all.find(n => !root.shown.includes(n.id))
      if (last) root.show(last)
    }
    function toggleQuiet(): void { root.quiet = !root.quiet }
    // For the lock screen, which tells how many there are but not what they say
    function count(): int { return root.all.length }
    function isQuiet(): bool { return root.quiet }
  }
}
