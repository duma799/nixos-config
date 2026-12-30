local helpers = require("lib.helpers")
local settings = require("settings.monitors")

local M = {}

local BUILTIN = settings.builtin
local MAIN = settings.workspaces.main
local SECOND = settings.workspaces.builtin
local WAYBAR_FILE = helpers.home .. "/.config/waybar/workspaces.jsonc"

hl.config({ xwayland = { force_zero_scaling = true } })
for _, output in ipairs(settings.outputs) do
  hl.monitor(output)
end

local function contains(range, id)
  return id ~= nil and id >= range.first and id <= range.last
end

-- `gone` is a monitor that is being unplugged but may still be listed.
function M.external_monitor(gone)
  for _, monitor in ipairs(hl.get_monitors()) do
    if monitor.name ~= BUILTIN and monitor.name ~= gone then
      return monitor.name
    end
  end
end

local function waybar_entry(monitor, range)
  local ids = {}
  for id = range.first, range.last do
    ids[#ids + 1] = id
  end
  return string.format('"%s": [%s]', monitor, table.concat(ids, ", "))
end

local WAYBAR_TEMPLATE = [[
{
  "hyprland/workspaces": {
    "format": "",
    "on-click": "activate",
    "on-scroll-up": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'",
    "on-scroll-down": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'",
    "all-outputs": false,
    "persistent-workspaces": { %s }
  }
}
]]

local waybar_state

local function update_waybar(external)
  local state = external or "solo"
  if state == waybar_state then return end
  waybar_state = state

  local entries = { waybar_entry(external or BUILTIN, MAIN) }
  if external then
    entries[2] = waybar_entry(BUILTIN, SECOND)
  end

  local file = io.open(WAYBAR_FILE .. ".tmp", "w")
  if not file then return end
  file:write(string.format(WAYBAR_TEMPLATE, table.concat(entries, ", ")))
  file:close()
  os.rename(WAYBAR_FILE .. ".tmp", WAYBAR_FILE)
  hl.exec_cmd("pkill -USR2 -f '^(/[^ ]*/)?waybar( |$)'")
end

local function shows(monitor_name, range)
  local monitor = hl.get_monitor(monitor_name)
  local workspace = monitor and monitor.active_workspace
  return workspace and contains(range, workspace.id)
end

local function set_workspace_rules(external)
  for id = MAIN.first, MAIN.last do
    local first = id == MAIN.first
    hl.workspace_rule({
      workspace = tostring(id),
      monitor = external or BUILTIN,
      default = first,
      persistent = first,
    })
  end
  if not external then return end
  for id = SECOND.first, SECOND.last do
    hl.workspace_rule({ workspace = tostring(id), monitor = BUILTIN, default = id == SECOND.first })
  end
end

local function move_workspaces(external)
  for _, workspace in ipairs(hl.get_workspaces()) do
    local target
    if contains(MAIN, workspace.id) then
      target = external
    elseif contains(SECOND, workspace.id) then
      target = BUILTIN
    end
    if target and not workspace.special and workspace.monitor and workspace.monitor.name ~= target then
      hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(workspace.id), monitor = target }))
    end
  end
end

local function arrange(gone, focus_external)
  local external = M.external_monitor(gone)
  set_workspace_rules(external)

  if external then
    move_workspaces(external)

    local focused = hl.get_active_monitor()
    if not shows(BUILTIN, SECOND) then
      hl.dispatch(hl.dsp.focus({ workspace = tostring(SECOND.first) }))
    end
    if not shows(external, MAIN) then
      hl.dispatch(hl.dsp.focus({ workspace = tostring(MAIN.first) }))
    end
    if focus_external then
      hl.dispatch(hl.dsp.focus({ monitor = external }))
    elseif focused then
      hl.dispatch(hl.dsp.focus({ monitor = focused.name }))
    end
  end

  update_waybar(external)
end

local function arrange_soon(gone, focus_external)
  hl.timer(function() arrange(gone, focus_external) end, { timeout = 300, type = "oneshot" })
end

hl.on("monitor.added", function() arrange_soon(nil, true) end)
hl.on("monitor.removed", function(monitor) arrange_soon(monitor and monitor.name) end)
hl.on("config.reloaded", function() arrange_soon() end)
hl.on("hyprland.start", function()
  arrange_soon(nil, true)
  -- Once more when Waybar is up, so it reads the final workspace list.
  hl.timer(function()
    waybar_state = nil
    arrange()
  end, { timeout = 4000, type = "oneshot" })
end)

return M
