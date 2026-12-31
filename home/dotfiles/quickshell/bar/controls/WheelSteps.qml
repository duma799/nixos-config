import QtQuick

// Scrolling in whole steps. Touchpads send many small ones, so they are added up.
WheelHandler {
  id: root
  signal stepped(int steps)   // positive is up
  property int rest: 0

  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
  onWheel: event => {
    rest += event.angleDelta.y
    const steps = Math.trunc(rest / 120)
    rest -= steps * 120
    if (steps) stepped(steps)
  }
}
