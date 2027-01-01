import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.controls
import qs.services

// The screenshot that was just taken, in the corner for a moment: to keep it,
// draw on it or copy the text in it. hypr/scripts/screenshot has copied it already.
PanelWindow {
  id: root
  property string file: ""
  property string said: ""        // what a button did
  property bool open: false
  readonly property bool kept: file.startsWith(folder)
  readonly property string folder: Quickshell.env("HOME") + "/Pictures/Screenshots/"

  property real shown: open ? 1 : 0
  Behavior on shown { Ease { duration: root.open ? Motion.osdOpen : Motion.osdClose } }
  Timer { interval: 7000; running: root.open && !area.hovered && !reading.running; onTriggered: root.open = false }

  IpcHandler {
    target: "screenshots"
    function taken(file: string): void {
      root.screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
      root.file = file
      root.said = "Copied"
      root.open = true
    }
    // At once, or it would be in the next one
    function hide(): void { root.open = false }
  }

  function keep() {
    const kept = folder + file.split("/").pop()
    moving.command = ["sh", "-c", 'mkdir -p "$(dirname "$2")" && mv "$1" "$2"', "sh", file, kept]
    moving.running = true
    file = kept
    said = "Saved"
  }
  Process { id: moving }
  function draw() {
    open = false
    if (!kept) keep()
    Quickshell.execDetached(["uwsm", "app", "--", "satty", "--filename", file, "--output-filename", file, "--copy-command", "wl-copy", "--early-exit"])
  }
  Process {
    id: reading
    command: ["tesseract", root.file, "-", "-l", "eng+rus", "--psm", "3"]
    stdout: StdioCollector {
      onStreamFinished: {
        const found = text.trim()
        root.said = found ? "Text copied" : "No text in it"
        if (found) Clipboard.copyText(found)
      }
    }
  }

  visible: open || shown > 0
  anchors { bottom: true; right: true }
  margins { bottom: Appearance.roomBelow(screen) }
  implicitWidth: card.width + Metrics.screenMargin * 2
  implicitHeight: card.height + Metrics.screenMargin * 2
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region { item: root.open ? card : null }
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "qs-shot"

  Rectangle {
    id: card
    x: Metrics.screenMargin + (1 - root.shown) * (width + Metrics.screenMargin)
    y: Metrics.screenMargin
    width: 304
    height: picture.height + tools.height + 34
    radius: 20
    color: Theme.bar
    border.color: Theme.outline
    HoverHandler { id: area }

    ClippingRectangle {
      id: picture
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
      height: Math.max(60, Math.min(190, image.implicitHeight * width / Math.max(1, image.implicitWidth)))
      radius: 12
      color: Theme.highest
      Image {
        id: image
        anchors.fill: parent
        source: root.file ? "file://" + root.file : ""
        sourceSize.width: 560
        fillMode: Image.PreserveAspectFit
        cache: false
      }
      MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.draw() }
    }
    Row {
      id: tools
      anchors { left: parent.left; leftMargin: 12; bottom: parent.bottom; bottomMargin: 10 }
      spacing: 2
      component Tool: IconButton { implicitWidth: 32; implicitHeight: 32; size: 17 }
      Tool { glyph: "󰏫"; onClicked: root.draw() }
      Tool { glyph: "󱄽"; onClicked: { root.said = "Reading…"; reading.running = true } }
      Tool { visible: !root.kept; glyph: "󰆓"; onClicked: root.keep() }
      Tool { visible: root.kept; glyph: "󰉋"; onClicked: { root.open = false; Quickshell.execDetached(["uwsm", "app", "--", "nautilus", "--select", root.file]) } }
      Tool { visible: root.kept; glyph: "󰩺"; onClicked: { root.open = false; Quickshell.execDetached(["rm", "--", root.file]) } }
    }
    Text {
      anchors { right: closing.left; rightMargin: 6; verticalCenter: tools.verticalCenter }
      text: root.said
      color: Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 12
    }
    IconButton {
      id: closing
      anchors { right: parent.right; rightMargin: 12; verticalCenter: tools.verticalCenter }
      implicitWidth: 28; implicitHeight: 28
      glyph: "󰅖"
      onClicked: root.open = false
    }
  }
}
