import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 2

  readonly property var dev: UPower.displayDevice
  readonly property var bat: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
  function pct(p) { return Math.round(p > 1 ? p : p * 100) }
  readonly property int level: dev ? pct(dev.percentage) : 0
  readonly property int state: dev?.state ?? UPowerDeviceState.Unknown
  readonly property bool charging: state === UPowerDeviceState.Charging
  readonly property bool full: state === UPowerDeviceState.FullyCharged

  function duration(s) {
    if (!s || s <= 0) return ""
    const h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60)
    return h > 0 ? `${h} h ${m} min` : `${m} min`
  }
  readonly property string summary: {
    if (full) return "Fully charged"
    if (charging) {
      const t = duration(dev.timeToFull)
      return t ? `Charging, full in ${t}` : "Charging"
    }
    if (state === UPowerDeviceState.PendingCharge) return "Plugged in, not charging"
    const t = duration(dev?.timeToEmpty)
    return t ? `${t} remaining` : "On battery"
  }

  Header { title: "Battery"; trailing: root.level + "%" }

  Rectangle {
    Layout.fillWidth: true
    Layout.leftMargin: 6
    Layout.rightMargin: 6
    implicitHeight: 10
    radius: 5
    color: Theme.highest
    Rectangle {
      height: parent.height
      radius: parent.radius
      width: Math.max(parent.height, parent.width * root.level / 100)
      color: root.charging || root.full ? Theme.primary
           : root.level <= 10 ? Theme.error
           : root.level <= 20 ? Theme.warn : Theme.fg
      Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    }
  }

  component Line: RowLayout {
    property string k
    property string v
    visible: v !== ""
    Layout.fillWidth: true
    Layout.leftMargin: 6
    Layout.rightMargin: 6
    Text { text: k; color: Theme.fgDim; font.family: Theme.font; font.pixelSize: 12; Layout.fillWidth: true }
    Text { text: v; color: Theme.fg; font.family: Theme.font; font.pixelSize: 12 }
  }

  Item { implicitHeight: 6 }
  Text {
    Layout.fillWidth: true
    Layout.leftMargin: 6
    text: root.summary
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: 13
  }
  Line {
    k: root.charging ? "Charging at" : "Using"
    v: root.dev && Math.abs(root.dev.changeRate) > 0.05 ? Math.abs(root.dev.changeRate).toFixed(1) + " W" : ""
  }
  Line {
    k: "Battery health"
    v: root.bat?.healthSupported ? root.pct(root.bat.healthPercentage) + "%" : ""
  }

  SectionLabel { text: "Power Mode" }

  Rectangle {
    Layout.fillWidth: true
    Layout.leftMargin: 6
    Layout.rightMargin: 6
    Layout.bottomMargin: 4
    id: segbar
    implicitHeight: 34
    radius: 10
    color: Theme.highest

    readonly property var modes: [
      { p: PowerProfile.PowerSaver, name: "Saver", glyph: "󰌪" },
      { p: PowerProfile.Balanced, name: "Balanced", glyph: "󰾅" },
    ].concat(PowerProfiles.hasPerformanceProfile ? [{ p: PowerProfile.Performance, name: "Performance", glyph: "󰓅" }] : [])

    RowLayout {
      anchors.fill: parent
      anchors.margins: 3
      spacing: 3
      Repeater {
        model: segbar.modes
        Rectangle {
          required property var modelData
          readonly property bool sel: PowerProfiles.profile === modelData.p
          Layout.fillWidth: true
          Layout.fillHeight: true
          radius: 8
          color: sel ? Theme.primary : seg.containsMouse ? Qt.alpha(Theme.fg, 0.06) : "transparent"
          Behavior on color { ColorAnimation { duration: 150 } }
          Text {
            anchors.centerIn: parent
            text: modelData.name
            color: parent.sel ? Theme.onPrimary : Theme.fg
            font.family: Theme.font
            font.pixelSize: 12
            font.weight: parent.sel ? Font.DemiBold : Font.Normal
          }
          MouseArea {
            id: seg
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: PowerProfiles.profile = modelData.p
          }
        }
      }
    }
  }
}
