import QtQuick
import Quickshell
import Quickshell.Services.Polkit

// Answers polkit, which apps ask for admin rights. Only one program can do that
// in a session, so while another one does, this tries again now and then.
Scope {
  id: root
  AuthPrompt { flow: agent.item?.flow ?? null }

  LazyLoader {
    id: agent
    active: true
    component: PolkitAgent {}
  }
  Timer {
    running: !(agent.item?.isRegistered ?? false)
    interval: 60000
    repeat: true
    onTriggered: { agent.active = false; agent.active = true }
  }
}
