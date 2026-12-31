pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What this computer is and runs, looked up once
Singleton {
  id: root
  property string model: ""
  property string system: ""
  property string version: ""
  property string kernel: ""
  property string hyprland: ""
  property string processor: ""
  property real memory: 0         // in kB, as below
  property real disk: 0
  property real diskUsed: 0
  function size(kilobytes) { return kilobytes >= 1048576 ? Math.round(kilobytes / 1048576) + " GB" : Math.round(kilobytes / 1024) + " MB" }

  Process {
    running: true
    command: ["bash", "-c", `
      . /etc/os-release
      echo "system=$NAME"; echo "version=\${VERSION:-$VERSION_ID}"; echo "kernel=$(uname -r)"
      echo "model=$(tr -d '\\0' < /proc/device-tree/model 2>/dev/null || cat /sys/class/dmi/id/product_name)"
      echo "processor=$(lscpu | sed -n 's/^Model name: *//p' | sort -u | paste -sd ' ') ($(nproc) cores)"
      echo "hyprland=$(hyprctl version -j | jq -r .version)"
      echo "memory=$(sed -n 's/^MemTotal: *\\([0-9]*\\).*/\\1/p' /proc/meminfo)"
      df -k --output=size,used / | tail -n 1 | while read -r size used; do echo "disk=$size"; echo "diskUsed=$used"; done`]
    stdout: SplitParser {
      onRead: line => {
        const name = line.slice(0, line.indexOf("="))
        const value = line.slice(line.indexOf("=") + 1)
        if (root.hasOwnProperty(name)) root[name] = ["memory", "disk", "diskUsed"].includes(name) ? Number(value) : value
      }
    }
  }
}
