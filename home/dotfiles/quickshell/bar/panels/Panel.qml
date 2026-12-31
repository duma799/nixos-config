import QtQuick
import qs.config
import qs.controls

// The card next to the bar. It grows out of the item it belongs to and shrinks
// back into it, holds the content of the open panel and swaps that when another
// item is chosen.
//
// This item is the area in which the pointer keeps the panel open: the card at
// its full size from the start, and the gap to the bar on the way there.
Item {
  id: root

  required property string edge   // of the screen, where the bar is
  required property int reach     // from there to the other side of the bar
  required property real itemAt   // centre of the item it grows out of, along the bar
  property var barItem: null      // that item, for contents that need to know it
  property string name: ""        // the panel that should be shown, empty for none
  property string loaded: ""      // the one in the loader, kept until it is out of sight
  property real swap: 1
  signal closeRequested()

  // Loading takes a few frames, and the motion should not start without them.
  readonly property bool open: name !== "" && loader.status === Loader.Ready
  readonly property bool active: grown > 0
  readonly property bool pressed: press.active
  readonly property bool inUse: hover.hovered || pressed
  readonly property bool keepOpen: loader.item?.keepOpen ?? false   // the content asks to stay open
  readonly property bool quick: loader.item?.quick ?? false         // and to move faster
  readonly property int flow: quick ? Motion.previewMove : Motion.flow
  property real grown: open ? 1 : 0

  // A direction change starts from where the card is, so it never jumps.
  Behavior on grown {
    id: growing
    NumberAnimation {
      duration: growing.targetValue ? root.quick ? Motion.previewOpen : Motion.open : root.quick ? Motion.previewClose : Motion.close
      easing.type: Easing.BezierSpline
      easing.bezierCurve: growing.targetValue ? Motion.openCurve : Motion.closeCurve
    }
  }
  property real spot: itemAt
  Behavior on spot { enabled: root.active; Ease { duration: root.flow } }

  readonly property bool vertical: edge === "left" || edge === "right"
  readonly property int maxHeight: parent.height - Metrics.screenMargin * 2 - (vertical ? 0 : reach)
  function besideItem(size, space) { return Math.max(Metrics.screenMargin, Math.min(space - size - Metrics.screenMargin, Math.round(spot - size / 2))) }
  x: edge === "left" ? reach : edge === "right" ? parent.width - reach - width : besideItem(width, parent.width)
  y: edge === "top" ? reach : edge === "bottom" ? parent.height - reach - height : besideItem(height, parent.height)
  // A panel can ask for another width.
  property int cardWidth: loader.item?.wideness ?? Metrics.panelWidth
  Behavior on cardWidth { enabled: root.active; Ease { duration: root.flow } }
  width: cardWidth + (vertical ? Metrics.panelGap : 0)
  height: card.height + (vertical ? 0 : Metrics.panelGap)
  visible: name !== "" || active

  HoverHandler { id: hover }
  // On top, or the controls would take the press before it gets here.
  Item {
    anchors.fill: parent
    z: 1
    PointHandler { id: press }
  }

  // The keyboard comes back here when a password field is done with it.
  onKeepOpenChanged: if (!keepOpen) forceActiveFocus()
  onActiveChanged: if (!active && name === "") loaded = ""
  onNameChanged: {
    if (name === "") return
    if (loaded === "") { loaded = name; swap = 1 }
    else if (loaded !== name || swap < 1) swapping.restart()
  }

  SequentialAnimation {
    id: swapping
    Ease { target: root; property: "swap"; to: 0; duration: Motion.swapOut }
    ScriptAction { script: if (root.name !== "") root.loaded = root.name }
    Ease { target: root; property: "swap"; to: 1; duration: Motion.swapIn }
  }

  Rectangle {
    id: card
    x: root.edge === "left" ? Metrics.panelGap : 0
    y: root.edge === "top" ? Metrics.panelGap : 0
    width: root.cardWidth
    height: Math.min(root.maxHeight, content.contentHeight)
    Behavior on height { enabled: root.active; Ease { duration: root.flow } }
    visible: root.active
    radius: Metrics.panelRadius
    color: Theme.bar
    border.color: Theme.outline

    // Out of the point where the item meets the inner side of the bar
    transform: Scale {
      origin.x: root.vertical ? (root.edge === "left" ? 0 : root.width) - card.x : root.spot - root.x
      origin.y: root.vertical ? root.spot - root.y : (root.edge === "top" ? 0 : root.height) - card.y
      xScale: root.grown
      yScale: root.grown
    }

    // Clicks between the controls must not reach anything else.
    MouseArea { anchors.fill: parent }

    Flickable {
      id: content
      anchors.fill: parent
      clip: true
      contentHeight: loader.implicitHeight + Metrics.panelPadding * 2
      interactive: contentHeight > root.maxHeight
      boundsBehavior: Flickable.StopAtBounds
      Scroll { view: content }
      // Fades in once the card is large enough to read.
      opacity: Math.max(0, Math.min(1, (root.grown - 0.3) / 0.6)) * root.swap

      Loader {
        id: loader
        x: Metrics.panelPadding
        y: Metrics.panelPadding
        width: parent.width - Metrics.panelPadding * 2
        source: root.loaded ? Qt.resolvedUrl(`${root.loaded}Panel.qml`) : ""

        Binding {
          target: loader.item
          property: "barItem"
          value: root.barItem
          when: loader.item?.barItem !== undefined
        }
        Connections {
          target: loader.item
          function onCloseRequested() { root.closeRequested() }
        }
      }
    }
  }
}
