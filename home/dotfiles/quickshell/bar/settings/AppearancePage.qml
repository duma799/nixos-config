import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.control
import qs.controls
import qs.services

Page {
  Component.onCompleted: Wallpapers.refresh()

  Card {
    title: "Colors and font"
    ThemeChoices { Layout.fillWidth: true }
  }
  Card {
    title: "Wallpaper"
    ClippingRectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: width * 0.42
      radius: 12
      color: Theme.highest
      Image {
        anchors.fill: parent
        source: Wallpapers.current ? Wallpapers.url(Wallpapers.current) : ""
        sourceSize.width: 1200
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
      }
    }
    SettingRow {
      title: Wallpapers.current ? Wallpapers.nameOf(Wallpapers.current) : "None"
      note: "The colors are taken from it, unless one is chosen above"
      PillButton { text: "Change…"; onClicked: Controls.script("pick-wallpaper") }
    }
  }
}
