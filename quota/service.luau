-- One poll for all monitors.
local busy = false

local function finish(providers)
  busy = false
  noctalia.state.set("usage", providers or {})
  noctalia.state.set("checked", os.time())
  noctalia.state.set("refreshing", false)
end

function update()
  if busy or os.time() - (noctalia.state.get("checked") or 0) < 60 then return end
  busy = true
  noctalia.state.set("refreshing", true)
  local started = noctalia.runAsync({"python3", noctalia.pluginDir() .. "/quota", "--json"}, function(result)
    finish(result.exitCode == 0 and noctalia.json.decode(result.stdout))
  end, 60000)
  if not started then finish(nil) end
end

noctalia.setUpdateInterval(300000)
noctalia.state.watch("refresh", update)
onResume = update
update()
