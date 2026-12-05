-- FiveM Project: makes repair kits usable by any player
local pending = {}

for name in pairs(Config.Kits) do
    exports.qbx_core:CreateUseableItem(name, function(source)
        if pending[source] then return end
        pending[source] = name
        TriggerClientEvent('fp_repairkit:client:use', source, name)
    end)
end

RegisterNetEvent('fp_repairkit:server:finish', function(success)
    local src = source
    local name = pending[src]
    pending[src] = nil
    if not name or not success then return end
    exports.ox_inventory:RemoveItem(src, name, 1)
end)

AddEventHandler('playerDropped', function() pending[source] = nil end)
