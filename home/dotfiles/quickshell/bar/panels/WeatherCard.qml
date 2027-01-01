import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

// The weather now and for the next days. A click on the city changes it.
ColumnLayout {
  id: root
  property bool editing: false
  spacing: 6
  Component.onCompleted: { Weather.missing = ""; Weather.refresh() }

  component Label: Text {
    textFormat: Text.PlainText
    color: Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 11
  }

  RowLayout {
    Layout.fillWidth: true
    Layout.leftMargin: 6
    Layout.rightMargin: 6
    spacing: 10
    Text {
      text: Weather.now ? Weather.glyph(Weather.now.weather_code, Weather.now.is_day === 1) : "󰖐"
      color: Theme.primary
      font.family: Theme.iconFont
      font.pixelSize: 30
    }
    Label {
      visible: Weather.now !== null
      text: Appearance.degrees(Weather.now?.temperature_2m ?? 0)
      font.weight: Theme.strong
      font.pixelSize: 26
    }
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      Label {
        Layout.fillWidth: true
        elide: Text.ElideRight
        text: Weather.now ? Weather.describe(Weather.now.weather_code) : Weather.asking && !Weather.problem ? "Asking…" : "No weather yet"
        font.weight: Theme.strong
        font.pixelSize: 12
      }
      Label {
        Layout.fillWidth: true
        elide: Text.ElideRight
        text: (Weather.place || "Choose a city") + (Weather.now ? ` · feels like ${Appearance.degrees(Weather.now.apparent_temperature)}` : "")
        color: place.containsMouse ? Theme.primary : Theme.fgDim
        MouseArea {
          id: place
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.editing = !root.editing
        }
      }
    }
  }
  TextBox {
    id: field
    visible: root.editing
    Layout.fillWidth: true
    implicitHeight: 30
    radius: 9
    size: 12
    hint: Weather.zoneCity ? `City, empty for ${Weather.zoneCity}` : "City"
    onVisibleChanged: if (visible) { clear(); take() }
    onAccepted: { Weather.setCity(text.trim()); root.editing = false }
    onCancelled: event => { root.editing = false; event.accepted = true }
  }
  Label {
    visible: Weather.problem !== ""
    Layout.fillWidth: true
    Layout.leftMargin: 6
    wrapMode: Text.Wrap
    text: Weather.problem
    color: Theme.error
  }
  Row {
    id: week
    visible: Weather.days.length > 0
    Layout.fillWidth: true
    Repeater {
      model: Weather.days
      Column {
        id: day
        required property var modelData
        required property int index
        width: week.width / Weather.days.length
        spacing: 1
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: day.index ? Qt.formatDate(day.modelData.date, "ddd") : "Today"; color: Theme.fgDim; font.pixelSize: 10 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.glyph(day.modelData.code); color: Theme.primary; font.family: Theme.iconFont; font.pixelSize: 18 }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Appearance.degrees(day.modelData.high); font.weight: Theme.strong }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Appearance.degrees(day.modelData.low); color: Theme.fgDim; font.pixelSize: 10 }
      }
    }
  }
}
