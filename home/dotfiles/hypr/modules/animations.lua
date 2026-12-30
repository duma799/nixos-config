-- A child such as windowsIn ignores its parent (windows) once it is set itself.

local function curve(name, x1, y1, x2, y2)
  hl.curve(name, { type = "bezier", points = { { x1, y1 }, { x2, y2 } } })
end

local function animate(leaf, speed, bezier, style)
  hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = bezier, style = style })
end

curve("standard", 0.2, 0, 0, 1)
curve("decelerate", 0.05, 0.7, 0.1, 1)
curve("zoomIn", 0.18, 0.65, 0.28, 1)
curve("zoomOut", 0.4, 0, 0.8, 0.6)

animate("global", 8, "default")

animate("windowsIn", 2.6, "zoomIn", "popin 80%")
animate("windowsOut", 1.8, "zoomOut", "popin 80%")
animate("windowsMove", 3, "standard")

animate("layersIn", 2.6, "zoomIn", "popin 80%")
animate("layersOut", 1.8, "zoomOut", "popin 80%")

animate("workspaces", 3, "standard", "slide")
animate("specialWorkspace", 3, "decelerate", "slidefadevert 15%")

animate("border", 3, "standard")
animate("fade", 3, "standard")
animate("fadeIn", 2.6, "zoomIn")
animate("fadeOut", 1.8, "zoomOut")
animate("fadeSwitch", 3, "standard")
animate("fadeDim", 3, "standard")
animate("fadeLayersIn", 2.6, "zoomIn")
animate("fadeLayersOut", 1.8, "zoomOut")

hl.animation({ leaf = "monitorAdded", enabled = false })
