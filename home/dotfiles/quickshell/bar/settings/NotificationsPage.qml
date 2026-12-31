import QtQuick
import QtQuick.Layouts
import qs.controls
import qs.services

Page {
  Card {
    gap: 16
    SettingRow {
      glyph: Notifications.quiet ? "󰂛" : "󰂚"
      title: "Do Not Disturb"
      note: "No pop-ups. They still wait in the notification center"
      hasSwitch: true
      checked: Notifications.quiet
      onToggled: Notifications.quiet = !Notifications.quiet
    }
    SettingRow { glyph: "󰔛"; title: "How long pop-ups stay"; note: "Unless the app asks for another time" }
    Segments {
      readonly property list<int> seconds: [3, 5, 8, 12]
      names: seconds.map(time => time + " seconds")
      current: seconds.indexOf(Notifications.popupTime / 1000)
      onChosen: index => Notifications.popupTime = seconds[index] * 1000
    }
  }
  Card {
    SettingRow {
      glyph: "󰩺"
      title: Notifications.all.length ? `${Notifications.all.length} in the notification center` : "The notification center is empty"
      PillButton { visible: Notifications.all.length > 0; text: "Clear all"; onClicked: Notifications.clear(Notifications.all) }
    }
  }
}
