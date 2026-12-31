LoadItem {
  glyph: "󰍛"
  path: "/proc/meminfo"
  read: text => {
    const size = name => Number(text.match(new RegExp(`^${name}:\\s+(\\d+)`, "m"))?.[1])
    return 1 - size("MemAvailable") / size("MemTotal")
  }
}
