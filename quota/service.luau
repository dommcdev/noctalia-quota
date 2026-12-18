-- One poll for all monitors.
local busy = false

function update()
  if busy then return end
  busy = noctalia.runAsync({"python3", noctalia.pluginDir() .. "/quota", "--json"}, function(result)
    busy = false
    local providers = result.exitCode == 0 and noctalia.json.decode(result.stdout)
    noctalia.state.set("usage", providers or {})
  end, 60000)
end

noctalia.setUpdateInterval(300000)
noctalia.state.watch("refresh", update)
onResume = update
update()
