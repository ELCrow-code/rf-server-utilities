--[[
    fp_menu - server side

    The hub itself is a client menu. This file only gathers perk data for the
    Perks page, using exports from fp_perks and fp_progression.
]]

-- FiveM Project

local TRACK_ORDER = { 'WHEELMAN', 'OUTDOORS', 'HUSTLER', 'LAWMAN' }
local TRACK_LABEL = {
    WHEELMAN = 'Wheelman',
    OUTDOORS = 'Outdoors',
    HUSTLER = 'Hustler',
    LAWMAN = 'Lawman',
}

local function started(name)
    return GetResourceState(name) == 'started'
end

local function getLevel(src, track)
    if not started('fp_progression') then return 1 end
    local ok, level = pcall(function()
        return exports.fp_progression:GetLevel(src, track)
    end)
    if ok and type(level) == 'number' then
        return level
    end
    return 1
end

local function getUnlocks(track)
    if not started('fp_perks') then return {} end
    local ok, list = pcall(function()
        return exports.fp_perks:GetUnlocks(track)
    end)
    if ok and type(list) == 'table' then
        return list
    end
    return {}
end

local function getEffective(src)
    if not started('fp_perks') then
        return { stats = {}, sprint = 1.0, swim = 1.0, carry = 0 }
    end
    local ok, data = pcall(function()
        return exports.fp_perks:GetEffective(src)
    end)
    if ok and type(data) == 'table' then
        return data
    end
    return { stats = {}, sprint = 1.0, swim = 1.0, carry = 0 }
end

lib.callback.register('fp_menu:getPerks', function(src)
    local tracks = {}
    for _, track in ipairs(TRACK_ORDER) do
        tracks[#tracks + 1] = {
            track = track,
            label = TRACK_LABEL[track],
            level = getLevel(src, track),
            unlocks = getUnlocks(track),
        }
    end
    return { tracks = tracks, effective = getEffective(src) }
end)
