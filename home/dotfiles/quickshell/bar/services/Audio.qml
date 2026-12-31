pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire

// The default speaker and microphone, shared by the bar item and the panel.
Singleton {
  id: root

  readonly property PwNode sink: Pipewire.defaultAudioSink
  readonly property PwNode source: Pipewire.defaultAudioSource
  readonly property real volume: sink?.audio?.volume ?? 0
  readonly property bool muted: sink?.audio?.muted ?? false

  function nameOf(node) { return node ? node.description || node.nickname || node.name : "" }
  function percent(node) { return node?.audio ? Math.round(node.audio.volume * 100) + "%" : "" }

  function setVolume(node, value) {
    if (!node?.audio) return
    node.audio.muted = false
    node.audio.volume = Math.max(0, Math.min(1, value))
  }
  function toggleMute(node) {
    if (node?.audio) node.audio.muted = !node.audio.muted
  }

  PwObjectTracker { objects: [root.sink, root.source].filter(n => n) }
}
