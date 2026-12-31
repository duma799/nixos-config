import QtQuick
import qs.config

Text {
  color: Theme.fg
  font.family: Theme.font
  font.weight: Theme.strong
  font.pixelSize: 14
  font.features: ({ tnum: 1 })   // digits of the same width, so the seconds do not shake
}
