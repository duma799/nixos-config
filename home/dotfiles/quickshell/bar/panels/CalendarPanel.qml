import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.controls

// The weather, and one month with ISO week numbers, so weeks start on Monday. The arrows and
// the scroll wheel change the month, a click on its name goes back to today.
ColumnLayout {
  id: root
  signal closeRequested()
  readonly property bool keepOpen: weather.editing   // typing needs the keyboard
  spacing: 2

  readonly property date today: clock.date
  property int offset: 0      // months from today
  readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
  readonly property date firstShown: addDays(month, -((month.getDay() + 6) % 7))

  function addDays(date, days) { return new Date(date.getFullYear(), date.getMonth(), date.getDate() + days) }

  // The week belongs to the year its Thursday is in.
  function weekNumber(monday) {
    const thursday = addDays(monday, 3)
    const days = Math.round((thursday - new Date(thursday.getFullYear(), 0, 1)) / 86400000)
    return Math.floor(days / 7) + 1
  }

  SystemClock { id: clock; precision: SystemClock.Minutes }

  WeatherCard { id: weather; Layout.fillWidth: true }
  Separator {}

  RowLayout {
    Layout.fillWidth: true
    Layout.leftMargin: 6
    Layout.bottomMargin: 2
    spacing: 2

    Text {
      Layout.fillWidth: true
      text: Qt.formatDate(root.month, "MMMM yyyy")
      color: Theme.fg
      font.family: Theme.font
      font.pixelSize: 13
      font.weight: Theme.strong
      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.offset = 0
      }
    }
    IconButton { glyph: "󰅁"; onClicked: root.offset-- }
    IconButton { glyph: "󰅂"; onClicked: root.offset++ }
  }

  component Cell: Text {
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    Layout.preferredHeight: 24
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    color: Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 11
  }

  // Another month comes in from the side it is on.
  property int shownOffset: 0
  property real slide: 0      // 1 is one step to the right, -1 to the left
  onOffsetChanged: {
    sliding.from = offset > shownOffset ? 1 : -1
    shownOffset = offset
    sliding.restart()
  }
  Ease { id: sliding; target: root; property: "slide"; to: 0; duration: Motion.flow }

  GridLayout {
    opacity: 1 - Math.abs(root.slide)
    transform: Translate { x: root.slide * 36 }
    Layout.fillWidth: true
    columns: 8
    rowSpacing: 0
    columnSpacing: 0

    Repeater {
      model: ["", "Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
      Cell {
        required property string modelData
        text: modelData
        color: Theme.fgDim
        opacity: 0.8
        font.weight: Theme.strong
      }
    }

    // Always six weeks, so the card keeps its height between months.
    Repeater {
      model: 48
      Cell {
        id: cell
        required property int index
        readonly property int column: index % 8
        readonly property bool isWeek: column === 0
        readonly property date day: root.addDays(root.firstShown, Math.floor(index / 8) * 7 + Math.max(0, column - 1))
        readonly property bool isToday: !isWeek && day.toDateString() === root.today.toDateString()

        text: isWeek ? root.weekNumber(day) : day.getDate()
        color: isToday ? Theme.inkOnPrimary : isWeek ? Theme.primary : Theme.fg
        opacity: isWeek ? 0.6 : day.getMonth() === root.month.getMonth() ? 1 : 0.35
        font.weight: isToday ? Theme.heavy : Theme.regular

        Rectangle {
          z: -1
          visible: cell.isToday
          anchors.centerIn: parent
          width: 22
          height: 22
          radius: 11
          color: Theme.primary
        }
      }
    }
  }

  WheelSteps { onStepped: steps => root.offset -= steps }
}
