//@ pragma Env QSG_DISTANCEFIELD_ANTIALIASING=gray
//@ pragma AppId qs-settings
//@ pragma Env QT_QPA_PLATFORMTHEME=xdgdesktopportal
import Quickshell
import qs.assistant
import qs.dialogs
import qs.launcher
import qs.osd
import qs.overview
import qs.services
import qs.settings

ShellRoot {
  Variants {
    model: Quickshell.screens
    BarWindow {
      required property var modelData
      screen: modelData
    }
  }
  Variants {
    model: Quickshell.screens
    BarSpace {
      required property var modelData
      screen: modelData
    }
  }
  Launcher {}
  WallpaperPicker {}
  ClipboardHistory {}
  Sidebar {}
  Osd {}
  Screenshot {}
  PowerMenu {}
  ShortcutHelp {}
  Auth {}
  Overviews {}
  SettingsWindow {}
  readonly property bool day: Daylight.day   // so it runs from the start
}
