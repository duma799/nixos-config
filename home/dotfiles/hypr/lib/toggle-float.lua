-- Lifts the focused window out of the layout, as a small 16:9 window in the middle
-- that stays on all workspaces, or puts it back.

local WIDTH = 0.5   -- of the monitor

return function()
  local window = hl.get_active_window()
  if not window then return end

  local lifted = not window.floating
  hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
  if not lifted then return end
  hl.dispatch(hl.dsp.window.pin())

  local monitor = window.monitor or hl.get_active_monitor()
  local width = math.floor(monitor.width / monitor.scale * WIDTH)
  hl.dispatch(hl.dsp.window.resize({ x = width, y = width * 9 // 16 }))
  hl.dispatch(hl.dsp.window.center())
end
