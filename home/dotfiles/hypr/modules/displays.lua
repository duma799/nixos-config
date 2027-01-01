local helpers = require("lib.helpers")
local settings = require("settings.monitors")
local own = require("lib.own")("displays")

local M = {}

local BUILTIN = settings.builtin
local MAIN = settings.workspaces.main
local SECOND = settings.workspaces.builtin
local BAR_FILE = helpers.home .. "/.config/quickshell/bar/workspaces.json"

hl.config({ xwayland = { force_zero_scaling = true } })
local listed = {}
for _, output in ipairs(settings.outputs) do
  listed[output.output] = true
end
for key in pairs(own) do
  local name = key:match("^(.+):")
  if name and not listed[name] then
    listed[name] = true
    table.insert(settings.outputs, { output = name, mode = "preferred", position = "0x0", scale = "auto" })
  end
end
for _, output in ipairs(settings.outputs) do
  -- From the settings: "eDP-1:scale 1.6"
  for _, key in ipairs({ "mode", "position", "scale" }) do
    output[key] = own[output.output .. ":" .. key] or output[key]
  end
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

local function entry(monitor, range)
  local ids = {}
  for id = range.first, range.last do
    ids[#ids + 1] = id
  end
  return string.format('"%s": [%s]', monitor, table.concat(ids, ", "))
end

-- Tells the bar which workspaces to always show on which monitor.
local function update_bar(external)
  local entries = { entry(external or BUILTIN, MAIN) }
  if external then
    entries[2] = entry(BUILTIN, SECOND)
  end

  local file = io.open(BAR_FILE, "w")
  if not file then return end
  file:write("{ " .. table.concat(entries, ", ") .. " }\n")
  file:close()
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

  update_bar(external)
end

local function arrange_soon(gone, focus_external)
  hl.timer(function() arrange(gone, focus_external) end, { timeout = 300, type = "oneshot" })
end

hl.on("monitor.added", function() arrange_soon(nil, true) end)
hl.on("monitor.removed", function(monitor) arrange_soon(monitor and monitor.name) end)
hl.on("config.reloaded", function() arrange_soon() end)
hl.on("hyprland.start", function() arrange_soon(nil, true) end)

return M
