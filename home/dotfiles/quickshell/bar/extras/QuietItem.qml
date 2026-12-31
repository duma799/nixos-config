import qs.config
import qs.services

GlyphItem {
  glyph: Notifications.quiet ? "󰂛" : "󰂚"
  tint: Notifications.quiet ? Theme.primary : Theme.fg
  onLeftClicked: Notifications.quiet = !Notifications.quiet
}
