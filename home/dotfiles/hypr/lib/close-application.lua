-- Closes the focused window. If it was the app's last one, quits the app too
-- instead of leaving it in the background.

local helpers = require("lib.helpers")

local TERMINATE_SCOPE = helpers.config .. "/lib/terminate-app-scope.py"
local Q = "code:24"

local DISCORD = { vesktop = true, ["dev.vencord.vesktop"] = true, discord = true }
local TELEGRAM = { telegramdesktop = true, ["org.telegram.desktop"] = true }

local function app_class(window)
  local class = window.initial_class
  if not class or class == "" then
    class = window.class or ""
  end
  return class:lower()
end

local function is_desktop_shell(class)
  return class:match("^quickshell") or class:match("^org%.quickshell") or class:match("^hyprland")
end

-- A window of the bar, which has to go on running without it
local SETTINGS = "qs-settings"

-- Chromium keeps every web app in one process, so only the window is closed.
local function is_chromium(class)
  return class == "google-chrome" or class == "chromium" or class:match("^chrome%-")
end

local function has_other_window(window)
  for _, other in ipairs(hl.get_windows()) do
    if other.address ~= window.address and other.mapped and other.pid == window.pid then
      return true
    end
  end
  return false
end

local function press_ctrl_q(target)
  local function send(state)
    hl.dispatch(hl.dsp.send_key_state({ window = target, mods = "CTRL", key = Q, state = state }))
  end
  send("down")
  hl.timer(function() send("up") end, { timeout = 50, type = "oneshot" })
end

-- uwsm starts every app in its own systemd scope. The helper ends what is
-- left in it after the window has closed.
local function terminate_scope(window)
  local file = io.open("/proc/" .. window.pid .. "/cgroup", "r")
  if not file then return end
  local cgroup = file:read("*l")
  file:close()

  if cgroup and cgroup:match("^0::.-/app%.slice/app%-.+%.scope$") then
    hl.exec_cmd(table.concat({
      "python3",
      helpers.shell_quote(TERMINATE_SCOPE),
      helpers.shell_quote(cgroup:sub(4)),
      window.pid,
      helpers.shell_quote(window.address),
    }, " "))
  end
end

return function()
  local window = hl.get_active_window()
  if not window then return end

  local class = app_class(window)
  if is_desktop_shell(class) then return end

  local target = "address:" .. window.address
  local has_pid = window.pid and window.pid > 0

  if class == SETTINGS or is_chromium(class) or not has_pid or has_other_window(window) then
    hl.dispatch(hl.dsp.window.close({ window = target }))
  elseif DISCORD[class] then
    press_ctrl_q(target)
  else
    terminate_scope(window)
    if TELEGRAM[class] then
      hl.exec_cmd("Telegram -quit")
    else
      hl.dispatch(hl.dsp.window.close({ window = target }))
    end
  end
end
