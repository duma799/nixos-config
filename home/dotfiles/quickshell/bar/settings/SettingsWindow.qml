import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.controls
import qs.services

// The settings, in a window like that of an app. Each page is a file here. What the
// control center has too comes from control/, so both always show the same.
LazyLoader {
  active: Settings.open

  FloatingWindow {
    id: root
    title: "Settings"
    implicitWidth: 900
    implicitHeight: 640
    minimumSize: Qt.size(620, 400)
    color: Theme.bar
    onClosed: Settings.open = false
    onVisibleChanged: if (!visible) Settings.open = false

    readonly property var pages: [
      { name: "Appearance", glyph: "󰏘" },
      { name: "Bar", glyph: "󱂩" },
      { name: "Windows", glyph: "󰖲" },
      { name: "Time", label: "Time & Weather", glyph: "󰅐" },
      { name: "Notifications", glyph: "󰂚" },
      { name: "Displays", glyph: "󰍹" },
      { name: "Sound", glyph: "󰕾" },
      { name: "Network", glyph: "󰖩" },
      { name: "Bluetooth", glyph: "󰂯" },
      { name: "Power", glyph: "󰁹" },
      { name: "About", glyph: "󰋽" },
    ]
    readonly property var page: pages.find(page => page.name === Settings.page) ?? pages[0]
    function step(by) { Settings.page = pages[(pages.indexOf(page) + by + pages.length) % pages.length].name }

    FocusScope {
      anchors.fill: parent
      focus: true
      Keys.onEscapePressed: Settings.open = false
      Keys.onUpPressed: root.step(-1)
      Keys.onDownPressed: root.step(1)

      RowLayout {
        anchors { fill: parent; margins: 18 }
        spacing: 20

        ColumnLayout {
          Layout.preferredWidth: 210
          Layout.maximumWidth: 210
          Layout.fillHeight: true
          spacing: 14

          Profile { Layout.fillWidth: true }
          Separator { Layout.margins: 0 }
          Flickable {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: names.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Scroll { view: list }
            Column {
              id: names
              width: parent.width
              spacing: 3
              Repeater {
                model: root.pages
                PageName {
                  required property var modelData
                  width: names.width
                  glyph: modelData.glyph
                  label: modelData.label ?? modelData.name
                  current: root.page.name === modelData.name
                  onClicked: Settings.page = modelData.name
                }
              }
            }
          }
        }

        ColumnLayout {
          Layout.fillWidth: true
          Layout.fillHeight: true
          spacing: 12
          RowLayout {
            Layout.fillWidth: true
            Text {
              Layout.fillWidth: true
              Layout.leftMargin: 4
              text: root.page.label ?? root.page.name
              color: Theme.fg
              font.family: Theme.font
              font.weight: Theme.strong
              font.pixelSize: 20
            }
            IconButton { implicitWidth: 32; implicitHeight: 32; size: 17; glyph: "󰅖"; onClicked: Settings.open = false }
          }
          Flickable {
            id: view
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: loader.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Scroll { view: view }
            Loader {
              id: loader
              width: parent.width
              source: Qt.resolvedUrl(`${root.page.name}Page.qml`)
              onLoaded: { view.contentY = 0; arriving.restart() }
              Ease { id: arriving; target: loader; property: "opacity"; from: 0; to: 1; duration: Motion.swapIn }
            }
          }
        }
      }
    }
  }
}
