import QtQuick
import QtQuick.Layouts
import qs.services

Page {
  Component.onCompleted: DefaultApps.refresh()
  Card {
    title: "What opens"
    gap: 12
    Repeater {
      model: [
        { kind: "browser", title: "Web pages", glyph: "󰖟" },
        { kind: "mail", title: "Mail", glyph: "󰇮" },
        { kind: "files", title: "Folders", glyph: "󰉋" },
        { kind: "text", title: "Texts", glyph: "󰧭" },
        { kind: "pdf", title: "PDF", glyph: "󰈦" },
        { kind: "pictures", title: "Pictures", glyph: "󰋩" },
        { kind: "videos", title: "Videos", glyph: "󰈫" },
        { kind: "music", title: "Music", glyph: "󰝚" },
      ]
      Choice {
        required property var modelData
        readonly property var found: DefaultApps.all[modelData.kind] ?? { now: "", apps: [] }
        visible: found.apps.length > 0
        glyph: modelData.glyph
        title: modelData.title
        names: found.apps.map(id => DefaultApps.entry(id).name)
        current: found.apps.indexOf(found.now)
        other: "None"
        onChosen: index => DefaultApps.set(modelData.kind, found.apps[index])
      }
    }
  }
}
