local helper = {}


local function move_window(window, special_workspace)
  if window.workspace.name ~= hl.get_active_workspace().name then
    hl.dispatch(hl.dsp.window.move({
      window = window,
      workspace = hl.get_active_workspace(),
    }))
  else
    hl.dispatch(hl.dsp.window.move({
      window = window,
      workspace = special_workspace,
      follow = false,
    }))
  end
end

helper.toggle_app = function(class, command)
  return function()
    local special_workspace = "special:" .. class
    local windows = hl.get_windows({class = class})
    if next(windows) == nil then
      hl.exec_cmd(command)
    else
      move_window(windows[1], special_workspace)
    end
  end
end

helper.cycle_layout = function(layouts)
  return function()
    local ws = hl.get_active_workspace()
    if not ws then return end

    local current = ws.tiled_layout
    local index = 1

    for i, layout in ipairs(layouts) do
        if layout == current then
            index = i % #layouts + 1
            break
        end
    end

    hl.workspace_rule({
        workspace = tostring(ws.id),
        layout = layouts[index],
    })
  end
end


return helper
