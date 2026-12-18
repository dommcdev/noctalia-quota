local function limit(row)
  local session = row.window <= 18000
  local name = session and "Session" or row.window <= 604800 and "Weekly" or "Monthly"
  local format = session and "{:%-I:%M%p}" or "{:%a %-I:%M%p}"
  local reset = row.reset and noctalia.formatTime(format, row.reset):gsub("[AP]M$", string.lower) or "—"
  local pace = row.reset and math.clamp(1 - (row.reset - os.time()) / row.window, 0, 1)
  local color = session and "#F6BD60" or "#78ACFF"
  if row.used >= 100 then color = "#EF5350" end
  return ui.row({align = "center", gap = 12}, {
    ui.column({width = 70}, {ui.label({text = name})}),
    ui.progress({
      width = 232, height = 7, radius = 4, progress = row.used / 100,
      fill = color, track = "on_surface/0.12", marker = pace, markerColor = "on_surface",
    }),
    ui.label({text = reset, flexGrow = 1, textAlign = "end", fontSize = 13, color = "on_surface/0.65"}),
  })
end

function refresh()
  noctalia.state.set("refresh", noctalia.nowMs())
end

local function render()
  local providers = noctalia.state.get("usage")
  local sections = {}
  for _, provider in ipairs(providers or {}) do
    local rows = {
      ui.row({gap = 8, align = "center"}, {
        ui.image({path = provider.name .. "-mark.png", width = 20, height = 20, fit = "contain"}),
        ui.label({text = provider.name, fontWeight = "bold", fontSize = 16}),
      }),
    }
    for _, row in ipairs(provider.rows) do
      table.insert(rows, limit(row))
    end
    if #provider.rows == 0 then
      table.insert(rows, ui.label({text = "Usage unavailable", color = "error"}))
    end
    if #sections > 0 then table.insert(sections, ui.separator({color = "on_surface/0.12"})) end
    table.insert(sections, ui.column({gap = 14, align = "stretch"}, rows))
  end
  if #sections == 0 then
    table.insert(sections, ui.label({text = providers and "Usage unavailable" or "Checking usage…"}))
  end
  local checked = noctalia.state.get("checked")
  local busy = noctalia.state.get("refreshing")
  local remaining = math.max(0, (checked or 0) + 60 - os.time())
  local status = "Refreshing…"
  if not busy and checked then
    status = "Last checked " .. noctalia.formatTime("{:%-I:%M %p}", checked)
  end
  table.insert(sections, ui.row({align = "center", justify = "end", gap = 6}, {
    ui.label({text = status, fontSize = 12, color = "on_surface/0.6"}),
    (busy or remaining > 0) and ui.label({
      text = busy and "…" or remaining .. "s", fontSize = 12, color = "on_surface/0.6",
      width = 28, height = 28, textAlign = "center",
    }) or ui.button({
      glyph = "refresh", glyphSize = 16, variant = "ghost", width = 28, height = 28,
      onClick = "refresh", tooltip = "Refresh usage",
    }),
  }))
  panel.render(ui.column({gap = 14, paddingV = 6, align = "stretch"}, sections))
  panel.setWantsSecondTicks(not busy and remaining > 0)
end

update = render
onOpen = render
noctalia.state.watch("refreshing", render)
