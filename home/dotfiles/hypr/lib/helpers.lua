local M = {}

M.home = os.getenv("HOME")
M.config = M.home .. "/.config/hypr"
M.scripts = M.config .. "/scripts/"

-- Rebinding a key replaces its previous action. Strings run as commands.
function M.bind(keys, action, opts)
  pcall(hl.unbind, keys)
  if type(action) == "string" then
    action = hl.dsp.exec_cmd(action)
  end
  hl.bind(keys, action, opts or {})
end

local DIRECTIONS = {
  { arrow = "LEFT", vim = "H", dir = "l", step = "r-1", x = -50, y = 0 },
  { arrow = "DOWN", vim = "J", dir = "d", x = 0, y = 50 },
  { arrow = "UP", vim = "K", dir = "u", x = 0, y = -50 },
  { arrow = "RIGHT", vim = "L", dir = "r", step = "r+1", x = 50, y = 0 },
}

-- Binds the arrow keys and HJKL. Directions without an action are skipped.
function M.bind_directions(mods, action_for)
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
