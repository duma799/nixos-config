import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.controls
import qs.services

// What was copied before. Enter or a click pastes it into the window in use.
Sheet {
  id: root
  readonly property int padding: Metrics.launcherPadding
  readonly property int most: Metrics.launcherCell * Metrics.launcherRows

  fullWidth: 760
  pillHeight: field.height + padding * 2
  tallest: pillHeight + most + padding
  fullHeight: pillHeight + (list.count ? Math.min(most, list.contentHeight) + padding : empty.height + padding)

  onOpening: { field.clear(); Clipboard.refresh(); list.currentIndex = 0; list.positionViewAtBeginning() }
  function use(entry) {
    if (!entry) return
    open = false
    Clipboard.copy(entry)
    Clipboard.paste()
  }

  // qs -c bar ipc call clipboard toggle
  IpcHandler {
    target: "clipboard"
    function toggle(): void { root.toggle() }
  }

  Item {
    anchors { fill: parent; margins: root.padding; bottomMargin: root.pillHeight }
    clip: true
    opacity: root.phase(0.35, 0.8)

    ListView {
      id: list
      anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
      height: root.shownHeight - root.pillHeight - root.padding
      spacing: 4
      boundsBehavior: Flickable.StopAtBounds
      keyNavigationWraps: true
      highlightMoveDuration: Motion.control
      highlightMoveVelocity: -1
      highlightResizeDuration: 0
      cacheBuffer: 600
      Scroll { view: list }
      model: ScriptModel {
        objectProp: "id"
        values: Clipboard.search(field.text)
        onValuesChanged: list.currentIndex = Math.max(0, Math.min(list.currentIndex, values.length - 1))
      }
      highlight: Rectangle { radius: 14; color: Qt.alpha(Theme.primary, 0.28) }
      delegate: ClipboardItem {
        width: list.width
        onChosen: root.use(modelData)
      }
    }
    Text {
      id: empty
      anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
      visible: !list.count
      height: 40
      text: field.text ? "Nothing like that was copied" : "What you copy will be here"
      color: Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 13
    }
  }

  LauncherField {
    id: field
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: root.padding }
    hint: "Search what you copied"
    onTextChanged: list.currentIndex = 0
    onAccepted: root.use(list.currentItem?.modelData)
    onCancelled: root.open = false
    onUp: list.decrementCurrentIndex()
    onDown: list.incrementCurrentIndex()
    onPrevious: list.decrementCurrentIndex()
    onNext: list.incrementCurrentIndex()
    onOther: event => {
      const entry = list.currentItem?.modelData
      if (!entry) return
      if (event.key === Qt.Key_Delete && event.modifiers & Qt.ShiftModifier) Clipboard.remove(entry)
      else if (event.key === Qt.Key_S && event.modifiers & Qt.ControlModifier) Clipboard.pin(entry)
      else return
      event.accepted = true
    }
  }
}
