import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

// The look of the windows
ColumnLayout {
  id: root
  spacing: 6

  Segments {
    names: Appearance.looks.map(Appearance.title)
    notes: ({ Minimal: "*no animations" })
    current: Appearance.looks.indexOf(Appearance.look)
    onChosen: index => Appearance.setLook(Appearance.looks[index])
  }
}
