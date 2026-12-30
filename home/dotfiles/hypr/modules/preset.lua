-- The active look, picked with scripts/preset. Falls back to minimal.

local config = require("lib.helpers").config

local file = io.open(config .. "/preset")
local name = file and file:read("*l") or ""
if file then file:close() end
name = name:gsub("%s", "")

if name == "" or not pcall(dofile, config .. "/presets/" .. name .. ".lua") then
  pcall(dofile, config .. "/presets/minimal.lua")
end
