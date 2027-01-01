import QtQuick
import qs.config
import qs.controls
import qs.services

// One question or answer
Item {
  id: root
  required property bool mine
  required property string text
  required property bool failed
  property bool writing: false       // more of it is to come
  signal signIn()

  // An answer in its paragraphs and pieces of code: { code, text }
  readonly property var blocks: {
    if (mine) return [{ code: false, text }]
    const found = []
    text.split(/^```.*$/m).forEach((part, i) => {
      if (i % 2) { found.push({ code: true, text: part.replace(/^\n|\n$/g, "") }); return }
      for (const paragraph of part.split(/\n\s*\n/)) if (paragraph.trim()) found.push({ code: false, text: paragraph.replace(/^\n+|\s+$/g, "") })
    })
    return found
  }
  // Neither pictures nor HTML from the outside: they would be loaded unasked.
  function plain(text) {
    return text.split(/(`[^`\n]*`)/).map((part, i) => i % 2 ? part : part
      .replace(/!\[/g, "[").replace(/</g, "&lt;")
      .replace(/\[([^\]\n]+)\]\((https?:[^\s)"]+)[^)\n]*\)/g, `<a href="$2" style="color: ${Theme.primary}">$1</a>`)).join("")
  }

  implicitHeight: bubble.height + (tools.visible ? tools.height + 4 : 0)

  Rectangle {
    id: bubble
    x: root.mine ? parent.width - width : 0
    width: root.mine ? Math.min(parent.width * 0.86, measure.implicitWidth + 25) : parent.width
    height: root.writing && !root.text ? 30 : column.height + (root.mine ? 16 : 0)
    radius: 14
    color: root.mine ? Theme.highest : "transparent"
    Text { id: measure; visible: false; text: root.mine ? root.text : ""; textFormat: Text.PlainText; font { family: Theme.font; pixelSize: 14; weight: Theme.regular } }

    Column {
      id: column
      anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: root.mine ? 12 : 4 }
      spacing: 10
      Repeater {
        model: root.blocks.length
        Rectangle {
          id: block
          required property int index
          readonly property var part: root.blocks[index] ?? { code: false, text: "" }
          readonly property int room: part.code ? 10 : 0
          width: column.width
          height: body.height + room * 2
          radius: 10
          color: part.code ? Theme.highest : "transparent"
          TextEdit {
            id: body
            x: block.room; y: block.room
            width: parent.width - block.room * 2
            text: root.mine || block.part.code ? block.part.text : root.plain(block.part.text)
            textFormat: root.mine || block.part.code ? TextEdit.PlainText : TextEdit.MarkdownText
            readOnly: true
            selectByMouse: true
            wrapMode: TextEdit.Wrap
            color: root.failed ? Theme.error : Theme.fg
            selectionColor: Theme.primary
            selectedTextColor: Theme.inkOnPrimary
            font.family: block.part.code ? "monospace" : Theme.font
            font.weight: Theme.regular
            font.pixelSize: block.part.code ? 12 : 14
            onLinkActivated: link => { if (/^https?:/.test(link)) Qt.openUrlExternally(link) }
            HoverHandler { cursorShape: body.hoveredLink ? Qt.PointingHandCursor : Qt.IBeamCursor }
          }
          CopyButton { anchors { right: parent.right; top: parent.top; margins: 5 } visible: block.part.code; content: block.part.text }
        }
      }
    }
    Row {
      anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
      visible: root.writing && !root.text
      spacing: 5
      Repeater {
        model: 3
        Rectangle {
          id: dot
          required property int index
          width: 7; height: 7; radius: 4
          color: Theme.primary
          SequentialAnimation on opacity {
            running: root.writing && !root.text
            loops: Animation.Infinite
            PauseAnimation { duration: dot.index * 140 }
            Ease { from: 0.25; to: 1; duration: 320 }
            Ease { from: 1; to: 0.25; duration: 320 }
            PauseAnimation { duration: (2 - dot.index) * 140 }
          }
        }
      }
    }
  }
  component CopyButton: IconButton {
    id: copy
    required property string content
    property bool done: false
    glyph: done ? "󰄬" : "󰆏"
    color: Theme.fgDim
    onClicked: { Clipboard.copyText(content); done = true; copied.restart() }
    Timer { id: copied; interval: 1200; onTriggered: copy.done = false }
  }
  Row {
    id: tools
    anchors { left: parent.left; bottom: parent.bottom }
    visible: !root.mine && !root.writing
    CopyButton { visible: !root.failed; content: root.text }
    PillButton { visible: root.failed; text: "Sign in…"; onClicked: root.signIn() }
  }
}
