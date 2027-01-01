import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.control
import qs.controls
import qs.services

Page {
  id: root
  property string display: Appearance.focusedKey()     // the one that is changed here

  Card {
    visible: Appearance.several
    title: "Displays"
    Segments {
      names: ["Same on all", "Each its own"]
      current: Appearance.separate ? 1 : 0
      onChosen: index => Appearance.setSeparate(index === 1, root.display)
    }
    Segments {
      visible: Appearance.separate
      readonly property list<string> keys: Quickshell.screens.map(screen => Appearance.keyOf(screen))
      names: Quickshell.screens.map(screen => screen.name)
      current: keys.indexOf(root.display)
      onChosen: index => root.display = keys[index]
    }
  }
  Card {
    title: "Shape and items"
    BarChoices { Layout.fillWidth: true; display: root.display }
  }
  Card {
    title: "Order of the items"
    SettingRow { title: "Drag them into the order you like"; note: "Choose above which ones there are" }
    Arrange {}
  }
  Card {
    title: "Pinned apps"
    SettingRow {
      visible: !Pins.ids.length
      title: "None yet"
      note: "Drag an app from the launcher to the bar, or right click it there"
    }
    Repeater {
      model: Pins.ids
      SettingRow {
        id: pin
        required property string modelData
        required property int index
        picture: Apps.iconSource(Pins.entry(modelData)?.icon)
        title: Pins.entry(modelData)?.name ?? modelData
        IconButton { enabled: pin.index > 0; opacity: enabled ? 1 : 0.3; glyph: "󰁝"; onClicked: Pins.move(pin.modelData, -1) }
        IconButton { enabled: pin.index < Pins.ids.length - 1; opacity: enabled ? 1 : 0.3; glyph: "󰁅"; onClicked: Pins.move(pin.modelData, 1) }
        IconButton { glyph: "󰐄"; onClicked: Pins.toggle(pin.modelData) }
      }
    }
  }
}
