pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// The sidebar to ask Claude, ChatGPT or Grok, through the subscription that
// their command line tools are signed in to.
Singleton {
  id: root
  property bool open: false
  readonly property list<Chat> chats: [
    Chat { name: "claude"; label: "Claude" },
    Chat { name: "chatgpt"; label: "ChatGPT" },
    Chat { name: "grok"; label: "Grok" }
  ]
  readonly property int index: Math.max(0, chats.findIndex(chat => chat.name === Appearance.assistant))
  readonly property Chat chat: chats[index]
  function choose(index) { Appearance.set("assistant", chats[index].name) }

  Connections { target: Controls; function onOpenOnChanged() { if (Controls.openOn) root.open = false } }
  IpcHandler {
    target: "assistant"
    function toggle(): void { root.open = !root.open }
    function ask(question: string): void { root.open = true; root.chat.ask(question) }
  }
}
