local rule = hl.window_rule

rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Invisible XWayland helper windows must not take focus.
rule({
  match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  no_focus = true,
})

-- Slight transparency
rule({
  match = { class = "(kitty|com.mitchellh.ghostty|foot|org\\.codeberg\\.dnkl\\.foot|TUI\\..*)" },
  tag = "+terminal",
})
rule({ match = { tag = "terminal" }, opacity = "0.985 0.96" })
rule({ match = { class = "org\\.gnome\\.Nautilus" }, opacity = "0.985 0.96" })

-- Dialogs and small tools
rule({
  match = { class = "(TUI.float|org.gnome.NautilusPreviewer|xdg-desktop-portal-gtk|hyprpolkitagent)" },
  tag = "+floating-window",
})
rule({
  match = {
    class = "org.gnome.Nautilus",
    title = "^(Open.*Files?|Open [Ff]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to (open|save).*|[Cc]hoose.*)",
  },
  tag = "+floating-window",
})
rule({ match = { class = "com.gabm.satty" }, float = true, center = true, size = { 1100, 750 } })
rule({ match = { class = "qs-settings" }, float = true, center = true, size = { 900, 640 } })
rule({ match = { tag = "floating-window" }, float = true, center = true, size = { 875, 600 } })

-- Picture-in-picture, top right
rule({ match = { title = "(Picture.?in.?[Pp]icture)" }, tag = "+pip" })
rule({
  match = { tag = "pip" },
  float = true,
  pin = true,
  size = { 600, 338 },
  keep_aspect_ratio = true,
  border_size = 0,
  move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" },
})

rule({ match = { class = "org.telegram.desktop" }, focus_on_activate = false })

-- Touchpad scroll speed
rule({ match = { class = "dev.zed.Zed" }, scroll_touchpad = 0.45 })
for _, terminal in ipairs({
  { class = "kitty", title = "kitty", speed = 0.75 },
  { class = "foot", title = "foot", speed = 0.75 },
  { class = "com.mitchellh.ghostty", title = "Ghostty", speed = 0.2 },
}) do
  rule({ match = { class = terminal.class }, scroll_touchpad = terminal.speed })
  rule({ match = { class = "(TUI\\..*)", initial_title = terminal.title }, scroll_touchpad = terminal.speed })
end

hl.layer_rule({ name = "quickshell", match = { namespace = "^qs-(bar|launcher|control|osd|shot|dialog|overview|assistant)$" }, no_anim = true })
