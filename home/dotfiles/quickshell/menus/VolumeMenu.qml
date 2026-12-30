import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 2

  readonly property var all: Pipewire.nodes.values
  function cls(n) { return n.properties["media.class"] ?? "" }

  readonly property var sinks: all.filter(n => cls(n) === "Audio/Sink")
  readonly property var sources: all.filter(n => cls(n) === "Audio/Source")
  readonly property var apps: all.filter(n => cls(n) === "Stream/Output/Audio" && n.properties["application.name"])
  readonly property var sink: Pipewire.defaultAudioSink

  PwObjectTracker { objects: root.all }

  function nameOf(n) { return n.description || n.nickname || n.name }
  function isBt(n) { return (n.name ?? "").startsWith("bluez") }
  function volGlyph(n) {
    if (!n?.audio || n.audio.muted) return "󰝟"
    const v = n.audio.volume
    return v < 0.01 ? "󰕿" : v < 0.5 ? "󰖀" : "󰕾"
  }

  Header { title: "Sound"; trailing: root.sink?.audio ? Math.round(root.sink.audio.volume * 100) + "%" : "" }

  Slider {
    value: root.sink?.audio?.volume ?? 0
    muted: root.sink?.audio?.muted ?? false
    glyph: root.volGlyph(root.sink)
    onMoved: (v) => { if (root.sink?.audio) { root.sink.audio.muted = false; root.sink.audio.volume = v } }
    onGlyphClicked: if (root.sink?.audio) root.sink.audio.muted = !root.sink.audio.muted
  }

  SectionLabel { text: "Output" }
  Repeater {
    model: root.sinks
    ListItem {
      required property var modelData
      glyph: root.isBt(modelData) ? "󰋋" : "󰓃"
      label: root.nameOf(modelData)
      active: modelData === Pipewire.defaultAudioSink
      checkmark: active
      onClicked: Pipewire.preferredDefaultAudioSink = modelData
    }
  }

  SectionLabel { text: "Input"; visible: root.sources.length > 0 }
  Repeater {
    model: root.sources
    ListItem {
      required property var modelData
      glyph: root.isBt(modelData) ? "󰋎" : "󰍬"
      label: root.nameOf(modelData)
      active: modelData === Pipewire.defaultAudioSource
      checkmark: active
      onClicked: Pipewire.preferredDefaultAudioSource = modelData
    }
  }

  SectionLabel { text: "Apps"; visible: root.apps.length > 0 }
  Repeater {
    model: root.apps
    ColumnLayout {
      required property var modelData
      Layout.fillWidth: true
      Layout.leftMargin: 6
      Layout.rightMargin: 6
      Layout.bottomMargin: 6
      spacing: 4
      Text {
        text: modelData.properties["application.name"]
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: 12
        elide: Text.ElideRight
        Layout.fillWidth: true
      }
      Slider {
        barHeight: 20
        value: modelData.audio?.volume ?? 0
        muted: modelData.audio?.muted ?? false
        glyph: root.volGlyph(modelData)
        onMoved: (v) => { if (modelData.audio) { modelData.audio.muted = false; modelData.audio.volume = v } }
        onGlyphClicked: if (modelData.audio) modelData.audio.muted = !modelData.audio.muted
      }
    }
  }

  Separator {}
  FooterButton {
    text: "Sound Settings…"
    onClicked: { Quickshell.execDetached(["uwsm", "app", "--", "pavucontrol"]); root.closeRequested() }
  }
}
