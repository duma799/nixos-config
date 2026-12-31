import QtQuick
import qs.config

// Apps that change places. It also completes an appearance that was cut short
// by typing on.
Transition {
  Spring { properties: "x,y" }
  Ease { properties: "scale,opacity"; to: 1; duration: Motion.control }
}
