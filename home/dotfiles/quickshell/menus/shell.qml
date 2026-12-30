import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
  id: root

  property string menu: ""
  property bool open: false
  property bool mapped: false
  property real clickX: 0
  property var target: Quickshell.screens[0]

  function screenAt(x, y) {
    return Quickshell.screens.find(s => x >= s.x && x < s.x + s.width && y >= s.y && y < s.y + s.height)
        ?? Quickshell.screens[0]
  }
  function toggle(name, x, y) {
    if (open && menu === name) { close(); return }
    target = screenAt(x, y)
    clickX = x
    menu = name
    mapped = true
    open = true
  }
  function close() { open = false }

  IpcHandler {
    target: "menus"
    function toggle(name: string, x: real, y: real): void { root.toggle(name, x, y) }
    function close(): void { root.close() }
  }

  PanelWindow {
    id: win
    visible: root.mapped
    screen: root.target
    color: "transparent"

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-menus"
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
      anchors.fill: parent
      onPressed: root.close()
    }

    Item {
      id: card
      focus: true
      Keys.onEscapePressed: root.close()

      readonly property int gap: 6
      width: Theme.width
      height: content.implicitHeight + Theme.pad * 2
      x: Math.max(8, Math.min(win.width - width - 8, root.clickX - (win.screen?.x ?? 0) - width / 2))
      y: root.open ? gap : gap - 10
      opacity: root.open ? 1 : 0
      scale: root.open ? 1 : 0.97
      transformOrigin: Item.Top

      Behavior on y { NumberAnimation { duration: root.open ? 400 : 240; easing.type: root.open ? Easing.OutQuint : Easing.InCubic } }
      Behavior on opacity { NumberAnimation { duration: root.open ? 320 : 220 } }
      Behavior on scale { NumberAnimation { duration: root.open ? 400 : 240; easing.type: Easing.OutQuint } }
      Behavior on x { enabled: root.open && card.opacity > 0.9; NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
      Behavior on height { enabled: card.opacity > 0.9; NumberAnimation { duration: 200; easing.type: Easing.OutQuint } }

      onOpacityChanged: if (opacity === 0 && !root.open) { root.mapped = false; root.menu = "" }

      RectangularShadow {
        anchors.fill: bg
        radius: bg.radius
        blur: 28
        spread: 0
        offset.y: 6
        color: Qt.rgba(0, 0, 0, 0.45)
      }

      Rectangle {
        id: bg
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bg
        border.width: 1
        border.color: Qt.alpha(Theme.fg, 0.08)
        clip: true

        MouseArea { anchors.fill: parent }

        Loader {
          id: content
          x: Theme.pad
          y: Theme.pad
          width: parent.width - Theme.pad * 2
          active: root.menu !== ""
          source: ({
            volume: "VolumeMenu.qml",
            bluetooth: "BluetoothMenu.qml",
            wifi: "WifiMenu.qml",
            battery: "BatteryMenu.qml",
          })[root.menu] ?? ""
          onLoaded: item.width = Qt.binding(() => content.width)

          Connections {
            target: content.item
            ignoreUnknownSignals: true
            function onCloseRequested() { root.close() }
          }
        }
      }
    }
  }
}
