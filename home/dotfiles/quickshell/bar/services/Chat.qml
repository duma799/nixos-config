import QtQuick
import Quickshell
import Quickshell.Io

// The conversation with one assistant, see hypr/scripts/assistant
Scope {
  id: root
  required property string name
  required property string label
  readonly property ListModel messages: ListModel {}    // { mine, text, failed }
  readonly property alias busy: asking.running
  property string session: ""                           // continues where it was
  readonly property string script: Quickshell.env("HOME") + "/.config/hypr/scripts/assistant"

  function ask(question) {
    if (busy || !question.trim()) return
    messages.append({ mine: true, text: question.trim(), failed: false })
    messages.append({ mine: false, text: "", failed: false })
    asking.question = question.trim()
    asking.stdinEnabled = true
    asking.running = true
  }
  function stop() { asking.running = false }
  function clear() { stop(); messages.clear(); session = "" }
  function signIn() { Quickshell.execDetached(["uwsm", "app", "--", "kitty", script, "login", name]) }

  function add(text) {
    const last = messages.count - 1
    if (last >= 0) messages.setProperty(last, "text", messages.get(last).text + text)
  }
  Process {
    id: asking
    property string question
    command: [root.script, "ask", root.name, root.session]
    onStarted: { write(question); stdinEnabled = false }
    stdout: SplitParser {
      onRead: line => {
        const said = JSON.parse(line)
        const last = root.messages.count - 1
        if (last < 0) return
        if (said.session) root.session = said.session
        if (said.part && root.messages.get(last).text) root.add("\n\n")
        if (said.text) root.add(said.text)
        if (said.error !== undefined && !root.messages.get(last).failed) {
          root.messages.setProperty(last, "failed", true)
          root.add(said.error || (root.messages.get(last).text ? "" : `${root.label} did not answer. Is it signed in?`))
        }
      }
    }
    onExited: {
      const last = root.messages.count - 1
      if (last >= 0 && !root.messages.get(last).mine && !root.messages.get(last).text) root.messages.remove(last)
    }
  }
}
