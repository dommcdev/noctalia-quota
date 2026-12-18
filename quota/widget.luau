barWidget.setGlyph(noctalia.getConfig("glyph"))

local function render(providers)
  local tooltip = {}
  for _, provider in ipairs(providers or {}) do
    for _, row in ipairs(provider.rows) do
      table.insert(tooltip, {provider.name .. " · " .. row.label, string.format("%.0f%%", row.used)})
    end
    if #provider.rows == 0 then
      table.insert(tooltip, {provider.name, "Unavailable"})
    end
  end
  if #tooltip == 0 then
    tooltip = providers and "Usage unavailable" or "Checking usage…"
  end
  barWidget.setTooltip(tooltip)
end

function onClick()
  noctalia.togglePanel("dominic/quota:details")
end

function onRightClick()
  noctalia.state.set("refresh", noctalia.nowMs())
end

noctalia.state.watch("usage", render)
render(noctalia.state.get("usage"))
