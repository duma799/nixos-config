import QtQuick
import QtQuick.Layouts

Item {
  id: root
  property string glyph: ""
  property string label: ""
  property string sublabel: ""
  property string trailing: ""
  property bool active: false
  property bool busy: false
  property bool checkmark: false
  property bool dim: false
  signal clicked()

  Layout.fillWidth: true
  implicitHeight: 44

  Rectangle {
    anchors.fill: parent
    radius: 10
    color: Theme.fg
    opacity: area.pressed ? 0.10 : area.containsMouse ? 0.06 : 0
    Behavior on opacity { NumberAnimation { duration: 120 } }
  }

  RowLayout {
    anchors.fill: parent
    anchors.leftMargin: 6
    anchors.rightMargin: 10
    spacing: 10
    opacity: root.dim ? 0.55 : 1

    Rectangle {
      implicitWidth: 30
      implicitHeight: 30
      radius: 15
      color: root.active ? Theme.primary : Theme.highest
      Behavior on color { ColorAnimation { duration: 160 } }

      SequentialAnimation on opacity {
        running: root.busy
        loops: Animation.Infinite
        onRunningChanged: if (!running) parent.opacity = 1
        NumberAnimation { to: 0.45; duration: 550; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 550; easing.type: Easing.InOutSine }
      }

      Text {
        anchors.centerIn: parent
        text: root.glyph
        color: root.active ? Theme.onPrimary : Theme.fg
        font.family: Theme.iconFont
        font.pixelSize: 16
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      Text {
        Layout.fillWidth: true
        text: root.label
        elide: Text.ElideRight
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: 13
      }
      Text {
        Layout.fillWidth: true
        visible: root.sublabel !== ""
        text: root.sublabel
        elide: Text.ElideRight
        color: Theme.fgDim
        font.family: Theme.font
        font.pixelSize: 11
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
      font.pixelSize: 16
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
