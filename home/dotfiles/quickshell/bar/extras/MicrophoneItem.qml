import qs.config
import qs.services

// A click mutes it.
GlyphItem {
  readonly property bool muted: Audio.source?.audio?.muted ?? true
  glyph: muted ? "󰍭" : "󰍬"
  tint: muted ? Theme.fgDim : Theme.fg
  onLeftClicked: Audio.toggleMute(Audio.source)
  onScrolled: steps => {
    const audio = Audio.source?.audio
    if (audio) audio.volume = Math.max(0, Math.min(1, audio.volume + steps * 0.05))
  }
}
