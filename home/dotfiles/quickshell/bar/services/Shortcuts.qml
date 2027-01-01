pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The shortcuts of Hyprland. hypr/lib/helpers.lua writes the list when it reads
// its config, and takes the keys that were changed here from own/shortcuts.
Singleton {
  id: root
  property var all: []        // { section, id: keys in the config, keys: in use, text, fixed }

  // { name, rows: [{ text, binds }] }, where one row may have several keys
  readonly property var sections: {
    const found = []
    for (const bind of all) {
      if (!bind.text) continue
      let section = found.find(other => other.name === bind.section)
      if (!section) found.push(section = { name: bind.section, rows: [] })
      const row = section.rows.find(other => other.text === bind.text)
      if (row) row.binds.push(bind)
      else section.rows.push({ text: bind.text, binds: [bind] })
    }
    return found
  }
  function matching(text) {
    const words = text.toLowerCase().split(/\s+/).filter(word => word)
    if (!words.length) return sections
    const fits = (section, row) => {
      const all = [section.name, row.text, ...row.binds.map(bind => labels(bind.keys).join(" "))].join(" ").toLowerCase()
      return words.every(word => all.includes(word))
    }
    return sections.map(section => ({ name: section.name, rows: section.rows.filter(row => fits(section, row)) })).filter(section => section.rows.length)
  }

  // Keys are positions, as they were on an American keyboard.
  readonly property var codes: {
    const names = { 9: "Esc", 22: "Backspace", 23: "Tab", 36: "Enter", 49: "`", 51: "\\", 65: "Space", 94: "<", 107: "Print", 110: "Home", 111: "Up", 112: "Page Up", 113: "Left", 114: "Right", 115: "End", 116: "Down", 117: "Page Down", 118: "Insert", 119: "Delete", 121: "Mute", 122: "Volume down", 123: "Volume up", 124: "Power", 128: "F3", 169: "Eject", 171: "Next", 172: "Play", 173: "Previous", 196: "fn", 197: "F6", 198: "Mute microphone", 201: "Copilot", 209: "Pause", 232: "Brightness down", 233: "Brightness up", 237: "Keyboard light down", 238: "Keyboard light up" }
    for (const [first, row] of [[10, "1234567890-="], [24, "QWERTYUIOP[]"], [38, "ASDFGHJKL;'"], [52, "ZXCVBNM,./"]])
      Array.from(row).forEach((key, i) => names[first + i] = key)
    for (let i = 0; i < 10; i++) names[67 + i] = "F" + (i + 1)
    names[95] = "F11"; names[96] = "F12"
    return names
  }
  // The names in the config have to say the same as the codes above, see canonical.
  readonly property var words: ({ SUPER: Machine.model.includes("Mac") ? "Cmd" : "Super", SHIFT: "Shift", CTRL: "Ctrl", ALT: "Alt", RETURN: "Enter", ESCAPE: "Esc", BACKSPACE: "Backspace", SPACE: "Space", TAB: "Tab", LEFT: "Left", RIGHT: "Right", UP: "Up", DOWN: "Down", DELETE: "Delete", PRINT: "Print", COMMA: ",", BRACKETLEFT: "[", BRACKETRIGHT: "]", ARROWS: "Arrows",
    XF86LAUNCHA: "F3", XF86POWEROFF: "Power", XF86EJECT: "Eject", XF86AUDIOMUTE: "Mute", XF86AUDIOMICMUTE: "Mute microphone", XF86AUDIOLOWERVOLUME: "Volume down", XF86AUDIORAISEVOLUME: "Volume up",
    XF86AUDIOPLAY: "Play", XF86AUDIOPAUSE: "Pause", XF86AUDIONEXT: "Next", XF86AUDIOPREV: "Previous", XF86MONBRIGHTNESSDOWN: "Brightness down", XF86MONBRIGHTNESSUP: "Brightness up",
    XF86KBDBRIGHTNESSDOWN: "Keyboard light down", XF86KBDBRIGHTNESSUP: "Keyboard light up" })
  function parts(keys) { return keys.split(" + ") }
  function labels(keys) {
    return keys === "none" ? [] : parts(keys).map(key => words[key.toUpperCase()] ?? codes[key.match(/^code:(\d+)$/)?.[1]] ?? key)
  }
  // The same for the same keys, however they are written
  function canonical(keys) { return labels(keys).map(key => key.toLowerCase()).sort().join("+") }
  function owner(keys, except) { return all.find(bind => !bind.fixed && bind.id !== except && bind.keys !== "none" && canonical(bind.keys) === canonical(keys)) ?? null }

  // Empty for those in the config, "none" for no keys at all
  function setKeys(id, keys) {
    const lines = all.filter(bind => !bind.fixed && bind.text).map(bind => [bind.id, bind.id === id ? keys || id : bind.keys]).filter(([id, keys]) => id !== keys)
    saving.command = ["sh", "-c", 'mkdir -p "$HOME/.config/hypr/own" && printf "%s" "$1" > "$HOME/.config/hypr/own/shortcuts" && hyprctl reload', "sh", lines.map(line => line.join("\t") + "\n").join("")]
    saving.running = true
  }
  Process { id: saving }

  // While it waits for new keys, Hyprland passes all of them on.
  function listen(on) { Hyprland.dispatch(`hl.dsp.submap("${on ? "listen" : "reset"}")`) }

  FileView {
    path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/hypr-shortcuts"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.all = text().split("\n").filter(line => line).map(line => {
      const [section, id, keys, text] = line.split("\t")
      return { section, id, keys: keys === "fixed" ? id : keys, text, fixed: keys === "fixed" }
    })
  }
}
