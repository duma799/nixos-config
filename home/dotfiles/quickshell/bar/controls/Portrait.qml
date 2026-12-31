import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config

// The picture in ~/.face, or else the first letter of the user's name
ClippingRectangle {
  id: root
  property int size: 38
  implicitWidth: size
  implicitHeight: size
  radius: size / 2
  color: Theme.primary

  FileView { id: face; path: Quickshell.env("HOME") + "/.face"; printErrors: false }
  Text {
    anchors.centerIn: parent
    text: (Quickshell.env("USER") ?? "").charAt(0).toUpperCase()
    color: Theme.inkOnPrimary
    font.family: Theme.font
    font.weight: Theme.heavy
    font.pixelSize: root.size * 0.45
  }
  Image {
    anchors.fill: parent
    source: face.loaded ? "file://" + face.path : ""
    sourceSize: Qt.size(root.size * 2, root.size * 2)
    fillMode: Image.PreserveAspectCrop
    visible: status === Image.Ready
  }
}
