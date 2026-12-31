import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.config
import qs.controls
import qs.services

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 2

  readonly property var nodes: Pipewire.nodes.values
  readonly property var sinks: ofClass("Audio/Sink")
  readonly property var sources: ofClass("Audio/Source")
  readonly property var apps: ofClass("Stream/Output/Audio").filter(n => n.properties["application.name"])

  PwObjectTracker { objects: root.nodes }

  function ofClass(name) { return nodes.filter(n => n.properties["media.class"] === name) }
  function isBluetooth(node) { return (node.name ?? "").startsWith("bluez") }
  function speakerGlyph(node) {
    if (!node?.audio || node.audio.muted) return "󰝟"
    return node.audio.volume < 0.01 ? "󰕿" : node.audio.volume < 0.5 ? "󰖀" : "󰕾"
  }

  component Level: Slider {
    property PwNode node
    value: node?.audio?.volume ?? 0
    muted: node?.audio?.muted ?? false
    glyph: root.speakerGlyph(node)
    onMoved: v => Audio.setVolume(node, v)
    onGlyphClicked: Audio.toggleMute(node)
  }

  Header {
    title: "Sound"
    trailing: Audio.muted ? "Muted" : Audio.percent(Audio.sink)
  }
  Level { node: Audio.sink }

  // With a single device there is nothing to choose, so it is not listed.
  SectionLabel { text: "Output"; visible: root.sinks.length > 1 }
  Repeater {
    model: root.sinks.length > 1 ? root.sinks : []
    ListItem {
      required property var modelData
      glyph: root.isBluetooth(modelData) ? "󰋋" : "󰓃"
      label: Audio.nameOf(modelData)
      active: modelData === Audio.sink
      checkmark: active
      onClicked: Pipewire.preferredDefaultAudioSink = modelData
    }
  }

  SectionLabel { text: "Input"; visible: root.sources.length > 0 }
  Level {
    visible: !!Audio.source
    barHeight: 18
    node: Audio.source
    glyph: muted ? "󰍭" : "󰍬"
  }
  Repeater {
    model: root.sources.length > 1 ? root.sources : []
    ListItem {
      required property var modelData
      glyph: root.isBluetooth(modelData) ? "󰋎" : "󰍬"
      label: Audio.nameOf(modelData)
      active: modelData === Audio.source
      checkmark: active
      onClicked: Pipewire.preferredDefaultAudioSource = modelData
    }
  }

  SectionLabel { text: "Apps"; visible: root.apps.length > 0 }
  Repeater {
    model: root.apps
    ColumnLayout {
      id: app
      required property var modelData
      Layout.fillWidth: true
      Layout.leftMargin: 6
      Layout.rightMargin: 6
      Layout.bottomMargin: 6
      spacing: 4

      Text {
        text: app.modelData.properties["application.name"]
        color: Theme.fg
        font.family: Theme.font
        font.weight: Theme.regular
        font.pixelSize: 11
        elide: Text.ElideRight
        Layout.fillWidth: true
      }
      Level { barHeight: 18; node: app.modelData }
    }
  }

  Separator {}
  FooterButton {
    text: "Sound Settings…"
    onClicked: { Quickshell.execDetached(["uwsm", "app", "--", "pavucontrol"]); root.closeRequested() }
  }
}
