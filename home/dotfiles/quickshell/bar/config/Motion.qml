pragma Singleton
import Quickshell

// All durations (ms) and curves of the bar. A curve is a cubic Bézier, written
// like in CSS or Hyprland: two control points, then the end point 1, 1.
Singleton {
  // Opening: soft out of the item, then a long landing. The 1.12 lets the card
  // swell about 2% past its size before it settles; 1 would stop it exactly.
  readonly property int open: 400
  readonly property list<real> openCurve: [0.38, 0.60, 0.30, 1.12, 1, 1]

  // Closing: eases away and slips back into the item. Must stay within 0 and 1.
  readonly property int close: 240
  readonly property list<real> closeCurve: [0.35, 0, 0.45, 1, 1, 1]

  // Everything else that moves or fades, see Ease.qml
  readonly property list<real> softCurve: [0.25, 0.10, 0.20, 1, 1, 1]

  // Moving to another item, or following content that changes its height
  readonly property int flow: 320
  readonly property int swapOut: 80
  readonly property int swapIn: 180

  // How long the pointer may be away before the panel closes.
  readonly property int closeDelay: 100

  // How long it has to rest on a pinned app before its windows show
  readonly property int rest: 70
  // and how those come, go and move on to the next app
  readonly property int previewOpen: 170
  readonly property int previewClose: 110
  readonly property int previewMove: 140

  // The control center
  readonly property int controlOpen: 220
  readonly property int controlClose: 140

  readonly property int unfold: 220        // one of its sections

  // Dialogs and the window overview
  readonly property int dialogOpen: 260
  readonly property int dialogClose: 150
  readonly property int overviewOpen: 260
  readonly property int overviewClose: 180

  // The pill for the volume and brightness keys, and how long it stays
  readonly property int osdOpen: 300
  readonly property int osdClose: 200
  readonly property int osdStay: 1500

  // The bar changing its shape
  readonly property int barLeave: 180
  readonly property int barReturn: 420

  // App launcher. The curves go past 1, so things swing a little too far and back.
  readonly property int launcherOpen: 760
  readonly property int launcherClose: 340
  readonly property list<real> launcherCurve: [0.30, 0.75, 0.25, 1.06, 1, 1]
  readonly property list<real> iconCurve: [0.25, 1.05, 0.35, 1.12, 1, 1]
  readonly property int glide: 380         // selection and apps changing places

  // Things that come and go in the bar: apps, workspaces, tray icons
  readonly property int appear: 420
  readonly property int leave: 260

  // The mark of the active workspace. Its front arrives first, so it stretches.
  readonly property int markFront: 240
  readonly property int markBack: 440

  // Letters of the clock that change, one after the other from the right
  readonly property int roll: 420
  readonly property int rollStep: 45

  readonly property int recolor: 400       // another theme
  readonly property int hover: 220
  readonly property int press: 140
  readonly property int control: 180       // sliders, switches and list rows
}
