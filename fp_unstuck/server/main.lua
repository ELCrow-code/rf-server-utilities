-- FiveM Project: server /unstuck and /stuck (cooldown, blocks, apply, log)

local pending = {} -- [src] = { at = ms, kind = string, from = vector3 }
local cooldownUntil = {} -- [src] = ms
local lastCombat = {} -- [src] = ms

local function nowMs()
    return GetGameTimer()
end

local function notify(src, message, nType)
    exports.qbx_core:Notify(src, message, nType or 'inform')
end

local function isAdmin(src)
    if IsPlayerAceAllowed(src, 'group.admin') then return true end
    if IsPlayerAceAllowed(src, 'admin') then return true end
    local ok, allowed = pcall(function()
        return exports.qbx_core:HasPermission(src, 'admin')
    end)
    if ok and allowed then return true end
    return false
end

local function getPlayer(src)
    local ok, player = pcall(function()
        return exports.qbx_core:GetPlayer(src)
    end)
    if ok then return player end
    return nil
end

local function metadataOf(player)
    if not player or not player.PlayerData then return nil end
    return player.PlayerData.metadata
end

local function blockReason(src)
    local player = getPlayer(src)
    local meta = metadataOf(player)
    if meta then
        if meta.isdead then
            return 'You cannot do that while you are dead.'
        end
        if meta.inlaststand then
            return 'You cannot do that while you are downed. Call EMS or respawn first.'
        end
        if meta.ishandcuffed then
            return 'You cannot do that while you are handcuffed.'
        end
        local jail = tonumber(meta.injail) or 0
        if jail > 0 then
            return 'You cannot do that while you are in jail.'
        end
    end

    local combatAt = lastCombat[src]
    local combatBlock = Config.CombatBlockMs or 60000
    if combatAt and (nowMs() - combatAt) < combatBlock then
        local left = math.ceil((combatBlock - (nowMs() - combatAt)) / 1000)
        return ('You cannot unstuck so soon after combat. Wait %s more seconds.'):format(tostring(left))
    end

    return nil
end

local function markCombat(src)
    if not src or src <= 0 then return end
    lastCombat[src] = nowMs()
end

local function victimFromDamage(data)
    if type(data) ~= 'table' then return nil end
    local hitId = data.hitGlobalId or data.hitGlobalID or data.hitNetId
    if not hitId or hitId == 0 then return nil end
    local ent = NetworkGetEntityFromNetworkId(hitId)
    if not ent or ent == 0 then return nil end
    local players = GetPlayers()
    for i = 1, #players do
        local id = tonumber(players[i])
        if id and GetPlayerPed(id) == ent then
            return id
        end
    end
    return nil
end

AddEventHandler('weaponDamageEvent', function(sender, data)
    -- FiveM Project: sender arrives as a string here; comparing it to a number
    -- threw "attempt to compare number with string" on every shot.
    sender = tonumber(sender)
    if sender and sender > 0 then
        markCombat(sender)
    end
    local victim = victimFromDamage(data)
    if victim then
        markCombat(victim)
    end
end)

AddEventHandler('startProjectileEvent', function(sender)
    sender = tonumber(sender) -- FiveM Project: same string-vs-number fix as weaponDamageEvent
    if sender and sender > 0 then
        markCombat(sender)
    end
end)

RegisterNetEvent('fp_unstuck:server:combat', function()
    local src = source
    if src and src > 0 then
        markCombat(src)
    end
end)

local function pedCoords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

-- FiveM Project: returns the known interior (Config.Interiors) that `pos` is inside, if any
local function interiorAt(pos)
    if not pos then return nil end
    local here = vec3(pos.x + 0.0, pos.y + 0.0, pos.z + 0.0)
    local best, bestDist
    for i = 1, #Config.Interiors do
        local zone = Config.Interiors[i]
        local d = #(here - zone.center)
        if d <= zone.radius and (not bestDist or d < bestDist) then
            best, bestDist = zone, d
        end
    end
    return best
end

-- FiveM Project: last-resort exit for a player the property system still lists
-- as inside. qbx_properties ignores the normal exit if it lost track of them
-- (for example after the resource was restarted), so we do it ourselves.
local function forceExitProperty(src)
    local player = getPlayer(src)
    local meta = metadataOf(player)
    if not meta or not meta.currentPropertyId then return end

    local row = MySQL.single.await('SELECT coords FROM properties WHERE id = ?', { meta.currentPropertyId })
    local door = row and row.coords and json.decode(row.coords)

    player.Functions.SetMetaData('currentPropertyId', nil)
    TriggerClientEvent('qbx_properties:client:unloadProperty', src)
    TriggerClientEvent('qbx_properties:client:revealPlayers', src)

    local dest = door and vec3(door.x + 0.0, door.y + 0.0, door.z + 0.0) or nil
    if not dest then
        -- property row is gone: use the building front door of the nearest known interior
        local zone = interiorAt(pedCoords(src))
        dest = zone and vec3(zone.outside.x, zone.outside.y, zone.outside.z) or nil
    end
    if dest then
        SetEntityCoords(GetPlayerPed(src), dest.x, dest.y, dest.z, false, false, false, false)
    end
    print(('[fp_unstuck] force-exited %s (id %s) from property %s'):format(
        GetPlayerName(src) or 'unknown', tostring(src), tostring(meta.currentPropertyId)))
end

local function kindFor(src, player)
    local meta = metadataOf(player)
    if meta and meta.currentPropertyId then
        return 'property'
    end
    -- FiveM Project: inside a known interior without a property registered
    if interiorAt(pedCoords(src)) then
        return 'interior'
    end
    local ped = GetPlayerPed(src)
    if ped and ped ~= 0 then
        local veh = GetVehiclePedIsIn(ped, false)
        if veh and veh ~= 0 then
            return 'vehicle'
        end
    end
    return 'ped'
end

local function clearPending(src)
    pending[src] = nil
end

local function logUse(src, player, mode, from, dest, method, extra)
    local name = GetPlayerName(src) or 'unknown'
    local cid = 'unknown'
    if player and player.PlayerData and player.PlayerData.citizenid then
        cid = tostring(player.PlayerData.citizenid)
    end
    local fromText = 'unknown'
    if from then
        fromText = ('%.2f, %.2f, %.2f'):format(from.x + 0.0, from.y + 0.0, from.z + 0.0)
    end
    local destText = 'n/a'
    if dest then
        destText = ('%.2f, %.2f, %.2f'):format(dest.x + 0.0, dest.y + 0.0, dest.z + 0.0)
    end
    print(('[fp_unstuck] %s (id %s, cid %s) used /unstuck mode=%s method=%s from %s to %s%s'):format(
        name,
        tostring(src),
        cid,
        tostring(mode or 'unknown'),
        tostring(method or 'n/a'),
        fromText,
        destText,
        extra or ''
    ))
end

local function beginUnstuck(src)
    if pending[src] then
        notify(src, 'You are already trying to get unstuck.', 'error')
        return
    end

    local player = getPlayer(src)
    if not player then
        notify(src, 'Your character is not loaded yet.', 'error')
        return
    end

    local reason = blockReason(src)
    if reason then
        notify(src, reason, 'error')
        return
    end

    if not isAdmin(src) then
        local readyAt = cooldownUntil[src]
        if readyAt and nowMs() < readyAt then
            local left = math.ceil((readyAt - nowMs()) / 1000)
            notify(src, ('You need to wait %s more seconds before using /unstuck again.'):format(tostring(left)), 'error')
            return
        end
    end

    local from = pedCoords(src)
    if not from then
        notify(src, 'Could not find your position. Try again.', 'error')
        return
    end

    local kind = kindFor(src, player)
    pending[src] = {
        at = nowMs(),
        kind = kind,
        from = from,
    }
    TriggerClientEvent('fp_unstuck:client:start', src, kind)
end

RegisterNetEvent('fp_unstuck:server:cancel', function()
    clearPending(source)
end)

RegisterNetEvent('fp_unstuck:server:finish', function(data)
    local src = source
    local state = pending[src]
    clearPending(src)
    if not state then
        return
    end

    -- Progress should finish in about 5 seconds. Ignore stale requests.
    if (nowMs() - state.at) > ((Config.ProgressMs or 5000) + 8000) then
        notify(src, 'That unstuck attempt expired. Try again.', 'error')
        return
    end

    local player = getPlayer(src)
    if not player then
        notify(src, 'Your character is not loaded yet.', 'error')
        return
    end

    local reason = blockReason(src)
    if reason then
        notify(src, reason, 'error')
        return
    end

    if type(data) ~= 'table' then
        notify(src, 'Unstuck failed. Try again.', 'error')
        return
    end

    local mode = data.mode or state.kind
    local from = pedCoords(src) or state.from

    if mode == 'property' then
        local meta = metadataOf(player)
        if not meta or not meta.currentPropertyId then
            notify(src, 'You do not appear to be inside a property. Try /unstuck again.', 'error')
            return
        end
        cooldownUntil[src] = nowMs() + (Config.CooldownMs or 180000)
        logUse(src, player, 'property', from, nil, 'property_exit', '')
        TriggerClientEvent('fp_unstuck:client:propertyExit', src)
        -- FiveM Project: if the normal exit did nothing, force it
        SetTimeout(2000, function()
            if GetPlayerName(src) then forceExitProperty(src) end
        end)
        return
    end

    -- FiveM Project: trapped inside a known interior with no property registered
    -- (no exit marker). Send them to the building's front door.
    if mode == 'interior' then
        local zone = interiorAt(from)
        if not zone then
            notify(src, 'You do not appear to be stuck inside an interior. Try /unstuck again.', 'error')
            return
        end
        local bucket = GetPlayerRoutingBucket(src)
        if bucket and bucket ~= 0 then
            exports.qbx_core:SetPlayerBucket(src, 0)
        end
        cooldownUntil[src] = nowMs() + (Config.CooldownMs or 180000)
        logUse(src, player, 'interior', from, zone.outside, zone.name, '')
        TriggerClientEvent('fp_unstuck:client:apply', src, {
            mode = 'interior',
            x = zone.outside.x,
            y = zone.outside.y,
            z = zone.outside.z,
            heading = zone.outside.w,
        })
        return
    end

    local dest = vec3(tonumber(data.x) or 0.0, tonumber(data.y) or 0.0, tonumber(data.z) or 0.0)
    if not from or #(dest - from) > ((Config.MaxDistance or 150.0) + 2.0) then
        notify(src, 'No safe spot was found close enough. Ask staff if you are still stuck.', 'error')
        return
    end

    local heading = tonumber(data.heading) or 0.0
    local extra = ''
    local bucket = GetPlayerRoutingBucket(src)
    if bucket and bucket ~= 0 then
        -- qbx_properties does not use routing buckets (it uses currentPropertyId
        -- and its own exit). Other instances (for example house robbery) do.
        -- Send them back to the main world so they are not left alone in an empty bucket.
        exports.qbx_core:SetPlayerBucket(src, 0)
        extra = (' (routing bucket %s -> 0)'):format(tostring(bucket))
    end

    cooldownUntil[src] = nowMs() + (Config.CooldownMs or 180000)
    logUse(src, player, mode, from, dest, data.method, extra)
    TriggerClientEvent('fp_unstuck:client:apply', src, {
        mode = mode,
        x = dest.x,
        y = dest.y,
        z = dest.z,
        heading = heading,
    })
end)

local function registerCommands()
    if not lib or not lib.addCommand then
        print('[fp_unstuck] ox_lib addCommand is not available. /unstuck was not registered.')
        return
    end

    local opts = {
        help = 'Get unstuck from the map or a flipped vehicle',
    }

    lib.addCommand('unstuck', opts, function(source)
        beginUnstuck(source)
    end)

    lib.addCommand('stuck', {
        help = 'Get unstuck from the map or a flipped vehicle (same as /unstuck)',
    }, function(source)
        beginUnstuck(source)
    end)
end

AddEventHandler('playerDropped', function()
    local src = source
    pending[src] = nil
    cooldownUntil[src] = nil
    lastCombat[src] = nil
end)

CreateThread(function()
    registerCommands()
    print('[fp_unstuck] Ready. Players can use /unstuck or /stuck.')
end)
