import QtQuick
import QtQuick.Layouts
import qs.config

// The items of the bar in their order. Dragging one moves it.
Item {
  id: root
  property var order: Appearance.items
  property string dragged: ""
  readonly property int cell: 42
  Layout.fillWidth: true
  implicitHeight: 40

  Connections { target: Appearance; function onItemsChanged() { root.order = Appearance.items } }

  Rectangle {
    width: root.order.length * root.cell + 8
    height: parent.height
    radius: 13
    color: Theme.bar
    border.color: Theme.outline
    Behavior on width { Ease { duration: Motion.control } }
  }
  Repeater {
    // Always in the same order here, so the one in the hand is not made anew
    model: Array.from(Appearance.items).sort()
    MouseArea {
      id: item
      required property string modelData
      readonly property bool held: root.dragged === modelData
      property real at: 0
      x: held ? at : 4 + root.order.indexOf(modelData) * root.cell
      Behavior on x { enabled: !item.held; Spring {} }
      z: held ? 1 : 0
      y: 4
      width: root.cell
      height: 32
      hoverEnabled: true
      preventStealing: true
      cursorShape: held ? Qt.ClosedHandCursor : Qt.OpenHandCursor
      property real grip: 0
      onPressed: mouse => { grip = mouse.x; at = x; root.dragged = modelData }
      onPositionChanged: mouse => {
        if (!held) return
        at = Math.max(0, Math.min(root.order.length * root.cell - root.cell + 8, mapToItem(root, mouse.x, 0).x - grip))
        const next = root.order.filter(name => name !== modelData)
        next.splice(Math.max(0, Math.min(next.length, Math.round((at - 4) / root.cell))), 0, modelData)
        if (next.join() !== Array.from(root.order).join()) root.order = next
      }
      onReleased: { root.dragged = ""; Appearance.set("modules", Array.from(root.order)) }
      onCanceled: { root.dragged = ""; root.order = Appearance.items }
      Rectangle {
        anchors { fill: parent; margins: 2 }
        radius: 9
        color: Theme.primary
        opacity: item.held ? 0.4 : item.containsMouse ? 0.2 : 0
        Behavior on opacity { Ease { duration: Motion.control } }
      }
      Text {
        anchors.centerIn: parent
        text: Appearance.itemInfo(item.modelData)?.glyph ?? ""
        color: Theme.fg
        font.family: Theme.iconFont
        font.pixelSize: 17
      }
    }
  }
}
