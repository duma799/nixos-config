import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import qs.config
import qs.control
import qs.extras
import qs.items
import qs.notifications
import qs.panels
import qs.pins
import qs.services
import qs.workspaces

// The bar on one monitor. The window is as large as the screen so panels have
// room to grow, but only the bar and what is open take clicks. BarSpace.qml
// keeps the windows below it.
//
// The bar has five parts: the logo, the pinned apps, the workspaces, the clock
// and the controls.
// DisplayLook decides where they are, and BarBackground what is behind them. All
// of this is laid out for the top edge and then turned to the one that was chosen,
// so "width" and "x" mean along the bar, and "left" is where it starts.
PanelWindow {
  id: root

  anchors { top: true; left: true; right: true; bottom: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "qs-bar"
  WlrLayershell.keyboardFocus: control.grabbing ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

  property alias look: look
  DisplayLook { id: look; screen: root.screen }
  readonly property string style: look.bar
  readonly property bool bubbles: style === "bubbles"
  readonly property bool centered: style === "center"

  readonly property string edge: look.edge
  readonly property real length: look.vertical ? height : width

  // Where the camera of the laptop covers the middle, the clock stays on the right.
  readonly property bool notch: look.notched && edge === "top"
  readonly property bool middleClock: !notch && style !== "split" && !taskbar
  // A full bar at the bottom has the workspaces in the middle and the clock in
  // the corner.
  readonly property bool taskbar: style === "full" && edge === "bottom"

  // Around the middle, both halves are as wide as the wider one needs to be.
  readonly property real leftHalf: logo.width + pins.width + workspaces.width
  readonly property real rightHalf: controls.width + (middleClock ? 0 : clockRow.width)
  readonly property real middle: notch ? Metrics.notchWidth / 2 : clockRow.width / 2 + 20
  property real half: Math.max(leftHalf, rightHalf) + middle + Metrics.endWidth
  Behavior on half { enabled: root.centered && look.away === 0; Ease { duration: Motion.flow } }

  readonly property real leftEdge: centered ? Math.round(length / 2 - half) : look.floats ? Metrics.screenMargin : 0
  readonly property real rightEdge: length - leftEdge
  readonly property int bubblePadding: 5

  // The place among the pinned apps for one that is dragged to this point, or -1
  // if that is not at the bar.
  function dropPlace(point) {
    const across = { top: point.y, bottom: height - point.y, left: point.x, right: width - point.x }[edge]
    if (across > look.reach + 20) return -1
    const along = (look.vertical ? point.y : point.x) - pins.x
    return Math.max(0, Math.min(Pins.ids.length, Math.round(along / pins.cell)))
  }
  Binding {
    target: Pins
    property: "dropAt"
    value: pins.dropAt
    when: Pins.dragged !== "" && Pins.monitor === root.screen.name
  }

  // Where a part of the bar takes clicks. Not `item`, which does not notice when
  // the strip around the part moves, as it does while the bar changes its shape.
  component Part: Region {
    required property Item of
    readonly property int across: root.edge === "bottom" ? root.height - look.reach : root.edge === "right" ? root.width - look.reach : look.gap
    x: look.vertical ? across : of.x
    y: look.vertical ? of.x : across
    width: look.vertical ? Metrics.barHeight : of.width
    height: look.vertical ? of.width : Metrics.barHeight
  }
  mask: Region {
    Part { of: logo }
    Part { of: workspaces }
    Part { of: pins }
    Part { of: clockRow }
    Part { of: controls }
    // The whole window while a button is held, or a drag would end at the edge.
    Region { item: panel.pressed ? everything : control.open ? panel : null }
    Region { item: control.center ? center : null }
    Region { item: popups.visible ? popups : null }
  }

  Item { id: everything; anchors.fill: parent }

  PanelControl {
    id: control
    hovered: [...pins.items, ...Array.from(controls.children, part => part.item ?? part), ...clockRow.children].find(item => item.containsMouse) ?? null
    overPanel: panel.inUse
    onGrabbingChanged: if (grabbing) Controls.close()
  }
  Connections {
    target: Controls
    function onOpenOnChanged() { if (Controls.openOn) control.close() }
  }
  onEdgeChanged: control.close()
  ControlCenter { id: controlCenter; screen: root.screen; monitor: root.screen.name; bar: root }

  // Gives what was opened by a click the keyboard and closes it on a click anywhere else.
  HyprlandFocusGrab {
    windows: [root]
    active: control.grabbing
    onCleared: control.close()
  }

  Item {
    transform: EdgeTransform { edge: root.edge; size: look.vertical ? root.width : root.height }

    // All of the bar, so it can leave over the edge as one
    Item {
      id: strip
      width: root.length
      y: look.gap - (look.reach + 2) * look.away

      BarBackground {
        look: root.look
        width: parent.width
        logoPart: logo
        workspacesPart: workspaces
        pinsPart: pins
        clockPart: clockRow
        controlsPart: controls
        leftEdge: root.leftEdge
        rightEdge: root.rightEdge
        padding: root.bubblePadding
      }

      BarItem {
        id: logo
        x: root.leftEdge + (root.centered ? Metrics.endWidth - leading : 0)
        leading: root.bubbles ? 10 : root.style === "floating" ? 13 : 16   // up to the edge
        trailing: root.bubbles ? 10 : 9
        lift: -1                   // level with the app logos
        highlight: false
        active: controlCenter.open
        onLeftClicked: Controls.toggle(root.screen.name)
        Icon { width: 16; height: 16; name: "nixos"; color: Theme.primary }
      }

      PinStrip {
        id: pins
        x: logo.x + logo.width + (root.bubbles ? Metrics.bubbleGap + root.bubblePadding : 0)
        line: !root.bubbles && !root.taskbar
        markInside: root.edge === "top"
        opened: control.item
        onMenuRequested: item => { if (control.item === item) control.pinned = true; else control.click(item) }
        onWindowsRequested: item => { if (!control.pinned) control.click(item) }
        onUsed: control.close()
        onDragged: (app, at) => Pins.drag(app, root.screen.name, at)
        dropAt: Pins.dragged && Pins.monitor === root.screen.name ? root.dropPlace(Pins.at) : -1
        onUnpinned: item => { if (control.item === item) control.close() }
      }

      WorkspaceStrip {
        id: workspaces
        readonly property real first: pins.x + pins.width + (root.bubbles ? pins.there * (Metrics.bubbleGap + root.bubblePadding * 2) : 0)
        x: root.taskbar ? Math.max(first, Math.round((parent.width - width) / 2)) : first
        monitor: root.screen.name
        activeId: Hyprland.monitorFor(root.screen)?.activeWorkspace?.id ?? 0
        onActiveIdChanged: control.close()
      }

      Row {
        id: clockRow
        readonly property real end: root.rightEdge - (root.centered ? Metrics.endWidth - 9 : 0)
        x: root.middleClock ? Math.round((parent.width - width) / 2) : end - width

        // Two items that read as one text, split in the middle of the space.
        TextItem {
          id: date
          panel: "Calendar"
          active: control.item === date
          onLeftClicked: control.click(date)
          leading: root.bubbles ? 12 : 6
          trailing: glow
          text: Qt.formatDateTime(clock.date, Appearance.dateFormat)
        }
        ClockItem {
          id: time
          active: control.center
          seconds: control.center || Appearance.seconds
          time: clock.date
          leading: glow
          trailing: root.middleClock ? date.leading : root.bubbles ? 12 : root.centered ? 9 : root.style === "floating" ? 14 : 18
          onLeftClicked: control.toggleCenter()
        }
      }

      Row {
        id: controls
        x: (root.middleClock ? clockRow.end - (root.bubbles ? root.bubblePadding : root.centered ? 6 : 10)
          : clockRow.x - (root.bubbles ? Metrics.bubbleGap + root.bubblePadding : 0)) - width

        Repeater {
          // By name, since the apps themselves are gone before their icons are.
          // Not Blueman, which runs for pairing, as the bar has its own Bluetooth item.
          model: Lingering { id: tray; current: SystemTray.items.values.filter(item => item.id !== "blueman").map(String) }
          TrayItem {
            id: app
            required property string modelData
            key: modelData
            here: tray.has(modelData)
            onHereChanged: if (!here && control.item === app) control.close()
            onGone: tray.drop(modelData)
            active: control.item === app
            onMenuRequested: control.click(app)
          }
        }
        Repeater {
          // The newest is the first.
          model: Lingering { id: extras; current: Array.from(Appearance.items).reverse() }
          Extra {
            required property string modelData
            name: modelData
            here: extras.has(modelData)
            onHereChanged: if (!here && control.item === item) control.close()
            onGone: extras.drop(modelData)
            shows: control.item !== null && control.item === item
            onClicked: item => control.click(item)
          }
        }
        BluetoothItem { id: bluetooth; active: control.item === bluetooth; onLeftClicked: control.click(bluetooth) }
        VolumeItem { id: volume; active: control.item === volume; onLeftClicked: control.click(volume) }
        NetworkItem { id: network; active: control.item === network; onLeftClicked: control.click(network) }
        BatteryItem { id: battery; active: control.item === battery; onLeftClicked: control.click(battery) }
      }
    }
  }

  SystemClock {
    id: clock
    precision: time.ticking ? SystemClock.Seconds : SystemClock.Minutes
  }

  DragGhost { monitor: root.screen.name }

  Popups {
    id: popups
    // On the monitor in use, and next to an open panel. They come from behind the bar.
    visible: Hyprland.focusedMonitor?.name === root.screen.name
    z: -1
    x: parent.width - width - Metrics.screenMargin - (root.edge === "right" ? look.reach + (control.open ? panel.width : 0) : 0)
    y: Metrics.screenMargin + (root.edge === "top" ? look.reach + (control.open ? panel.height : 0) : 0)
    Behavior on x { Ease { duration: Motion.flow } }
    Behavior on y { Ease { duration: Motion.flow } }
  }

  Center {
    id: center
    open: control.center
    z: -1
    fromLeft: root.edge === "left"
    beside: look.vertical ? look.reach : 0
    y: Metrics.screenMargin + (root.edge === "top" ? look.reach : 0)
    height: parent.height - Metrics.screenMargin * 2 - (look.vertical ? 0 : look.reach)
    onOpenChanged: {
      Notifications.centerOpen = open
      if (!open) panel.forceActiveFocus()
    }
    onCloseRequested: control.close()
    Component.onDestruction: if (open) Notifications.centerOpen = false   // monitor unplugged
  }

  Panel {
    id: panel
    focus: true
    edge: root.edge
    reach: look.reach
    barItem: lastItem
    itemAt: {
      let at = lastItem?.centerX ?? 0
      for (let around = lastItem?.parent; around && around !== strip; around = around.parent) at += around.x
      return at
    }
    name: control.open
    onCloseRequested: control.close()
    onKeepOpenChanged: if (keepOpen) control.pinned = true
    Keys.onEscapePressed: control.close()

    // Kept while closing, so the panel goes back to where it came from.
    property BarItem lastItem: null
    Connections {
      target: control
      function onItemChanged() { if (control.item) panel.lastItem = control.item }
    }
  }
}
