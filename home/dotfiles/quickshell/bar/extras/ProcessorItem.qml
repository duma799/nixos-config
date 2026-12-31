LoadItem {
  property list<real> before: [0, 0]
  glyph: "󰻠"
  path: "/proc/stat"
  read: text => {
    // user, nice, system, idle, waiting for a disk, ...
    const times = text.slice(0, text.indexOf("\n")).split(/\s+/).slice(1, 9).map(Number)
    const all = times.reduce((sum, time) => sum + time, 0)
    const idle = times[3] + times[4]
    const share = all > before[0] ? 1 - (idle - before[1]) / (all - before[0]) : -1
    before = [all, idle]
    return share
  }
}
