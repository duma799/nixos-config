import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

// The colors and the font of everything
ColumnLayout {
  id: root
  spacing: 6

  Segments {
    readonly property list<string> modes: ["dark", "light", "auto"]
    names: ["Dark", "Light", "Auto"]
    notes: Appearance.auto ? { Auto: `${Appearance.mode} until ${Appearance.time(Daylight.next)}` } : ({})
    current: modes.indexOf(Appearance.auto ? "auto" : Appearance.mode)
    onChosen: index => Appearance.setMode(modes[index])
  }
  Segments {
    names: ["Soft", "Vivid", "Mono"]
    current: Appearance.styles.indexOf(Appearance.colors)
    onChosen: index => Appearance.setColors(Appearance.styles[index])
  }
  // Where the colors come from: the wallpaper, or one of the fixed ones. Mono has
  // no colors, there it is how black or white it is.
  Item {
    id: palette
    property real gray: Appearance.colors === "mono" ? 1 : 0
    Behavior on gray { Ease { duration: Motion.flow } }
    Layout.fillWidth: true
    Layout.topMargin: 2
    implicitHeight: 28

    ShadeSlider {
      anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
      height: implicitHeight
      opacity: palette.gray
      visible: opacity > 0
      enabled: palette.gray === 1
      value: Appearance.shade / 100
      onMoved: v => Appearance.setShade(Math.round(v * 100))
    }
    Swatches {
      anchors.fill: parent
      opacity: 1 - palette.gray
      visible: opacity > 0
      enabled: palette.gray === 0
      glyph: "󰸉"
      current: Appearance.accent
      onChosen: color => Appearance.set("accent", color)
    }
  }

  SectionLabel { text: "Font" }
  Segments {
    names: Appearance.fonts
    faces: Appearance.fonts
    current: Appearance.fonts.indexOf(Appearance.font)
    onChosen: index => Appearance.set("font", Appearance.fonts[index])
  }
  RowLayout {
    Layout.fillWidth: true
    spacing: 6
    Segments {
      Layout.preferredWidth: 1
      visible: Appearance.ownFont !== ""
      names: [Appearance.ownFont]
      faces: [Theme.addedFont]
      notes: ({ [Appearance.ownFont]: "yours" })
      current: Appearance.font === Appearance.ownFont ? 0 : -1
      onChosen: Appearance.set("font", Appearance.ownFont)
    }
    Segments {
      Layout.preferredWidth: 1
      names: ["Add your font"]
      notes: ({ "Add your font": "*" + Fonts.kinds.join(", ") })
      onChosen: Fonts.choose()
    }
  }
}
