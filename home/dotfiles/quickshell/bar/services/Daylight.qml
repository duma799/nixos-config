pragma Singleton
import QtQuick
import Quickshell
import qs.config

// Turns the theme light at sunrise and dark at sunset while the theme is on
// Auto. The times are worked out here, so this also works without a network.
Singleton {
  id: root
  // Yesterday too, as the sun of a far city can set after midnight here
  readonly property var around: [-1, 0, 1, 2].map(days => times(new Date(clock.date.getTime() + days * 86400000)))
  readonly property bool day: around.some(sun => clock.date >= sun.rise && clock.date < sun.set)
  // When it changes next
  readonly property date next: around.map(sun => day ? sun.set : sun.rise).find(time => time > clock.date)

  function apply() { if (Appearance.auto) Appearance.followSun(day ? "light" : "dark") }
  onDayChanged: apply()
  Connections {
    target: Appearance
    function onAutoChanged() { root.apply() }
  }
  Component.onCompleted: apply()
  SystemClock { id: clock; precision: SystemClock.Minutes }

  // The sunrise equation, good to a minute or two. From 7 to 19 h where the
  // place is not known, or the sun does not rise or set at all.
  function times(date) {
    const at = hour => new Date(date.getFullYear(), date.getMonth(), date.getDate(), hour)
    const usual = { rise: at(7), set: at(19) }
    if (!Weather.located) return usual
    const epoch = 946728000000   // noon of the first day of 2000
    const sin = degrees => Math.sin(degrees * Math.PI / 180)
    const cos = degrees => Math.cos(degrees * Math.PI / 180)
    const day = Math.round((Date.UTC(date.getFullYear(), date.getMonth(), date.getDate(), 12) - epoch) / 86400000) - Weather.longitude / 360
    const anomaly = 357.5291 + 0.98560028 * day
    const along = anomaly + 1.9148 * sin(anomaly) + 0.02 * sin(2 * anomaly) + 282.9372
    const noon = day + 0.0053 * sin(anomaly) - 0.0069 * sin(2 * along)
    const tilt = sin(along) * sin(23.4397)
    const half = (sin(-0.833) - sin(Weather.latitude) * tilt) / (cos(Weather.latitude) * Math.sqrt(1 - tilt * tilt))
    if (Math.abs(half) > 1) return usual
    const angle = Math.acos(half) / (2 * Math.PI)
    return { rise: new Date(epoch + (noon - angle) * 86400000), set: new Date(epoch + (noon + angle) * 86400000) }
  }
}
