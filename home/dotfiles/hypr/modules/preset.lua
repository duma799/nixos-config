-- The active look, picked with scripts/preset. Falls back to minimal.

local config = require("lib.helpers").config

local file = io.open(config .. "/preset")
local name = file and file:read("*l") or ""
if file then file:close() end
name = name:gsub("%s", "")

if name == "" or not pcall(dofile, config .. "/presets/" .. name .. ".lua") then
  name = "minimal"
  pcall(dofile, config .. "/presets/minimal.lua")
end

-- What was changed for this look in the control center: "glass width 3".
local own = {}
local borders = io.open(config .. "/borders")
if borders then
  for line in borders:lines() do
    local look, key, value = line:match("^(%S+) (%S+) (%S+)$")
    if look == name then own[key] = tonumber(value) or value end
  end
  borders:close()
end

if own.width then hl.config({ general = { border_size = own.width } }) end
if own.corners then hl.config({ decoration = { rounding = own.corners } }) end
if own.gaps then hl.config({ general = { gaps_in = own.gaps // 2, gaps_out = own.gaps } }) end
if own.color then
  local color = "rgb(" .. own.color:gsub("#", "") .. ")"
  hl.config({ general = { col = { active_border = color } }, group = { col = { border_active = color } } })
end
