pragma Singleton
import Quickshell

Singleton {
  // Bar
  readonly property int barHeight: 35
  readonly property int barRadius: 13
  readonly property int endWidth: 27       // of the slanted end of a piece, up to its content
  readonly property int bubbleGap: 8
  readonly property int notchWidth: 230    // of the camera housing, with some room

  // Workspaces
  readonly property int workspaceHeight: 22
  readonly property int workspaceRadius: 7
  readonly property int workspacePadding: 3
  readonly property int workspaceSpace: 5  // free on each side of a dot or pill
  readonly property int workspaceDot: 8    // one without windows, twice as long while active
  readonly property int appIcon: 14
  readonly property int appCell: 18        // one app icon and the space around it

  // Pinned apps
  readonly property int pinIcon: 18

  // Panel
  readonly property int panelWidth: 248
  readonly property int panelRadius: 16
  readonly property int panelPadding: 12
  readonly property int panelGap: 10       // between the bar and the panel
  readonly property int screenMargin: 10

  // Pop-ups and the notification center
  readonly property int notificationWidth: 340
  readonly property int controlWidth: 340   // the control center
  readonly property int assistantWidth: 420

  // App launcher
  readonly property int launcherColumns: 7
  readonly property int launcherRows: 4    // more can be scrolled to
  readonly property int launcherCell: 128
  readonly property int launcherIcon: 60
  readonly property int launcherRow: 46    // of a result that is not an app
  readonly property int launcherPadding: 18
  readonly property int launcherRadius: 28

  // Dialogs
  readonly property int dialogPadding: 24

  // Pill for the volume and brightness keys
  readonly property int osdWidth: 280
  readonly property int osdHeight: 48
  readonly property int osdMargin: 48      // below it

  // Wallpaper picker
  readonly property int wallpaperColumns: 5
  readonly property int wallpaperRows: 4
  readonly property int wallpaperCell: 200
  readonly property int wallpaperCellHeight: 128

  // Wider than the bar piece, so panels fit and drags have room.
  readonly property int windowWidth: 600
}
