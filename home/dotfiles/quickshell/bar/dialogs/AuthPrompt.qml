import QtQuick
import qs.config
import qs.controls

// Asks for the password, or a finger on Touch ID, when an app wants to do
// something that needs admin rights. `flow` is one such request.
Dialog {
  id: root
  property var flow: null
  readonly property bool asked: flow !== null && !flow.isCompleted
  onAskedChanged: {
    if (asked) { message = flow.message; waiting = false; checking = false; field.clear(); show() }
    else { field.clear(); close() }
  }
  onDismissed: if (flow) flow.cancelAuthenticationRequest()

  property string message: ""       // stays while the card goes away
  // Touch ID comes first and the password is only taken after it, so one that
  // was typed before that has to wait.
  property bool waiting: false
  property bool checking: false
  function submit() {
    if (!flow || !field.text) return
    if (!flow.isResponseRequired) { waiting = true; return }
    waiting = false
    checking = true
    flow.submit(field.text)
  }
  Connections {
    target: root.flow
    function onIsResponseRequiredChanged() {
      if (!root.flow.isResponseRequired) return
      root.checking = false
      if (root.waiting) root.submit()
    }
    function onAuthenticationFailed() {
      root.checking = false
      root.waiting = false
      field.clear()
      root.refuse()
    }
  }

  Column {
    width: parent.width
    spacing: 12

    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      width: 60
      height: 60
      radius: 30
      color: Theme.highest
      Text {
        anchors.centerIn: parent
        text: root.flow?.isResponseRequired ? "󰌾" : "󰈷"
        color: Theme.primary
        font.family: Theme.iconFont
        font.pixelSize: 30
      }
    }
    Text {
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      text: "Password needed"
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.strong
      font.pixelSize: 17
    }
    Text {
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.Wrap
      maximumLineCount: 5
      elide: Text.ElideRight
      text: root.message
      textFormat: Text.PlainText
      color: Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 13
    }
    TextBox {
      id: field
      width: parent.width
      focus: true
      hint: "Password"
      secret: !(root.flow?.isResponseRequired && root.flow.responseVisible)
      onAccepted: root.submit()
    }
    Text {
      readonly property bool wrong: root.flow?.failed ?? false
      readonly property string said: root.flow?.supplementaryMessage ?? ""
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.Wrap
      text: root.checking ? "Checking…" : root.waiting ? "Waiting for Touch ID to finish…"
        : said || (wrong ? "That was not right, try again" : root.flow?.isResponseRequired ? "" : "Touch ID or password")
      textFormat: Text.PlainText
      color: !root.checking && !root.waiting && (wrong || root.flow?.supplementaryIsError) ? Theme.error : Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 12
    }
    Row {
      width: parent.width
      spacing: 10
      WideButton { width: (parent.width - 10) / 2; text: "Cancel"; onClicked: root.dismissed() }
      WideButton { width: (parent.width - 10) / 2; text: "Allow"; filled: true; enabled: field.text !== "" && !root.checking; onClicked: root.submit() }
    }
  }
}
