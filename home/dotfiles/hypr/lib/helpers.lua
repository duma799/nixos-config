local M = {}

M.home = os.getenv("HOME")
M.config = M.home .. "/.config/hypr"
M.scripts = M.config .. "/scripts/"

-- Other keys for a shortcut, chosen in the settings: "SUPER + I<tab>SUPER + code:31",
-- or "none" to turn it off.
local own_keys = {}
local file = io.open(M.config .. "/own/shortcuts")
if file then
  for line in file:lines() do
    local keys, own = line:match("^([^\t]+)\t(.+)$")
    if keys then own_keys[keys] = own end
  end
  file:close()
end

-- All shortcuts, for the bar to show: section, keys here, keys in use, text
local listed, section = {}, ""
function M.section(name) section = name end
function M.list(keys, text, used)
  listed[#listed + 1] = table.concat({ section, keys, used or "fixed", text or "" }, "\t")
end
function M.write_list()
  local list = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-shortcuts", "w")
  if not list then return end
  list:write(table.concat(listed, "\n"), "\n")
  list:close()
end

-- Rebinding a key replaces its previous action. Strings run as commands. Shortcuts
-- with a text are shown by Super+/ and can be changed in the settings.
function M.bind(keys, action, text, opts)
  if type(text) == "table" then text, opts = nil, text end
  local used = text and own_keys[keys] or keys
  M.list(keys, text, used)
  if used == "none" then return end
  pcall(hl.unbind, used)
  if type(action) == "string" then
    action = hl.dsp.exec_cmd(action)
  end
  hl.bind(used, action, opts or {})
end

local DIRECTIONS = {
  { arrow = "LEFT", vim = "H", dir = "l", step = "r-1", x = -50, y = 0 },
  { arrow = "DOWN", vim = "J", dir = "d", x = 0, y = 50 },
  { arrow = "UP", vim = "K", dir = "u", x = 0, y = -50 },
  { arrow = "RIGHT", vim = "L", dir = "r", step = "r+1", x = 50, y = 0 },
}

-- Binds the arrow keys and HJKL. Directions without an action are skipped.
function M.bind_directions(mods, action_for, text)
  if text then M.list(mods .. " + arrows", text) end
  for _, direction in ipairs(DIRECTIONS) do
    local action = action_for(direction)
    if action then
      M.bind(mods .. " + " .. direction.arrow, action)
      M.bind(mods .. " + " .. direction.vim, action)
    end
  end
end

function M.app(command)
  return "uwsm app -- " .. command
end

function M.tui(command)
  return M.app("kitty --class TUI.float -e " .. command)
end

function M.shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end

return M
