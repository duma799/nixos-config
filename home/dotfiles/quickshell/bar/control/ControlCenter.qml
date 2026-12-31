import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.controls
import qs.services

// The control center on one monitor. It slides in from the left edge of the
// screen, as the notification center does from the right, or from a bar on the
// side. Below the switches is a second card for how everything looks.
PanelWindow {
  id: root
  required property var bar            // the window with the logo that opens it
  required property string monitor     // not from `screen`, which is set anew while opening
  readonly property bool open: Controls.openOn !== "" && Controls.openOn === monitor

  readonly property var look: bar.look
  readonly property bool fromRight: look.edge === "right"

  property real shown: open ? 1 : 0
  Behavior on shown {
    id: sliding
    NumberAnimation {
      duration: sliding.targetValue ? Motion.controlOpen : Motion.controlClose
      easing.type: Easing.BezierSpline
      easing.bezierCurve: sliding.targetValue ? Motion.openCurve : Motion.closeCurve
    }
  }

  visible: open || shown > 0
  anchors { top: true; bottom: true; left: !fromRight; right: fromRight }
  margins { left: look.edge === "left" ? look.reach : 0; right: fromRight ? look.reach : 0 }
  implicitWidth: Metrics.controlWidth + Metrics.screenMargin * 3   // room for the swing past its place
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region { item: root.open ? cards : null }
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "qs-control"
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

  // The bar is part of it, or a click on the logo would close and open it again.
  HyprlandFocusGrab {
    windows: [root, root.bar]
    active: root.open
    onCleared: if (root.open) Controls.close()
  }
  onOpenChanged: if (open) cards.forceActiveFocus()
  onVisibleChanged: if (!visible) looks.unfolded = ""

  // As tall as what is in it
  component Card: Rectangle {
    default property alias content: column.data
    width: parent.width
    height: column.implicitHeight + Metrics.panelPadding * 2
    radius: Metrics.panelRadius
    color: Theme.bar
    border.color: Theme.outline
    MouseArea { anchors.fill: parent }
    ColumnLayout {
      id: column
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: Metrics.panelPadding }
      spacing: 12
    }
  }

  FocusScope {
    id: cards
    focus: true
    // It leaves and comes back together with a bar that goes to another edge.
    readonly property real way: (width + Metrics.screenMargin) * root.shown * (1 - root.look.elsewhere)
    readonly property int besideBar: root.look.vertical ? 0 : root.look.reach
    x: root.fromRight ? root.width - way : way - width
    y: root.look.edge === "bottom" ? root.height - besideBar - Metrics.panelGap - height : Metrics.screenMargin + besideBar
    width: Metrics.controlWidth
    height: Math.min(root.height - besideBar - Metrics.screenMargin * 2, list.height)
    Keys.onEscapePressed: Controls.close()

    Flickable {
      id: scrolled
      anchors.fill: parent
      contentHeight: list.height
      interactive: contentHeight > height
      clip: interactive
      boundsBehavior: Flickable.StopAtBounds
      Scroll { view: scrolled }
      // A section that unfolds below the screen comes into view.
      onContentHeightChanged: {
        const section = looks.section
        if (!section || section.unfolded === 1 || !interactive) return
        const top = section.mapToItem(list, 0, 0).y
        const wanted = Math.min(top - Metrics.panelPadding, top + section.height + Metrics.panelPadding - height)
        contentY = Math.max(contentY, Math.min(contentHeight - height, wanted))
      }

      Column {
        id: list
        width: parent.width
        spacing: Metrics.panelGap

        Card {
          Session { Layout.fillWidth: true }
          Toggles { Layout.fillWidth: true }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            Slider {
              visible: Brightness.device !== ""
              barHeight: 30
              glyph: "󰃠"
              value: Brightness.value
              onMoved: v => Brightness.set(v)
            }
            Slider {
              barHeight: 30
              glyph: Audio.muted ? "󰝟" : Audio.volume < 0.5 ? "󰖀" : "󰕾"
              value: Audio.volume
              muted: Audio.muted
              onMoved: v => Audio.setVolume(Audio.sink, v)
              onGlyphClicked: Audio.toggleMute(Audio.sink)
            }
          }

          Media {}

          RowLayout {
            Layout.fillWidth: true
            spacing: 4
            ActionButton { glyph: "󰸉"; label: "Wallpaper"; onClicked: Controls.script("pick-wallpaper") }
            ActionButton { glyph: "󰹑"; label: "Screenshot"; onClicked: Controls.script("screenshot", "region") }
            ActionButton {
              glyph: Controls.recording ? "󰓛" : "󰑊"
              label: Controls.recording ? "Stop" : "Record"
              color: Controls.recording ? Theme.error : Theme.primary
              onClicked: Controls.script("screenrecord")
            }
            ActionButton { glyph: "󰈊"; label: "Pick Color"; onClicked: Controls.run(["uwsm", "app", "--", "hyprpicker", "-a"]) }
          }
        }
        Card { Looks { id: looks; display: root.look.display; Layout.fillWidth: true } }
      }
    }
  }
}
