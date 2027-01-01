import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.controls
import qs.services

// Slides in from the left, and stays while working in other windows.
PanelWindow {
  id: root
  readonly property bool open: Assistant.open
  readonly property Chat chat: Assistant.chat
  readonly property string edge: Appearance.edgeOn(Appearance.keyOf(screen))
  readonly property int reach: Appearance.gapOf(Appearance.barOn(Appearance.keyOf(screen))) + Metrics.barHeight

  property real shown: open ? 1 : 0
  Behavior on shown {
    id: sliding
    NumberAnimation {
      duration: sliding.targetValue ? Motion.controlOpen : Motion.controlClose
      easing.type: Easing.BezierSpline
      easing.bezierCurve: sliding.targetValue ? Motion.openCurve : Motion.closeCurve
    }
  }
  onOpenChanged: {
    grab.active = open
    if (!open) return
    screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    field.forceActiveFocus()
    list.positionViewAtEnd()
  }

  visible: open || shown > 0
  anchors { top: true; bottom: true; left: true }
  margins {
    left: edge === "left" ? reach : 0
    top: edge === "top" ? reach : 0
    bottom: edge === "bottom" ? reach : 0
  }
  implicitWidth: Metrics.assistantWidth + Metrics.screenMargin * 3   // room for the swing past its place
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region { item: root.open ? card : null }
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "qs-assistant"
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
  // Only to have the keyboard at first. A click elsewhere takes it away again.
  HyprlandFocusGrab { id: grab; windows: [root] }

  Rectangle {
    id: card
    x: (width + Metrics.screenMargin) * root.shown - width
    y: Metrics.screenMargin
    width: Metrics.assistantWidth
    height: parent.height - Metrics.screenMargin * 2
    radius: Metrics.panelRadius
    color: Theme.bar
    border.color: Theme.outline
    focus: true
    Keys.onEscapePressed: Assistant.open = false

    ColumnLayout {
      anchors { fill: parent; margins: Metrics.panelPadding }
      spacing: 10

      RowLayout {
        Layout.fillWidth: true
        spacing: 6
        Segments { names: Assistant.chats.map(chat => chat.label); current: Assistant.index; onChosen: index => Assistant.choose(index) }
        IconButton { visible: root.chat.messages.count > 0; glyph: "󰐕"; size: 17; onClicked: { root.chat.clear(); field.forceActiveFocus() } }
        IconButton { glyph: "󰅖"; size: 16; onClicked: Assistant.open = false }
      }

      Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        ListView {
          id: list
          anchors.fill: parent
          clip: true
          spacing: 14
          boundsBehavior: Flickable.StopAtBounds
          model: root.chat.messages
          cacheBuffer: 4000
          // Follows the answer, unless one has scrolled up to read
          property bool following: true
          onContentHeightChanged: if (following) Qt.callLater(positionViewAtEnd)
          onContentYChanged: if (scrolling.rolling.running || scrolling.lifted.running || flicking) following = atYEnd
          onCountChanged: following = true
          onModelChanged: { following = true; Qt.callLater(positionViewAtEnd) }
          Scroll { id: scrolling; view: list }
          delegate: Message {
            required property int index
            width: ListView.view.width
            writing: root.chat.busy && index === ListView.view.count - 1
            onSignIn: root.chat.signIn()
          }
        }
        Column {
          anchors.centerIn: parent
          width: parent.width - 60
          visible: root.chat.messages.count === 0
          spacing: 6
          Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: `Ask ${root.chat.label}`
            color: Theme.fg
            font { family: Theme.font; pixelSize: 18; weight: Theme.strong }
          }
          Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: "Through your own subscription. It can search the web, but not see your files."
            color: Theme.fgDim
            font { family: Theme.font; pixelSize: 12; weight: Theme.regular }
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        implicitHeight: Math.min(field.implicitHeight, 150) + 22
        radius: 16
        color: Theme.highest
        border.color: field.activeFocus ? Theme.primary : Theme.outline
        Flickable {
          id: typed
          anchors { fill: parent; leftMargin: 14; rightMargin: 46; topMargin: 11; bottomMargin: 11 }
          contentHeight: field.height
          clip: true
          boundsBehavior: Flickable.StopAtBounds
          TextEdit {
            id: field
            width: typed.width
            wrapMode: TextEdit.Wrap
            color: Theme.fg
            selectionColor: Theme.primary
            selectedTextColor: Theme.inkOnPrimary
            font { family: Theme.font; pixelSize: 14; weight: Theme.regular }
            onCursorRectangleChanged: typed.contentY = Math.max(cursorRectangle.y + cursorRectangle.height - typed.height, Math.min(typed.contentY, cursorRectangle.y))
            function send() { if (root.chat.busy || !text.trim()) return; root.chat.ask(text); clear() }
            Keys.onPressed: event => {
              if (![Qt.Key_Return, Qt.Key_Enter].includes(event.key) || event.modifiers & Qt.ShiftModifier) return
              event.accepted = true
              send()
            }
            Text { visible: !field.text; text: `Message ${root.chat.label}`; color: Theme.fgDim; opacity: 0.6; font: field.font }
          }
        }
        IconButton {
          anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
          implicitWidth: 30; implicitHeight: 30
          glyph: root.chat.busy ? "󰓛" : "󰒊"
          size: 17
          color: root.chat.busy || field.text.trim() ? Theme.primary : Theme.fgDim
          onClicked: root.chat.busy ? root.chat.stop() : field.send()
        }
      }
    }
  }
}
