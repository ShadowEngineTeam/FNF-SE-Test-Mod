-- Counts which callbacks this state gives its scripts
for name in seHookNames():gmatch("%S+") do _G[name] = function() _G[name] = nil seHook(name) end end
