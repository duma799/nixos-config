pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// What the launcher finds besides apps: sums, open windows, pages of the settings
// and files. After a colon it finds emoji.
Singleton {
  id: root
  property string text: ""
  readonly property bool emoji: text.startsWith(":")
  readonly property var words: text.toLowerCase().split(/\s+/).filter(word => word)

  // { kind, glyph or icon, title, note, use }
  readonly property var results: emoji || !text.trim() ? [] : [...sum, ...windows, ...pages, ...files].slice(0, 5)

  function fits(...texts) { const all = texts.join(" ").toLowerCase(); return words.every(word => all.includes(word)) }

  readonly property var sum: answer && answerTo === text ? [{ kind: "sum", glyph: "󰃬", title: answer, note: "Enter copies it", use: () => Clipboard.copyText(answer) }] : []
  readonly property var windows: text.length < 2 ? [] : Hyprland.toplevels.values
    .filter(window => window.title && fits(window.title, Workspaces.classOf(window)))
    .slice(0, 3)
    .map(window => ({ kind: "window", icon: Apps.iconOfWindow(Workspaces.classOf(window)), title: window.title, note: `Open on workspace ${window.workspace?.name ?? ""}`, use: () => Workspaces.focusWindow(window) }))
  readonly property var pages: text.length < 2 ? [] : [...Settings.pages]
    .filter(page => fits("settings", page.label ?? page.name, page.words))
    .slice(0, 2)
    .map(page => ({ kind: "page", glyph: page.glyph, title: page.label ?? page.name, note: "Settings", use: () => Settings.show(page.name) }))
  readonly property var files: filesFor !== text ? [] : paths.map(path => {
    const folder = path.endsWith("/")
    const parts = path.replace(/\/$/, "").split("/")
    const name = parts.pop()
    return { kind: "file", glyph: folder ? "󰉋" : "󰈔", title: name, note: parts.join("/").replace(Quickshell.env("HOME"), "~"), use: () => Quickshell.execDetached(["uwsm", "app", "--", "xdg-open", path]) }
  })

  onTextChanged: { calculating.restart(); searching.restart() }

  // Only what looks like a sum: a number, and something to do with it
  property string answer: ""
  property string answerTo: ""
  readonly property bool sumLike: /\d/.test(text) && (/[-+*\/^%()!]/.test(text) || /\b(to|in|of)\b/i.test(text) || /\b(sqrt|sin|cos|tan|log|ln)\b/i.test(text)) && !/^[\d.,\s]+$/.test(text)
  Timer {
    id: calculating
    interval: 40
    onTriggered: {
      if (!root.sumLike) return
      const sum = root.text.replace(/%\s*of\b/gi, "% *").replace(/(\d)\s*([CF])\s+(to|in)\s+([CF])\b/gi, (all, digit, from, to, into) => `${digit} °${from.toUpperCase()} to °${into.toUpperCase()}`)
      if (calculator.running) { again = true; return }
      again = false
      calculator.about = root.text
      calculator.command = ["timeout", "2", "qalc", "-t", "-s", "update_exchange_rates 0", "--", sum]
      calculator.running = true
    }
    property bool again: false
  }
  Process {
    id: calculator
    property string about: ""
    property string said: ""
    stdout: StdioCollector { onStreamFinished: calculator.said = text.trim() }
    onExited: code => {
      if (code === 0 && said && !said.includes("\n") && !/^(error|warning)/i.test(said)) { root.answer = said; root.answerTo = about }
      if (calculating.again) calculating.restart()
    }
  }

  property var paths: []
  property string filesFor: ""
  Timer {
    id: searching
    interval: 130
    onTriggered: {
      if (root.emoji || root.text.trim().length < 3 || root.sumLike) return
      finder.running = false
      finder.about = root.text
      // The words in any order, in the name of the file
      const [first, ...others] = root.words
      finder.command = ["timeout", "3", "fd", "--ignore-case", "--fixed-strings", "--max-results", "3", ...others.map(word => "--and=" + word),
        "--exclude", "node_modules", "--exclude", "go/pkg", "--exclude", "target", "--absolute-path", "--", first, Quickshell.env("HOME")]
      finder.running = true
    }
  }
  Process {
    id: finder
    property string about: ""
    stdout: StdioCollector { onStreamFinished: { root.paths = text.split("\n").filter(path => path); root.filesFor = finder.about } }
  }

  // Emoji with their names and what else they are looked for by, from pkgs/emoji.nix
  property var allEmoji: []
  readonly property var foundEmoji: {
    if (!emoji) return []
    const words = text.slice(1).toLowerCase().split(/[\s_]+/).filter(word => word)
    if (!words.length) return allEmoji.slice(0, 400)
    const starts = entry => entry[1].startsWith(words[0]) ? 0 : 1
    return allEmoji.filter(entry => words.every(word => entry[1].includes(word) || entry[2].includes(word))).sort((a, b) => starts(a) - starts(b)).slice(0, 400)
  }
  FileView {
    path: root.emoji || loaded ? (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/emoji.json" : ""
    printErrors: false
    onLoaded: { root.allEmoji = JSON.parse(text()); root.loaded = true }
  }
  property bool loaded: false
}
