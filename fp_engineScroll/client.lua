-- FiveM Project: scroll up starts the engine, scroll down stops it (driver only)

local function isBusy()
    -- FiveM Project: leave the wheel alone during menus, inventory, and skill checks
    if IsPauseMenuActive() then
        return true
    end
    if IsNuiFocused() then
        return true
    end
    if lib and lib.progressActive and lib.progressActive() then
        return true
    end
    return false
end

local function getDriverVehicle()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 then
        return nil
    end
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        return nil
    end
    return vehicle
end

local function hasIgnitionAccess(vehicle)
    -- FiveM Project: same key / job-shared check as qbx_vehiclekeys toggleEngine
    if GetResourceState('qbx_vehiclekeys') ~= 'started' then
        return false
    end
    if exports.qbx_vehiclekeys.GetIsVehicleAccessible then
        return exports.qbx_vehiclekeys:GetIsVehicleAccessible(vehicle) and true or false
    end
    return exports.qbx_vehiclekeys:HasKeys(vehicle) and true or false
end

local function tryEngineOn(vehicle)
    if GetIsVehicleEngineRunning(vehicle) then
        return
    end
    if not hasIgnitionAccess(vehicle) then
        -- FiveM Project: door lockpick only unlocks; hotwire still needs a lockpick
        exports.qbx_core:Notify("You don't have the keys. Use a lockpick to hotwire.", 'error')
        return
    end
    SetVehicleEngineOn(vehicle, true, false, true)
end

-- FiveM Project: do not RegisterKeyMapping on the mouse wheel. That bind is
-- global and steals wheel input from inventory, lockpick minigames, and
-- ox_lib skill checks even when you are on foot. Scroll only drives the
-- engine while you are actually in the driver seat and not in a menu.
-- Settings > Key Bindings can no longer remap this; say if you want a
-- separate rebindable key later.
CreateThread(function()
    local weaponScrollControls = {14, 15, 16, 17, 99, 100}
    while true do
        local vehicle = getDriverVehicle()
        if vehicle and not isBusy() then
            for i = 1, #weaponScrollControls do
                DisableControlAction(0, weaponScrollControls[i], true)
            end
            -- 15 = INPUT_WEAPON_WHEEL_PREV (scroll up), 14 = NEXT (scroll down)
            if IsDisabledControlJustPressed(0, 15) then
                tryEngineOn(vehicle)
            elseif IsDisabledControlJustPressed(0, 14) then
                SetVehicleEngineOn(vehicle, false, false, true)
            end
            Wait(0)
        else
            Wait(250)
        end
    end
end)
