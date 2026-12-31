local hardware = require("settings.hardware")

local input = { resolve_binds_by_sym = false, touchpad = hardware.touchpad }
for _, group in ipairs({ hardware.keyboard, hardware.pointer }) do
  for option, value in pairs(group) do
    input[option] = value
  end
end
hl.config({ input = input })

for _, device in ipairs(hardware.devices) do
  hl.device(device)
end

local function workspace_swipe(direction, workspace)
  hl.gesture({
    fingers = 4,
    direction = direction,
    action = function() hl.dispatch(hl.dsp.focus({ workspace = workspace })) end,
  })
end
workspace_swipe("left", "r-1")
workspace_swipe("right", "r+1")

-- Four fingers down show all windows, and up leave them again.
for direction, action in pairs({ down = "toggle", up = "close" }) do
  hl.gesture({
    fingers = 4,
    direction = direction,
    action = function() hl.exec_cmd("qs -c bar ipc call overview " .. action) end,
  })
end
