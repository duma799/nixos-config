import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.controls
import qs.panels
import qs.services

Page {
  SystemClock { id: clock; precision: SystemClock.Minutes }

  Card {
    title: "Clock"
    gap: 16
    SettingRow {
      glyph: "󰅐"
      title: "24-hour clock"
      note: `In the bar, on notifications and on the lock screen: ${Appearance.time(clock.date)}`
      hasSwitch: true
      checked: Appearance.clock24
      onToggled: Appearance.set("clock24", !Appearance.clock24)
    }
    SettingRow {
      glyph: "󰔛"
      title: "Seconds"
      note: "Always in the bar, not only while the notifications are open"
      hasSwitch: true
      checked: Appearance.seconds
      onToggled: Appearance.set("seconds", !Appearance.seconds)
    }
    SettingRow { glyph: "󰃭"; title: "Date in the bar" }
    Segments {
      readonly property list<string> formats: ["MMM dd", "ddd d", "ddd, MMM d", "d MMM", "dd.MM", "MM/dd"]
      names: formats.map(format => Qt.formatDate(clock.date, format))
      current: formats.indexOf(Appearance.dateFormat)
      onChosen: index => Appearance.set("dateFormat", formats[index])
    }
  }
  Card {
    title: "Weather"
    gap: 16
    WeatherCard { id: weather; Layout.fillWidth: true }
    SettingRow {
      glyph: "󰍎"
      title: "City"
      note: Weather.city ? "The one you typed" : "That of the time zone"
      PillButton { text: "Change…"; onClicked: weather.editing = !weather.editing }
    }
    SettingRow {
      glyph: "󰔏"
      title: "Fahrenheit"
      note: "Instead of Celsius"
      hasSwitch: true
      checked: Appearance.fahrenheit
      onToggled: Appearance.set("fahrenheit", !Appearance.fahrenheit)
    }
    SettingRow {
      glyph: "󰖐"
      title: "In the bar"
      note: "The temperature, beside the status icons"
      hasSwitch: true
      checked: Appearance.items.includes("Weather")
      onToggled: Appearance.toggleItem("Weather")
    }
  }
}
