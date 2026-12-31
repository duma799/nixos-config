import QtQuick
import qs.config
import qs.services

// The logo of the app that is being dragged. The launcher and the bar both draw
// it, as each can only draw in its own window.
Image {
  id: root
  property point origin: Qt.point(0, 0)    // of the window on the screen
  required property string monitor
  property real size: Pins.dropAt >= 0 ? 24 : 52
  Behavior on size { Ease { duration: Motion.hover } }

  visible: Pins.dragged !== "" && Pins.monitor === monitor
  x: Pins.at.x - origin.x - size / 2
  y: Pins.at.y - origin.y - size / 2
  z: 10
  width: size
  height: size
  opacity: 0.9
  source: visible ? Apps.iconSource(Pins.entry(Pins.dragged)?.icon) : ""
  sourceSize: Qt.size(128, 128)
  fillMode: Image.PreserveAspectFit
  mipmap: true
}
