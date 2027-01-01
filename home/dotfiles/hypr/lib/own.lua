-- What was chosen in the settings: lines of "key value" in ~/.config/hypr/own/<name>
local helpers = require("lib.helpers")
local WORDS = { ["true"] = true, ["false"] = false }

return function(name)
  local own = {}
  local file = io.open(helpers.config .. "/own/" .. name)
  if not file then return own end
  for line in file:lines() do
    local key, value = line:match("^(%S+) (.*)$")
    if key then
      if WORDS[value] ~= nil then value = WORDS[value] else value = tonumber(value) or value end
      own[key] = value
    end
  end
  file:close()
  return own
end
