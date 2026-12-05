-- FiveM Project: client unstuck progress, safe-spot search, and apply

local busy = false
local function notify(message, nType)
    exports.qbx_core:Notify(message, nType or 'inform')
end

local function markCombat()
    TriggerServerEvent('fp_unstuck:server:combat')
end

CreateThread(function()
    local lastSent = 0
    while true do
        Wait(200)
        local ped = cache.ped
        if ped and ped ~= 0 and IsPedShooting(ped) then
            local now = GetGameTimer()
            if now - lastSent > 400 then
                lastSent = now
                markCombat()
            end
        end
    end
end)

AddEventHandler('gameEventTriggered', function(name, args)
    if name ~= 'CEventNetworkEntityDamage' then return end
    local victim = args and args[1]
    local attacker = args and args[2]
    local ped = cache.ped
    if not ped or ped == 0 then return end
    if victim ~= ped then return end
    if attacker and attacker ~= 0 and attacker ~= ped and IsPedAPlayer(attacker) then
        markCombat()
    end
end)

local function requestControl(entity)
    if not entity or entity == 0 or not DoesEntityExist(entity) then return false end
    if NetworkHasControlOfEntity(entity) then return true end
    local deadline = GetGameTimer() + 800
    NetworkRequestControlOfEntity(entity)
    while not NetworkHasControlOfEntity(entity) and GetGameTimer() < deadline do
        NetworkRequestControlOfEntity(entity)
        Wait(0)
    end
    return NetworkHasControlOfEntity(entity)
end

local function withinRange(from, to)
    if not from or not to then return false end
    return #(to - from) <= (Config.MaxDistance + 1.0)
end

-- FiveM returns out-params as extra values. Behave if a build swaps the order.
local function unpackCoordResult(a, b, c)
    local function isVec(v)
        return v and (type(v) == 'vector3' or (type(v) == 'table' and v.x and v.y and v.z))
    end
    if isVec(a) then
        local heading = type(b) == 'number' and b or c
        return true, vec3(a.x + 0.0, a.y + 0.0, a.z + 0.0), heading
    end
    if isVec(b) then
        return a and true or false, vec3(b.x + 0.0, b.y + 0.0, b.z + 0.0), c
    end
    return false, nil, c
end

local function groundAt(x, y, z)
    local probeZ = z + 50.0
    local found, groundZ = GetGroundZFor_3dCoord(x, y, probeZ, false)
    if found and groundZ then
        return vec3(x, y, groundZ)
    end
    return nil
end

local function findSafePedCoords(from)
    local flags = { 16, 1, 0, 18 }
    for i = 1, #flags do
        local found, pos = unpackCoordResult(GetSafeCoordForPed(from.x, from.y, from.z, true, flags[i]))
        if found and pos then
            local dest = pos
            if withinRange(from, dest) then
                return dest, 0.0, 'safe_ped'
            end
        end
    end

    local foundNode, nodePos, heading = unpackCoordResult(GetClosestVehicleNodeWithHeading(from.x, from.y, from.z, 1, 3.0, 0))
    if foundNode and nodePos then
        local dest = nodePos
        local grounded = groundAt(dest.x, dest.y, dest.z)
        if grounded then dest = grounded end
        if withinRange(from, dest) then
            return dest, heading or 0.0, 'vehicle_node'
        end
    end

    local grounded = groundAt(from.x, from.y, from.z)
    if grounded and withinRange(from, grounded) then
        return grounded, GetEntityHeading(cache.ped), 'ground_z'
    end

    return from, GetEntityHeading(cache.ped), 'origin'
end

local function findSafeVehicleCoords(from)
    local foundNode, nodePos, heading = unpackCoordResult(GetClosestVehicleNodeWithHeading(from.x, from.y, from.z, 1, 3.0, 0))
    if foundNode and nodePos then
        local dest = nodePos
        local grounded = groundAt(dest.x, dest.y, dest.z)
        if grounded then dest = grounded end
        if withinRange(from, dest) then
            return dest, heading or 0.0, 'vehicle_node'
        end
    end

    local found, pos = unpackCoordResult(GetSafeCoordForPed(from.x, from.y, from.z, true, 16))
    if found and pos then
        local dest = pos
        if withinRange(from, dest) then
            return dest, GetEntityHeading(cache.vehicle or cache.ped), 'safe_ped'
        end
    end

    local grounded = groundAt(from.x, from.y, from.z)
    if grounded and withinRange(from, grounded) then
        return grounded, GetEntityHeading(cache.vehicle or cache.ped), 'ground_z'
    end

    return from, GetEntityHeading(cache.vehicle or cache.ped), 'origin'
end

local function watchProgress(from)
    CreateThread(function()
        local ped = cache.ped
        local startHealth = GetEntityHealth(ped)
        local limit = cache.vehicle and Config.CancelMoveDistanceVehicle or Config.CancelMoveDistance
        while lib.progressActive() do
            ped = cache.ped
            if #(GetEntityCoords(ped) - from) > limit then
                lib.cancelProgress()
                break
            end
            if GetEntityHealth(ped) < startHealth then
                lib.cancelProgress()
                break
            end
            Wait(100)
        end
    end)
end

local function applyPed(dest, heading)
    local ped = cache.ped
    RequestCollisionAtCoord(dest.x, dest.y, dest.z)
    SetEntityCoords(ped, dest.x, dest.y, dest.z, false, false, false, false)
    if heading then
        SetEntityHeading(ped, heading + 0.0)
    end
    local untilTime = GetGameTimer() + 800
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < untilTime do
        RequestCollisionAtCoord(dest.x, dest.y, dest.z)
        Wait(0)
    end
end

local function applyVehicle(veh, dest, heading)
    if not requestControl(veh) then
        return false
    end
    RequestCollisionAtCoord(dest.x, dest.y, dest.z)
    SetEntityCoords(veh, dest.x, dest.y, dest.z, false, false, false, false)
    SetEntityHeading(veh, heading + 0.0)
    SetEntityRotation(veh, 0.0, 0.0, heading + 0.0, 2, true)
    SetEntityVelocity(veh, 0.0, 0.0, 0.0)
    SetVehicleOnGroundProperly(veh)
    local untilTime = GetGameTimer() + 800
    while not HasCollisionLoadedAroundEntity(veh) and GetGameTimer() < untilTime do
        RequestCollisionAtCoord(dest.x, dest.y, dest.z)
        Wait(0)
    end
    SetVehicleOnGroundProperly(veh)
    return true
end

RegisterNetEvent('fp_unstuck:client:start', function(kind)
    if busy or lib.progressActive() then
        notify('You are already trying to get unstuck.', 'error')
        TriggerServerEvent('fp_unstuck:server:cancel')
        return
    end

    busy = true
    local ped = cache.ped
    local from = GetEntityCoords(ped)
    watchProgress(from)

    local ok = lib.progressBar({
        duration = Config.ProgressMs or 5000,
        label = 'Finding a safe spot...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    })

    if not ok then
        notify('Unstuck cancelled. Stand still and try again.', 'error')
        TriggerServerEvent('fp_unstuck:server:cancel')
        busy = false
        return
    end

    -- FiveM Project: 'interior' = stuck inside a known interior with no property
    -- registered; the server picks the way out, so no safe-spot search here.
    if kind == 'property' or kind == 'interior' then
        TriggerServerEvent('fp_unstuck:server:finish', {
            mode = kind,
        })
        busy = false
        return
    end

    local veh = cache.vehicle
    if veh and veh ~= 0 and kind == 'vehicle' then
        local dest, heading, method = findSafeVehicleCoords(GetEntityCoords(veh))
        TriggerServerEvent('fp_unstuck:server:finish', {
            mode = 'vehicle',
            x = dest.x,
            y = dest.y,
            z = dest.z,
            heading = heading,
            method = method,
        })
        busy = false
        return
    end

    local dest, heading, method = findSafePedCoords(from)
    TriggerServerEvent('fp_unstuck:server:finish', {
        mode = 'ped',
        x = dest.x,
        y = dest.y,
        z = dest.z,
        heading = heading,
        method = method,
    })
    busy = false
end)

RegisterNetEvent('fp_unstuck:client:apply', function(data)
    if type(data) ~= 'table' then return end
    local dest = vec3(data.x + 0.0, data.y + 0.0, data.z + 0.0)
    local heading = data.heading or 0.0
    if data.mode == 'vehicle' then
        local veh = cache.vehicle
        if veh and veh ~= 0 then
            if applyVehicle(veh, dest, heading) then
                notify('Your vehicle was set upright on the nearest road.', 'success')
            else
                notify('Could not take control of the vehicle. Try again.', 'error')
            end
            return
        end
    end
    applyPed(dest, heading)
    notify('You were moved to a nearby safe spot.', 'success')
end)

-- FiveM Project: tell players once per session how to leave a property.
-- This is the same event qbx_properties fires when you walk into your place.
local shownExitHint = false
RegisterNetEvent('qbx_properties:client:updateInteractions', function()
    if shownExitHint then return end
    shownExitHint = true
    exports.qbx_core:Notify('To leave, walk to the door marker and press E. Stuck? Type /unstuck.', 'inform', 10000)
end)

RegisterNetEvent('fp_unstuck:client:propertyExit', function()
    TriggerServerEvent('qbx_properties:server:exitProperty')
    notify('You were let out at the property door.', 'success')
end)
