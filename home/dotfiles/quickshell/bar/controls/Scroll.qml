import QtQuick

// Scrolling for a list, as in a browser: touchpads move it further than Qt does by
// itself, which takes the small steps as they come, and it rolls on afterwards.
// Goes inside the list.
WheelHandler {
  id: root
  required property Flickable view
  readonly property real gain: 5       // for touchpads
  readonly property int notch: 110     // px for one step of a mouse wheel
  property real speed: 0               // px per second, positive is up
  property real last: 0

  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
  target: null
  enabled: view.contentHeight > view.height

  function moveTo(y) { view.contentY = Math.max(view.originY, Math.min(view.originY + view.contentHeight - view.height, y)) }
  onWheel: event => {
    const now = Date.now()
    const fine = event.pixelDelta.y
    if (!fine && event.angleDelta.y) {
      // From where the last step is still going, so quick ones add up
      const from = rolling.running ? rolling.to : view.contentY
      rolling.to = Math.max(view.originY, Math.min(view.originY + view.contentHeight - view.height, from - event.angleDelta.y / 120 * notch))
      rolling.restart()
      return
    }
    if (!fine) return
    rolling.stop()
    view.cancelFlick()
    const part = Math.max(1, Math.min(60, now - last))
    speed = (now - last > 100 ? 0 : speed * 0.6) + fine * gain / part * 1000 * 0.4
    last = now
    moveTo(view.contentY - fine * gain)
    lifted.restart()
  }

  readonly property NumberAnimation rolling: NumberAnimation {
    target: root.view
    property: "contentY"
    duration: 180
    easing.type: Easing.OutCubic
  }
  // No more steps: the fingers are off.
  readonly property Timer lifted: Timer {
    interval: 45
    onTriggered: { if (Math.abs(root.speed) > 250) root.view.flick(0, root.speed); root.speed = 0 }
  }
}
