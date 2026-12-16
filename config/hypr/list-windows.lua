local class = "dev.noctalia.luciole"
local command = "luciole"
local special_workspace = "special:" .. class

local workspace = hl.get_active_workspace()
local windows = hl.get_windows({class = class})
local window

local function move_window(w)
  if window.workspace.name ~= workspace.name then
    hl.dispatch(hl.dsp.window.move({
      window = w,
      workspace = hl.get_active_workspace(),
    }))
  else
    hl.dispatch(hl.dsp.window.move({
      window = w,
      workspace = special_workspace,
    }))
  end
end

