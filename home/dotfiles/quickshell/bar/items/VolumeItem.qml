import qs.services

BarItem {
  panel: "Volume"
  onRightClicked: Audio.toggleMute(Audio.sink)
  onScrolled: steps => {
    const audio = Audio.sink?.audio
    if (audio) audio.volume = Math.max(0, Math.min(1, audio.volume + steps * 0.05))
  }

  Icon {
    name: Audio.muted ? "volume-muted"
        : Audio.volume < 0.01 ? "volume-0"
        : Audio.volume < 0.5 ? "volume-1" : "volume-2"
  }
}
