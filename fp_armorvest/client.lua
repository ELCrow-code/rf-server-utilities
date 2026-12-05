-- FiveM Project: show a vanilla body-armor vest while the player has armour
-- Component 9 drawables: male 15 / female 17 (texture 2). No appearance/DB save.

local VESTS = {
    [joaat('mp_m_freemode_01')] = { drawable = 15, texture = 2 },
    [joaat('mp_f_freemode_01')] = { drawable = 17, texture = 2 },
}

local saved = nil
local vestOn = false
local lastPed = 0

local function applyVest(ped)
    local vest = VESTS[GetEntityModel(ped)]
    if not vest then return end
    saved = {
        drawable = GetPedDrawableVariation(ped, 9),
        texture = GetPedTextureVariation(ped, 9),
        palette = GetPedPaletteVariation(ped, 9),
    }
    SetPedComponentVariation(ped, 9, vest.drawable, vest.texture, 0)
    vestOn = true
end

local function restoreVest(ped)
    if not vestOn then return end
    if saved then
        SetPedComponentVariation(ped, 9, saved.drawable, saved.texture, saved.palette or 0)
    end
    saved = nil
    vestOn = false
end

CreateThread(function()
    while true do
        Wait(1000)
        local ped = PlayerPedId()
        if ped ~= lastPed then
            saved = nil
            vestOn = false
            lastPed = ped
        end
        if DoesEntityExist(ped) then
            local armour = GetPedArmour(ped)
            if armour > 0 and not vestOn then
                applyVest(ped)
            elseif armour == 0 and vestOn then
                restoreVest(ped)
            end
        end
    end
end)
