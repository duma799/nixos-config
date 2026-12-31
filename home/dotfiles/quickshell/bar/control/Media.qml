import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.config
import qs.controls

// What is playing, or was last. Hidden while no app offers its controls.
Rectangle {
  id: root
  readonly property var players: Mpris.players.values
  readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? players.find(p => p.trackTitle) ?? null
  readonly property real progress: player?.positionSupported && player.lengthSupported && player.length > 0
    ? Math.min(1, player.position / player.length) : 0

  visible: player !== null
  Layout.fillWidth: true
  implicitHeight: 76
  radius: 14
  color: Theme.highest

  // The position is only read when asked for.
  Timer {
    running: root.visible && (root.player?.isPlaying ?? false)
    interval: 1000
    repeat: true
    triggeredOnStart: true
    onTriggered: root.player.positionChanged()
  }

  RowLayout {
    anchors { fill: parent; margins: 10 }
    spacing: 10

    ClippingRectangle {
      implicitWidth: 56
      implicitHeight: 56
      radius: 9
      color: Theme.bar
      Text {
        anchors.centerIn: parent
        text: "󰝚"
        color: Theme.primary
        font.family: Theme.iconFont
        font.pixelSize: 22
      }
      Image {
        anchors.fill: parent
        source: root.player?.trackArtUrl ?? ""
        sourceSize: Qt.size(112, 112)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2
      Text {
        Layout.fillWidth: true
        text: root.player?.trackTitle || root.player?.identity || ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.fg
        font.family: Theme.font
        font.weight: Theme.strong
        font.pixelSize: 12
      }
      Text {
        Layout.fillWidth: true
        text: root.player?.trackArtist ?? ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.fgDim
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 11
      }
      Rectangle {
        Layout.fillWidth: true
        Layout.topMargin: 5
        implicitHeight: 4
        radius: 2
        color: Theme.outline
        visible: root.progress > 0
        Rectangle {
          width: parent.width * root.progress
          height: parent.height
          radius: 2
          color: Theme.primary
        }
      }
    }

    RowLayout {
      spacing: 0
      IconButton { glyph: "󰒮"; size: 18; enabled: root.player?.canGoPrevious ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.player.previous() }
      IconButton {
        implicitWidth: 32
        implicitHeight: 32
        glyph: root.player?.isPlaying ? "󰏤" : "󰐊"
        size: 24
        color: Theme.primary
        enabled: root.player?.canTogglePlaying ?? false
        onClicked: root.player.togglePlaying()
      }
      IconButton { glyph: "󰒭"; size: 18; enabled: root.player?.canGoNext ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.player.next() }
    }
  }
}
