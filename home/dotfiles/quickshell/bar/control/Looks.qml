import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

// The shape of the bar, the colors of everything and the look of the windows, each
// folded away until it is needed.
ColumnLayout {
  id: root
  spacing: 6

  required property string display   // the one this is on
  property string unfolded: ""       // the title of the section that is
  readonly property Item section: children.find(part => part.open === true) ?? null

  component Fold: Section {
    open: root.unfolded === title
    onToggled: root.unfolded = open ? "" : title
  }

  SectionLabel { visible: Appearance.several; text: "Displays"; Layout.topMargin: 0 }
  Segments {
    visible: Appearance.several
    names: ["Same on all", "Each its own"]
    current: Appearance.separate ? 1 : 0
    onChosen: index => Appearance.setSeparate(index === 1, root.display)
  }

  Fold {
    glyph: "󱂩"
    title: Appearance.several && Appearance.separate ? "Bar on this display" : "Bar"
    status: `${Appearance.title(Appearance.barOn(root.display))}, ${Appearance.edgeOn(root.display)}`

    BarChoices { Layout.fillWidth: true; display: root.display }
  }

  Fold {
    glyph: "󰏘"
    title: "Theme"
    status: `${Appearance.auto ? "Auto" : Appearance.title(Appearance.mode)}, ${Appearance.colors}`

    ThemeChoices { Layout.fillWidth: true }
  }

  Fold {
    glyph: "󰄱"
    title: "Borders"
    status: Borders.width ? `${Borders.width} px` : "None"

    BorderChoices { Layout.fillWidth: true }
  }

  Fold {
    visible: Appearance.looks.length > 0
    glyph: "󰖲"
    title: "Windows"
    status: Appearance.title(Appearance.look)

    WindowChoices { Layout.fillWidth: true }
  }
}
