-- FiveM Project: roadside repair with a progress bar
RegisterNetEvent('fp_repairkit:client:use', function(name)
    local kit = Config.Kits[name]
    local ped = cache.ped
    local function done(ok) TriggerServerEvent('fp_repairkit:server:finish', ok) end

    if cache.vehicle then
        exports.qbx_core:Notify('Get out of the vehicle first.', 'error'); return done(false)
    end
    local veh = lib.getClosestVehicle(GetEntityCoords(ped), Config.MaxDistance, false)
    if not veh or veh == 0 then
        exports.qbx_core:Notify('No vehicle nearby.', 'error'); return done(false)
    end
    if GetVehicleEngineHealth(veh) >= kit.engineTo then
        exports.qbx_core:Notify('This engine doesn\'t need that kit.', 'inform'); return done(false)
    end

    SetVehicleDoorOpen(veh, 4, false, false)
    local ok = lib.progressBar({
        duration = kit.time,
        label = 'Repairing engine...',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped' },
    })
    SetVehicleDoorShut(veh, 4, false)

    if ok and DoesEntityExist(veh) then
        NetworkRequestControlOfEntity(veh)
        SetVehicleEngineHealth(veh, kit.engineTo)
        SetVehicleUndriveable(veh, false)
        if kit.fixBody then SetVehicleFixed(veh) end
        exports.qbx_core:Notify(kit.label .. ' used. Engine repaired.', 'success')
        done(true)
    else
        exports.qbx_core:Notify('Repair cancelled.', 'error')
        done(false)
    end
end)
