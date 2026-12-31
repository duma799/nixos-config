import QtQuick
import QtQuick.Layouts
import qs.config

// A small screen with one of the shapes of the bar on it, at the chosen edge.
Item {
  id: root
  required property string display    // for which it is chosen
  required property string style
  required property string label
  readonly property string edge: Appearance.edgeOn(display)
  readonly property bool vertical: edge === "left" || edge === "right"
  readonly property bool selected: Appearance.barOn(display) === style

  Layout.fillWidth: true
  Layout.preferredWidth: 1     // all of the same width
  implicitHeight: 58

  // One piece of the bar. `hangs` leaves only its lower corners round.
  component Piece: Rectangle {
    property bool hangs: false
    y: hangs ? 0 : 4
    height: 7
    radius: 3
    topLeftRadius: hangs ? 0 : radius
    topRightRadius: hangs ? 0 : radius
    color: Theme.primary
  }

  Rectangle {
    id: screen
    width: parent.width
    height: 38
    radius: 8
    color: Theme.highest
    border.width: root.selected ? 2 : 1
    border.color: root.selected ? Theme.primary : Theme.outline
    scale: area.pressed ? 0.94 : 1
    Behavior on scale { Ease { duration: Motion.press } }

    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      color: Theme.primary
      opacity: root.selected ? 0.20 : area.containsMouse ? 0.12 : 0
      Behavior on opacity { Ease { duration: Motion.control } }
    }
    Item {
      id: inside
      anchors { fill: parent; margins: 4 }
      Item {
        id: desk
        width: root.vertical ? inside.height : inside.width
        transform: EdgeTransform { edge: root.edge; size: root.vertical ? inside.width : inside.height }
        Piece { visible: root.style === "split"; hangs: true; width: desk.width * 0.34; bottomLeftRadius: 0 }
        Piece { visible: root.style === "split"; hangs: true; width: desk.width * 0.34; x: desk.width - width; bottomRightRadius: 0 }
        Piece { visible: root.style === "full"; hangs: true; width: desk.width; radius: 0 }
        Piece { visible: root.style === "floating"; x: 2; width: desk.width - 4 }
        Piece { visible: root.style === "center"; hangs: true; width: desk.width * 0.6; x: (desk.width - width) / 2 }
        Piece { visible: root.style === "bubbles"; x: 0; width: 7 }
        Piece { visible: root.style === "bubbles"; x: 9; width: desk.width * 0.24 }
        Piece { visible: root.style === "bubbles"; x: desk.width * 0.48; width: desk.width * 0.2 }
        Piece { visible: root.style === "bubbles"; x: desk.width - width; width: desk.width * 0.27 }
      }
    }
  }
  Text {
    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
    text: root.label
    color: root.selected ? Theme.primary : Theme.fg
    font.family: Theme.font
    font.weight: root.selected ? Theme.strong : Theme.regular
    font.pixelSize: 10
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Appearance.setBar(root.style, root.display)
  }
}
