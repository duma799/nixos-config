import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.controls
import qs.services

// Who is logged in and for how long, and the ways to leave. Restarting and
// shutting down take a second click, as open work would be lost.
RowLayout {
  id: root
  spacing: 10

  property string armed: ""    // the button that waits for its second click
  Timer { id: disarm; interval: 3000; onTriggered: root.armed = "" }
  Connections {
    target: Controls
    function onOpenOnChanged() { root.armed = "" }
  }

  readonly property string user: Quickshell.env("USER") ?? ""
  readonly property string upFor: {
    const minutes = Math.floor(Controls.uptime / 60)
    const hours = Math.floor(minutes / 60)
    if (hours >= 24) return `${Math.floor(hours / 24)} d ${hours % 24} h`
    return hours ? `${hours} h ${minutes % 60} min` : `${minutes} min`
  }

  Portrait {}

  ColumnLayout {
    Layout.fillWidth: true
    spacing: 1
    Text {
      Layout.fillWidth: true
      text: root.user
      elide: Text.ElideRight
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.strong
      font.pixelSize: 14
    }
    Text {
      Layout.fillWidth: true
      text: root.armed ? `Click again to ${root.armed}` : `Up ${root.upFor}`
      elide: Text.ElideRight
      color: root.armed ? Theme.error : Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 11
    }
  }

  component Leave: IconButton {
    property list<string> command
    property string asks: ""   // what the second click will do
    implicitWidth: 32
    implicitHeight: 32
    size: 17
    color: asks && root.armed === asks ? Theme.error : Theme.fg
    onClicked: {
      if (asks && root.armed !== asks) { root.armed = asks; disarm.restart() }
      else Controls.run(command)
    }
  }
  RowLayout {
    spacing: 2
    IconButton { implicitWidth: 32; implicitHeight: 32; size: 17; glyph: "󰒓"; onClicked: { Controls.close(); Settings.show("") } }
    Leave { glyph: "󰌾"; command: ["loginctl", "lock-session"] }
    Leave { glyph: "󰒲"; command: ["systemctl", "suspend"] }
    Leave { glyph: "󰜉"; asks: "restart"; command: ["systemctl", "reboot"] }
    Leave { glyph: "󰐥"; asks: "shut down"; command: ["systemctl", "poweroff"] }
  }
}
