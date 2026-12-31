import QtQuick
import QtQuick.Layouts

ColumnLayout {
  signal closeRequested()
  readonly property bool keepOpen: weather.editing   // typing needs the keyboard
  WeatherCard { id: weather; Layout.fillWidth: true }
}
