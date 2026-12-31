import QtQuick
import QtQuick.Effects
import qs.config

// One of the black SVGs in icons/, painted in `color`. Another name makes it
// shrink away and come back as the new picture.
Item {
  id: root
  property string name
  property color color: Theme.fg
  property string drawn: ""
  Behavior on color { ColorAnimation { duration: Motion.flow } }

  implicitWidth: 14
  implicitHeight: 14

  Component.onCompleted: drawn = name
  onNameChanged: if (drawn) changing.restart()
  SequentialAnimation {
    id: changing
    Ease { target: picture; property: "size"; to: 0.4; duration: Motion.swapOut }
    ScriptAction { script: root.drawn = root.name }
    Spring { target: picture; property: "size"; to: 1 }
  }

  Image {
    id: image
    anchors.fill: parent
    source: root.drawn ? Qt.resolvedUrl(`../icons/${root.drawn}-symbolic.svg`) : ""
    sourceSize: Qt.size(width, height)
    fillMode: Image.PreserveAspectFit
    visible: false
  }
  MultiEffect {
    id: picture
    property real size: 1
    scale: size
    opacity: Math.min(1, size)
    anchors.fill: image
    source: image
    brightness: 1
    colorization: 1
    colorizationColor: root.color
  }
}
