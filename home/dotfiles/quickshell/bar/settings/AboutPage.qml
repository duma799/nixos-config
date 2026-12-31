import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.items
import qs.services

Page {
  component Fact: Note { dim: false; visible: value !== "" }

  Card {
    RowLayout {
      spacing: 18
      Layout.margins: 6
      Icon { implicitWidth: 56; implicitHeight: 56; name: "nixos"; color: Theme.primary }
      ColumnLayout {
        spacing: 2
        Text { text: Machine.system; color: Theme.fg; font.family: Theme.font; font.weight: Theme.heavy; font.pixelSize: 22 }
        Text { text: Machine.model; color: Theme.fgDim; font.family: Theme.font; font.weight: Theme.regular; font.pixelSize: 13 }
      }
    }
  }
  Card {
    gap: 8
    Fact { text: "Version"; value: Machine.version }
    Fact { text: "Kernel"; value: Machine.kernel }
    Fact { text: "Hyprland"; value: Machine.hyprland }
    Fact { text: "Processor"; value: Machine.processor }
    Fact { text: "Memory"; value: Machine.memory ? Machine.size(Machine.memory) : "" }
    Fact { text: "Disk"; value: Machine.disk ? `${Machine.size(Machine.diskUsed)} of ${Machine.size(Machine.disk)} used` : "" }
  }
  Card {
    SettingRow {
      glyph: "󰉋"
      title: "The configuration of this system"
      note: "In ~/nixos. Run rebuild after changing it"
      PillButton { text: "Open folder"; onClicked: Controls.run(["uwsm", "app", "--", "nautilus", Appearance.home + "/nixos"]) }
    }
  }
}
