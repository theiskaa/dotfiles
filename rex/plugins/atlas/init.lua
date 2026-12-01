-- Atlas's local terminal viewer. No shell strings, credentials or input APIs.
local M = {}

function M.setup(opts)
  assert(type(opts) == "table" and type(opts.bin) == "string", "Atlas: executable path required")

  -- Compare equal-half pane aspects against a 16:10 presentation target.
  -- The crossover is the target itself: below for narrower anchors, beside
  -- for wider ones. These are presentation pixels, never helper coordinates.
  local function direction(ctx)
    local size, err = rex.block.call("com.superlogical.terminal", "size", {
      session_id = ctx.session_id, block_id = ctx.block_id,
    })
    local function positive(value)
      return type(value) == "number" and value > 0 and value < math.huge
        and value == math.floor(value)
    end
    if err ~= nil or type(size) ~= "table" then return "vertical" end
    for _, key in ipairs({ "columns", "rows", "cell_width_px", "cell_height_px" }) do
      if not positive(size[key]) then return "vertical" end
    end
    -- A report owned by another attached client is not this invocation's size.
    if ctx.client_id == nil or size.owner ~= ctx.client_id then return "vertical" end
    local width = size.columns * size.cell_width_px
    local height = size.rows * size.cell_height_px
    if width == math.huge or height == math.huge then return "vertical" end
    return width / height > 1.6 and "horizontal" or "vertical"
  end

  local function open(ctx, read_only, new_tab)
    if ctx.server ~= nil then
      error("Atlas runs only locally on the Mac configured with its hidden helper; remote sessions are not supported.", 0)
    end
    if ctx.session_id == nil then
      error("Atlas: choose a local Rex session before opening the viewer.", 0)
    end
    local command = { opts.bin, "monitor", "--terminal" }
    if read_only then command[#command + 1] = "--read-only" end
    local layout = {
      block = {
        flavor = "com.superlogical.terminal.shell",
        label = read_only and "Atlas (read-only)" or "Atlas",
        options = { command = command, shell = "none" },
      },
    }
    local result, err
    if not new_tab and (type(ctx.block_id) ~= "string" or ctx.block_id == "") then
      error("Atlas: focus a local terminal pane before opening the viewer, or choose Open in New Tab.", 0)
    end
    if new_tab then
      result, err = rex.session.new_window{
        session_id = ctx.session_id, window_label = "Atlas", layout = layout, focus = true,
      }
    else
      result, err = rex.session.new_split{
        session_id = ctx.session_id,
        anchor_id = ctx.block_id, direction = direction(ctx), side = "after",
        ratio = 0.5, layout = layout, focus = true,
      }
    end
    if err ~= nil then error("Atlas: couldn't open the terminal viewer: " .. tostring(err), 0) end
    return result
  end

  rex.action{
    name = "atlas_open", title = "Atlas: Open", category = "Atlas",
    description = "Watch the local hidden helper in a focused split sized for this pane.",
    run = function(ctx) return open(ctx, false, false) end,
  }
  rex.action{
    name = "atlas_open_read_only", title = "Atlas: Open Read-Only", category = "Atlas",
    description = "Observe the local hidden helper without keyboard or mouse control.",
    run = function(ctx) return open(ctx, true, false) end,
  }
  rex.action{
    name = "atlas_open_new_tab", title = "Atlas: Open in New Tab", category = "Atlas",
    description = "Open the local hidden helper's terminal viewer in a dedicated tab.",
    run = function(ctx) return open(ctx, false, true) end,
  }
end

return M
