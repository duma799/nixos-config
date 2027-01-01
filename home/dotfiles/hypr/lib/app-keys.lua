-- Sends shortcuts to the focused window, translated for terminals.

local M = {}

-- Letters are sent by position so they work while a Russian layout is active.
local KEYCODES = {
  A = 38, B = 56, C = 54, D = 40, F = 41, G = 42, H = 43,
  K = 45, N = 57, O = 32, P = 33, Q = 24, R = 27, S = 39, T = 28,
  V = 55, W = 25, X = 53, Y = 29, Z = 52,
  minus = 20, equal = 21,
}

-- What Super+letter becomes in each terminal, sent with Ctrl+Shift.
-- Letters missing here do nothing.
local TERMINAL_KEYS = {
  kitty = { C = "C", F = "H", N = "N", T = "T", V = "V", W = "Q" },
  foot = { C = "C", F = "R", N = "N", T = "N", V = "V" },
  ["com.mitchellh.ghostty"] = { C = "C", F = "F", N = "N", T = "T", V = "V", W = "W" },
  ["org.kde.konsole"] = { C = "C", F = "F", N = "N", T = "T", V = "V", W = "W" },
}

local TAB_KEYS = {
  kitty = { back = { "CTRL SHIFT", "Left" }, forward = { "CTRL SHIFT", "Right" } },
  ["com.mitchellh.ghostty"] = { back = { "CTRL SHIFT", "Tab" }, forward = { "CTRL", "Tab" } },
}

local TERMINALS_WITHOUT_TABS = { foot = true, ["org.kde.konsole"] = true }

local function send(mods, key, release_after)
  local code = KEYCODES[key]
  if code then key = "code:" .. code end
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = release_after or 50, type = "oneshot" })
end

-- Of the focused window. The TUI windows are kitty too, see helpers.tui.
local function active_class()
  local window = hl.get_active_window()
  local class = window and (window.class or ""):lower() or ""
  if class:match("^tui%.") then return "kitty" end
  return class == "org.codeberg.dnkl.foot" and "foot" or class
end

function M.press(mods, key, release_after)
  return function() send(mods, key, release_after) end
end

function M.shortcut(mods, key)
  return function()
    local terminal = TERMINAL_KEYS[active_class()]
    if not terminal then
      send(mods, key)
    elseif mods == "CTRL" and terminal[key] then
      send("CTRL SHIFT", terminal[key])
    end
  end
end

function M.text_zoom(key)
  return function()
    send(active_class() == "kitty" and "CTRL SHIFT" or "CTRL", key)
  end
end

M.close_tab = M.shortcut("CTRL", "W")

-- Tabs in terminals, history everywhere else.
local function navigate(direction, arrow)
  local class = active_class()
  local tab = TAB_KEYS[class]
  if tab then
    send(tab[direction][1], tab[direction][2])
  elseif not TERMINALS_WITHOUT_TABS[class] then
    send("ALT", arrow)
  end
end

function M.back() navigate("back", "Left") end
function M.forward() navigate("forward", "Right") end

return M
