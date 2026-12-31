pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The weather from open-meteo.com, which needs no account. It is told where the
// chosen city is, or the one that gives the time zone its name, and nothing else.
Singleton {
  id: root

  readonly property alias city: saved.city          // as it was typed, empty for that of the time zone
  readonly property alias place: saved.place        // its proper name
  readonly property alias latitude: saved.latitude
  readonly property alias longitude: saved.longitude
  readonly property bool asking: request !== null || retry.running
  readonly property bool located: place !== ""
  readonly property var now: saved.report.current ?? null
  readonly property var days: {
    const daily = saved.report.daily
    return daily ? daily.time.map((day, i) => ({
      date: new Date(day + "T12:00"), code: daily.weather_code[i],
      high: daily.temperature_2m_max[i], low: daily.temperature_2m_min[i],
    })) : []
  }
  property bool stuck: false       // no answer after several tries
  property string missing: ""      // a city that does not exist
  readonly property string problem: stuck ? "No connection to the weather service" : missing ? `No city called ${missing}` : ""

  function refresh() { if (Date.now() - saved.at > 10 * 60000) load() }
  function setCity(name) {
    missing = ""
    find(name || zoneCity, () => { saved.city = name })
  }

  // The codes of the World Meteorological Organization
  function describe(code) {
    return code === 0 ? "Clear" : code <= 2 ? "Partly cloudy" : code === 3 ? "Cloudy" : code <= 48 ? "Fog" : code <= 57 ? "Drizzle"
      : code <= 67 ? "Rain" : code <= 77 ? "Snow" : code <= 82 ? "Showers" : code <= 86 ? "Snow showers" : "Thunderstorm"
  }
  function glyph(code, day = true) {
    return code === 0 ? day ? "󰖙" : "󰖔" : code <= 2 ? day ? "󰖕" : "󰼱" : code === 3 ? "󰖐" : code <= 48 ? "󰖑"
      : code <= 67 ? "󰖗" : code <= 77 ? "󰖘" : code <= 82 ? "󰖖" : code <= 86 ? "󰖘" : "󰖓"
  }

  // One request at a time. Some connections to the service get stuck, while a
  // good one takes half a second. So it is asked a few times in a row, and then
  // less and less often.
  property var request: null
  property var wanted: null        // [address, what to do with the answer]
  property int tries: 0
  function get(url, done) { wanted = [url, done]; tries = 0; ask() }
  function ask() {
    retry.stop()
    drop()
    const mine = new XMLHttpRequest()
    const done = wanted[1]
    request = mine
    tries++
    patience.restart()
    mine.onreadystatechange = () => {
      if (mine.readyState !== XMLHttpRequest.DONE || root.request !== mine) return
      let answer = null
      try { if (mine.status === 200) answer = JSON.parse(mine.responseText) } catch (e) {}
      if (!answer) { root.fail(); return }
      root.drop()
      root.stuck = false
      done(answer)
    }
    mine.open("GET", wanted[0])
    mine.send()
  }
  function drop() {
    const old = request
    request = null
    patience.stop()
    old?.abort()
  }
  function fail() {
    drop()
    if (tries >= 5) stuck = true
    retry.interval = tries < 5 ? 300 : Math.min(20000 * (tries - 4), 10 * 60000)
    retry.restart()
  }
  Timer { id: patience; interval: 4000; onTriggered: root.fail() }
  Timer { id: retry; onTriggered: root.ask() }
  function find(name, found) {
    if (!name) return
    get("https://geocoding-api.open-meteo.com/v1/search?count=1&language=en&name=" + encodeURIComponent(name), answer => {
      const best = answer.results?.[0]
      if (!best) { missing = name; if (located) load(); return }
      found()
      saved.place = best.name
      saved.latitude = best.latitude
      saved.longitude = best.longitude
      saved.report = {}
      saved.at = 0
      file.writeAdapter()
      load()
    })
  }
  function load() {
    if (!located) { find(city || zoneCity, () => {}); return }
    get(`https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&timezone=auto&forecast_days=5`
      + "&current=temperature_2m,apparent_temperature,weather_code,is_day"
      + "&daily=weather_code,temperature_2m_max,temperature_2m_min", answer => {
      saved.report = { current: answer.current, daily: answer.daily }
      saved.at = Date.now()
      file.writeAdapter()
    })
  }
  Timer { interval: 30 * 60000; running: true; repeat: true; onTriggered: root.load() }

  // .../zoneinfo/Asia/Tokyo
  property string zoneCity: ""
  Process {
    running: true
    command: ["readlink", "/etc/localtime"]
    stdout: StdioCollector {
      onStreamFinished: {
        root.zoneCity = text.trim().split("/").pop().replace(/_/g, " ")
        root.refresh()
      }
    }
  }
  FileView {
    id: file
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/weather.json"
    blockLoading: true
    printErrors: false   // it does not exist before the first report
    JsonAdapter {
      id: saved
      property string city: ""
      property string place: ""
      property real latitude: 0
      property real longitude: 0
      property var report: ({})
      property real at: 0
    }
  }
}
