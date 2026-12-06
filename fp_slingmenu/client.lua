-- FiveM Project: /sling menu with one-click presets and fine-tune sliders.
-- Drives force-sling through the fp_slingmenu_bridge exports. Does not copy force-sling source.

local SLING = 'force-sling'

local POS_MIN, POS_MAX, POS_STEP = -0.40, 0.40, 0.01
local ROT_MIN, ROT_MAX, ROT_STEP = -180, 180, 5

-- Bone IDs must also be listed in force-sling Config.Bones or the server will reject the save.
local PRESETS = {
    back = {
        label = 'Back (default)',
        rifle = { boneId = 24816, coords = { x = 0.23, y = -0.16, z = 0.05 }, rot = { x = 0.0, y = -15.0, z = 2.0 } },
        pistol = { boneId = 24816, coords = { x = 0.00, y = -0.20, z = 0.19 }, rot = { x = 0.0, y = 0.0, z = 0.0 } },
    },
    chest = {
        label = 'Chest',
        rifle = { boneId = 24818, coords = { x = 0.05, y = 0.20, z = -0.02 }, rot = { x = 0.0, y = 90.0, z = 180.0 } },
        pistol = { boneId = 24818, coords = { x = 0.00, y = 0.18, z = 0.05 }, rot = { x = 90.0, y = 0.0, z = 0.0 } },
    },
    lefthip = {
        label = 'Left hip',
        rifle = { boneId = 58271, coords = { x = -0.08, y = 0.06, z = 0.18 }, rot = { x = 0.0, y = -110.0, z = 0.0 } },
        pistol = { boneId = 58271, coords = { x = -0.04, y = 0.05, z = 0.16 }, rot = { x = 270.0, y = 0.0, z = 180.0 } },
    },
    righthip = {
        label = 'Right hip',
        rifle = { boneId = 51826, coords = { x = 0.08, y = 0.06, z = 0.18 }, rot = { x = 0.0, y = 110.0, z = 0.0 } },
        pistol = { boneId = 51826, coords = { x = 0.04, y = 0.05, z = 0.16 }, rot = { x = 270.0, y = 0.0, z = 0.0 } },
    },
    thigh = {
        label = 'Thigh',
        rifle = { boneId = 51826, coords = { x = 0.10, y = 0.08, z = 0.02 }, rot = { x = 0.0, y = 90.0, z = 0.0 } },
        pistol = { boneId = 51826, coords = { x = 0.06, y = 0.08, z = 0.00 }, rot = { x = 270.0, y = 0.0, z = 0.0 } },
    },
}

local PRESET_ORDER = { 'back', 'chest', 'lefthip', 'righthip', 'thigh' }

local session = nil -- { weaponName, current, saved, previousWeapon, dirty }
local switching = false

local function wrapRot(value)
    value = ((value + 180) % 360) - 180
    if value == -180 then value = 180 end
    return value
end

local function notify(msg, nType)
    lib.notify({ title = 'Sling', description = msg, type = nType or 'inform' })
end

local function slingStarted()
    return GetResourceState(SLING) == 'started'
end

local function isSmallWeapon(name)
    name = name:lower()
    return name:find('pistol', 1, true)
        or name:find('revolver', 1, true)
        or name:find('stungun', 1, true)
        or name:find('flaregun', 1, true)
        or name == 'weapon_microsmg'
        or name == 'weapon_minismg'
        or name == 'weapon_machinepistol'
        or name == 'weapon_ceramicpistol'
        or name == 'weapon_gadgetpistol'
        or name == 'weapon_navyrevolver'
        or name == 'weapon_doubleaction'
        or name == 'weapon_raypistol'
end

local function copyPos(entry)
    return {
        coords = { x = entry.coords.x + 0.0, y = entry.coords.y + 0.0, z = entry.coords.z + 0.0 },
        rot = { x = entry.rot.x + 0.0, y = entry.rot.y + 0.0, z = entry.rot.z + 0.0 },
        boneId = entry.boneId
    }
end

local function weaponLabel(name)
    local ok, items = pcall(function()
        return exports.ox_inventory:Items(name)
    end)
    if ok and items and items.label then return items.label end
    return name
end

local function snap(value, min, max, step)
    local clamped = math.max(min, math.min(max, value))
    return math.floor((clamped - min) / step + 0.5) * step + min
end

local function indexOfValue(value, min, max, step)
    local snapped = snap(value, min, max, step)
    return math.floor((snapped - min) / step + 0.5) + 1
end

local function buildValues(min, max, step, fmt)
    local values = {}
    local count = math.floor((max - min) / step + 0.5)
    for i = 0, count do
        values[#values + 1] = fmt(min + i * step)
    end
    return values
end

local POS_VALUES = buildValues(POS_MIN, POS_MAX, POS_STEP, function(v)
    return string.format('%+.2f', v)
end)

local ROT_VALUES = buildValues(ROT_MIN, ROT_MAX, ROT_STEP, function(v)
    return string.format('%d°', v)
end)

local function holsterForPreview()
    local ped = PlayerPedId()
    local current = GetSelectedPedWeapon(ped)
    if current ~= `WEAPON_UNARMED` then
        session.previousWeapon = current
        SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
    end
end

local function restoreWeapon()
    if not session or not session.previousWeapon then return end
    local ped = PlayerPedId()
    SetCurrentPedWeapon(ped, session.previousWeapon, true)
    session.previousWeapon = nil
end

local function preview(entry)
    if not session then return false end
    session.current = copyPos(entry)
    return exports[SLING]:SetPosition(session.weaponName, session.current, false)
end

local function applyPreset(key)
    local preset = PRESETS[key]
    if not preset then return end
    local kind = isSmallWeapon(session.weaponName) and 'pistol' or 'rifle'
    session.dirty = true
    if not preview(preset[kind]) then
        notify('That preset could not be applied. Check that the extra bones are in force-sling.', 'error')
        return
    end
    notify(preset.label .. ' applied. Press Save to keep it.')
end

local function saveCurrent()
    if not session then return end
    if not exports[SLING]:SetPosition(session.weaponName, session.current, true) then
        notify('Could not save this sling position.', 'error')
        return
    end
    session.saved = copyPos(session.current)
    session.dirty = false
    notify('Sling position saved for ' .. weaponLabel(session.weaponName) .. '.', 'success')
end

local function resetCurrent()
    if not session then return end
    if not exports[SLING]:ResetPosition(session.weaponName) then
        notify('Could not reset this sling position.', 'error')
        return
    end
    local data = exports[SLING]:GetWeaponData(session.weaponName)
    if data and data.position then
        session.current = copyPos(data.position)
        session.saved = copyPos(data.position)
    end
    session.dirty = false
    notify('Sling position reset to the default.', 'success')
end

local function revertIfUnsaved()
    if not session then return end
    if session.dirty and session.saved then
        exports[SLING]:SetPosition(session.weaponName, session.saved, false)
    end
    restoreWeapon()
    session = nil
end

local openFineTune
local openMain

openFineTune = function()
    if not session then return end
    local c, r = session.current.coords, session.current.rot
    lib.registerMenu({
        id = 'fp_sling_tune',
        title = 'Fine tune',
        position = 'top-right',
        onSideScroll = function(selected, scrollIndex)
            local next = copyPos(session.current)
            if selected == 1 then
                next.coords.z = POS_MIN + (scrollIndex - 1) * POS_STEP
            elseif selected == 2 then
                next.coords.x = POS_MIN + (scrollIndex - 1) * POS_STEP
            elseif selected == 3 then
                next.coords.y = POS_MIN + (scrollIndex - 1) * POS_STEP
            elseif selected == 4 then
                next.rot.x = ROT_MIN + (scrollIndex - 1) * ROT_STEP
            elseif selected == 5 then
                next.rot.y = ROT_MIN + (scrollIndex - 1) * ROT_STEP
            elseif selected == 6 then
                next.rot.z = ROT_MIN + (scrollIndex - 1) * ROT_STEP
            else
                return
            end
            session.dirty = true
            preview(next)
        end,
        onClose = function()
            openMain()
        end,
        options = {
            { label = 'Up / Down', values = POS_VALUES, defaultIndex = indexOfValue(c.z, POS_MIN, POS_MAX, POS_STEP), close = false, description = 'Raise or lower the weapon' },
            { label = 'Left / Right', values = POS_VALUES, defaultIndex = indexOfValue(c.x, POS_MIN, POS_MAX, POS_STEP), close = false, description = 'Slide the weapon sideways' },
            { label = 'Forward / Back', values = POS_VALUES, defaultIndex = indexOfValue(c.y, POS_MIN, POS_MAX, POS_STEP), close = false, description = 'Move the weapon toward or away from your body' },
            { label = 'Pitch', values = ROT_VALUES, defaultIndex = indexOfValue(wrapRot(r.x), ROT_MIN, ROT_MAX, ROT_STEP), close = false },
            { label = 'Roll', values = ROT_VALUES, defaultIndex = indexOfValue(wrapRot(r.y), ROT_MIN, ROT_MAX, ROT_STEP), close = false },
            { label = 'Yaw', values = ROT_VALUES, defaultIndex = indexOfValue(wrapRot(r.z), ROT_MIN, ROT_MAX, ROT_STEP), close = false },
        }
    })
    lib.showMenu('fp_sling_tune')
end

openMain = function()
    if not session then return end
    local options = {}
    for _, key in ipairs(PRESET_ORDER) do
        options[#options + 1] = {
            label = PRESETS[key].label,
            description = 'One-click placement. Press Save to keep it.',
            args = { action = 'preset', key = key },
            close = false
        }
    end
    options[#options + 1] = { label = 'Fine tune', description = 'Sliders with a live preview', args = { action = 'tune' }, close = false }
    options[#options + 1] = { label = 'Save', description = 'Store this position for this weapon', args = { action = 'save' }, close = false }
    options[#options + 1] = { label = 'Reset', description = 'Restore the default sling position', args = { action = 'reset' }, close = false }

    lib.registerMenu({
        id = 'fp_sling_main',
        title = 'Sling — ' .. weaponLabel(session.weaponName),
        position = 'top-right',
        onClose = function()
            if switching then
                switching = false
                return
            end
            revertIfUnsaved()
        end,
        options = options
    }, function(_, _, args)
        if not args or not session then return end
        if args.action == 'preset' then
            applyPreset(args.key)
        elseif args.action == 'tune' then
            switching = true
            openFineTune()
        elseif args.action == 'save' then
            saveCurrent()
        elseif args.action == 'reset' then
            resetCurrent()
        end
    end)
    lib.showMenu('fp_sling_main')
end

local function beginSession(weaponName)
    local data = exports[SLING]:GetWeaponData(weaponName)
    if not data then
        notify('That weapon cannot be slung.', 'error')
        return
    end
    if not data.inInventory then
        notify('Carry the weapon you want to place, then try again.', 'error')
        return
    end
    session = {
        weaponName = data.name,
        current = copyPos(data.position),
        saved = copyPos(data.position),
        previousWeapon = nil,
        dirty = false
    }
    holsterForPreview()
    preview(session.current)
    openMain()
end

local function pickWeapon(list)
    local options = {}
    for i = 1, #list do
        options[#options + 1] = { label = weaponLabel(list[i]), args = { name = list[i] } }
    end
    lib.registerMenu({
        id = 'fp_sling_pick',
        title = 'Choose a weapon',
        position = 'top-right',
        options = options
    }, function(_, _, args)
        if args and args.name then
            beginSession(args.name)
        end
    end)
    lib.showMenu('fp_sling_pick')
end

local function openSling()
    if not slingStarted() then
        notify('The sling system is not running.', 'error')
        return
    end
    if session then
        openMain()
        return
    end

    local held = GetSelectedPedWeapon(PlayerPedId())
    local inventory = exports[SLING]:GetInventoryWeapons() or {}

    for i = 1, #inventory do
        local data = exports[SLING]:GetWeaponData(inventory[i])
        if data and data.hash == held then
            beginSession(data.name)
            return
        end
    end

    if #inventory == 1 then
        beginSession(inventory[1])
        return
    end
    if #inventory == 0 then
        notify('You have no weapons that can be slung.', 'error')
        return
    end
    pickWeapon(inventory)
end

RegisterCommand('sling', function()
    openSling()
end, false)

TriggerEvent('chat:addSuggestion', '/sling', 'Place a slung weapon with presets or fine-tune sliders')
