-- Counts which callbacks a song gives its scripts. In here, as this folder loads before the events do.
for name in seHookNames():gmatch("%S+") do _G[name] = function() _G[name] = nil seHook(name) end end
