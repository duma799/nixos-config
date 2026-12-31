import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.config
import qs.controls

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 3

  readonly property var battery: UPower.displayDevice
  readonly property var cell: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
  readonly property int level: Math.round(battery.percentage * 100)
  readonly property bool charging: battery.state === UPowerDeviceState.Charging
  readonly property bool full: battery.state === UPowerDeviceState.FullyCharged
  readonly property real watts: Math.abs(battery.changeRate)

  readonly property string summary: {
    if (full) return "Fully charged"
    if (charging) return battery.timeToFull > 0 ? `Full in ${duration(battery.timeToFull)}` : "Charging"
    if (battery.state === UPowerDeviceState.PendingCharge) return "Plugged in, not charging"
    return battery.timeToEmpty > 0 ? `${duration(battery.timeToEmpty)} left` : "On battery"
  }

  function duration(seconds) {
    const minutes = Math.round(seconds / 60)
    return minutes >= 60 ? `${Math.floor(minutes / 60)} h ${minutes % 60} min` : `${minutes} min`
  }

  Header { title: "Battery"; trailing: root.level + "%" }

  Rectangle {
    Layout.fillWidth: true
    Layout.bottomMargin: 4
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
      Behavior on width { Ease { duration: Motion.control } }
    }
  }

  Note { text: root.summary; dim: false }
  Note {
    visible: root.watts > 0.05
    text: root.charging ? "Charging at" : "Using"
    value: root.watts.toFixed(1) + " W"
  }
  Note {
    visible: root.cell?.healthSupported ?? false
    text: "Battery health"
    value: Math.round(root.cell?.healthPercentage ?? 0) + "%"
  }

  SectionLabel { text: "Power Mode" }
  Segments {
    readonly property list<int> profiles: [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
    names: PowerProfiles.hasPerformanceProfile ? ["Saver", "Balanced", "Performance"] : ["Saver", "Balanced"]
    current: profiles.indexOf(PowerProfiles.profile)
    onChosen: index => PowerProfiles.profile = profiles[index]
  }
}
