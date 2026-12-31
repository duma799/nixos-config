import QtQuick
import QtQuick.Layouts
import qs.config

// A row of choices of which one is selected.
Rectangle {
  id: root
  property list<string> names
  property var notes: ({})     // small print above some of the names
  property list<string> faces  // the font of each name, if not the usual one
  property int current: -1
  signal chosen(int index)

  Layout.fillWidth: true
  implicitHeight: Object.keys(notes).length ? 38 : 28
  radius: 9
  color: Theme.highest

  RowLayout {
    anchors.fill: parent
    anchors.margins: 3
    spacing: 2

    Repeater {
      model: root.names
      Rectangle {
        id: segment
        required property string modelData
        required property int index
        readonly property bool selected: index === root.current

        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitWidth: label.implicitWidth + 10
        radius: 7
        color: selected ? Theme.primary : Qt.alpha(Theme.primary, area.containsMouse ? 0.16 : 0)
        Behavior on color { ColorAnimation { duration: Motion.control } }

        Text {
          id: label
          anchors.centerIn: parent
          anchors.verticalCenterOffset: note.visible ? 5 : 0
          text: segment.modelData
          color: segment.selected ? Theme.inkOnPrimary : Theme.fg
          width: Math.min(implicitWidth, parent.width - 6)
          elide: Text.ElideRight
          font.family: root.faces[segment.index] ?? Theme.font
          font.pixelSize: 11
          font.weight: segment.selected ? Theme.strong : Theme.regular
        }
        Text {
          id: note
          anchors { horizontalCenter: parent.horizontalCenter; bottom: label.top; bottomMargin: -1 }
          visible: text !== ""
          text: root.notes[segment.modelData] ?? ""
          color: label.color
          opacity: 0.75
          font.family: Theme.font
          font.weight: Theme.regular
          font.pixelSize: 8
        }
        MouseArea {
          id: area
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.chosen(segment.index)
        }
      }
    }
  }
}
