import QtQuick
import QtQuick.Layouts
import qs.config

Item {
  id: root
  property string glyph: ""
  property string label: ""
  property string sublabel: ""
  property string trailing: ""
  property bool active: false
  property bool busy: false
  property bool checkmark: false
  signal clicked()

  Layout.fillWidth: true
  implicitHeight: 34

  // Rows that turn up, like a network that was just found, fade in from below.
  property real arrived: 0
  Behavior on arrived { Ease { duration: Motion.flow } }
  Component.onCompleted: arrived = 1
  opacity: arrived
  transform: Translate { y: (1 - root.arrived) * 10 }

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: Theme.primary
    opacity: area.pressed ? 0.24 : area.containsMouse ? 0.14 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }

  RowLayout {
    anchors.fill: parent
    anchors.leftMargin: 6
    anchors.rightMargin: 10
    spacing: 8

    Rectangle {
      id: circle
      implicitWidth: 24
      implicitHeight: 24
      radius: 12
      color: root.active ? Theme.primary : Theme.highest
      Behavior on color { ColorAnimation { duration: Motion.control } }

      SequentialAnimation on opacity {
        running: root.busy
        loops: Animation.Infinite
        onRunningChanged: if (!running) circle.opacity = 1
        NumberAnimation { to: 0.45; duration: 550; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 550; easing.type: Easing.InOutSine }
      }

      Text {
        anchors.centerIn: parent
        text: root.glyph
        color: root.active ? Theme.inkOnPrimary : Theme.fg
        font.family: Theme.iconFont
        font.pixelSize: 13
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      Text {
        Layout.fillWidth: true
        text: root.label
        textFormat: Text.PlainText   // networks and devices choose their own names
        elide: Text.ElideRight
        color: Theme.fg
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 12
      }
      Text {
        Layout.fillWidth: true
        visible: root.sublabel !== ""
        text: root.sublabel
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.fgDim
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 10
        opacity: 0.85
      }
    }

    Text {
      visible: root.trailing !== ""
      text: root.trailing
      color: Theme.fgDim
      font.family: Theme.iconFont
      font.pixelSize: 12
    }
    Text {
      visible: root.checkmark
      text: "󰄬"
      color: Theme.primary
      font.family: Theme.iconFont
      font.pixelSize: 13
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
