import QtQuick
import qs.config
import qs.services

GlyphItem {
  panel: "Weather"
  glyph: Weather.now ? Weather.glyph(Weather.now.weather_code, Weather.now.is_day === 1) : "󰖐"
  text: Weather.now ? Appearance.degrees(Weather.now.temperature_2m) : ""
  Component.onCompleted: Weather.refresh()
}
