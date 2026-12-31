import QtQuick
import QtQuick.Layouts
import qs.config
import qs.control

Page {
  Component.onCompleted: Appearance.refresh()
  Card {
    title: "Look"
    WindowChoices { Layout.fillWidth: true }
  }
  Card {
    title: `Borders of ${Appearance.title(Appearance.look)}`
    BorderChoices { Layout.fillWidth: true }
  }
}
