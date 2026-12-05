--[[
    fp_menu - the Rank & File player hub (client side)

    One key (minus, rebindable) and /menu open an ox_lib context menu.
    Track levels and XP bars are shown right on the main menu. Other rows
    open an existing menu, or show a short hint when that system is
    item-gated (boosting and racing).
]]

-- FiveM Project
local ROOT_ID = 'rankfile_hub'
local TRACK_ID = 'rankfile_hub_track'
local PERKS_ID = 'rankfile_hub_perks'
local MARKET_ID = 'rankfile_hub_market'

local function started(name)
    return GetResourceState(name) == 'started'
end

local function notify(text, kind)
    lib.notify({
        title = Config.ServerName,
        description = text,
        type = kind or 'inform',
    })
end

local function shortNumber(n)
    return tostring(math.floor(tonumber(n) or 0))
end

-- How many of an item the local player is carrying. 0 if inventory is off.
local function itemCount(name)
    if not name or name == '' then return 0 end
    if not started('ox_inventory') then return 0 end
    local ok, count = pcall(function()
        return exports.ox_inventory:Search('count', name)
    end)
    if ok and type(count) == 'number' then
        return count
    end
    return 0
end

local function statLabel(name)
    local labels = {
        MP0_STAMINA = 'Stamina',
        MP0_STRENGTH = 'Strength',
        MP0_LUNG_CAPACITY = 'Lung capacity',
        MP0_SHOOTING_ABILITY = 'Shooting',
        MP0_DRIVING_ABILITY = 'Driving',
        MP0_STEALTH_ABILITY = 'Stealth',
    }
    return labels[name] or name
end

---------------------------------------------------------------------------
-- Submenus
---------------------------------------------------------------------------

local function openTrackMenu(info, serverName)
    local options = {}

    options[#options + 1] = {
        title = ('%s - level %d of %d'):format(info.label, info.level, info.maxLevel or info.level),
        description = info.needed
            and ('%s XP into this level (%s needed). Total %s XP.'):format(shortNumber(info.into), shortNumber(info.needed), shortNumber(info.xp))
            or ('Max level reached. Total %s XP.'):format(shortNumber(info.xp or 0)),
        icon = info.icon,
        progress = info.percent,
        colorScheme = info.color,
        readOnly = true,
    }

    local kindName = { perk = 'Perk', market = 'Black Market', reward = 'Reward', title = 'Title' }

    for _, item in ipairs(info.unlocks or {}) do
        local unlocked = item.level <= info.level
        local desc = kindName[item.kind] or ''
        if item.desc and item.desc ~= '' then
            desc = desc .. ': ' .. item.desc
        end
        if item.kind == 'reward' and unlocked then
            desc = desc .. (item.claimed and ' (collected)' or ' (waiting - make room in your pockets)')
        end
        options[#options + 1] = {
            title = ('Level %d - %s'):format(item.level, item.label),
            description = desc,
            icon = unlocked and 'check' or 'lock',
            iconColor = unlocked and '#4ade80' or '#9ca3af',
            readOnly = true,
        }
    end

    if started('fp_progression') then
        options[#options + 1] = {
            title = 'Open the full progress menu',
            description = 'Same as /progress',
            icon = 'chart-line',
            arrow = true,
            onSelect = function()
                exports.fp_progression:OpenMenu()
            end,
        }
    end

    lib.registerContext({
        id = TRACK_ID,
        title = ('%s - %s'):format(serverName, info.label),
        menu = ROOT_ID,
        options = options,
    })
    lib.showContext(TRACK_ID)
end

local function openPerksMenu()
    if not started('fp_perks') then
        return notify(Config.Hints.resourceOff, 'error')
    end

    local data = lib.callback.await('fp_menu:getPerks', false)
    if not data then
        return notify('Your perks are not ready yet. Try again in a moment.', 'error')
    end

    local options = {}
    local eff = data.effective or {}
    local bonusLines = {}
    local sprint = tonumber(eff.sprint) or 1.0
    local swim = tonumber(eff.swim) or 1.0
    local carry = tonumber(eff.carry) or 0
    if sprint > 1.0 then
        bonusLines[#bonusLines + 1] = ('+%d%% run speed'):format(math.floor((sprint - 1.0) * 100 + 0.5))
    end
    if swim > 1.0 then
        bonusLines[#bonusLines + 1] = ('+%d%% swim speed'):format(math.floor((swim - 1.0) * 100 + 0.5))
    end
    if carry > 0 then
        bonusLines[#bonusLines + 1] = ('+%s kg carry weight'):format(tostring(carry / 1000))
    end
    for name, value in pairs(eff.stats or {}) do
        bonusLines[#bonusLines + 1] = ('%s %s'):format(statLabel(name), tostring(value))
    end
    if #bonusLines == 0 then
        bonusLines[1] = 'No bonuses yet. Level up a track to earn your first perk.'
    end

    options[#options + 1] = {
        title = 'Your current bonuses',
        description = table.concat(bonusLines, '\n'),
        icon = 'bolt',
        readOnly = true,
    }

    for _, track in ipairs(data.tracks or {}) do
        for _, perk in ipairs(track.unlocks or {}) do
            local unlocked = perk.level <= (track.level or 1)
            options[#options + 1] = {
                title = ('%s level %d - %s'):format(track.label, perk.level, perk.label),
                description = perk.desc or '',
                icon = unlocked and 'check' or 'lock',
                iconColor = unlocked and '#4ade80' or '#9ca3af',
                readOnly = true,
            }
        end
    end

    lib.registerContext({
        id = PERKS_ID,
        title = ('%s - Perks'):format(Config.ServerName),
        menu = ROOT_ID,
        options = options,
    })
    lib.showContext(PERKS_ID)
end

local function openMarketMenu()
    if not started('fp_blackmarket_tiers') then
        return notify(Config.Hints.resourceOff, 'error')
    end

    local data = lib.callback.await('fp_blackmarket_tiers:getTiers', false)
    if not data then
        return notify('Black Market unlocks are not ready yet. Try again in a moment.', 'error')
    end

    local rows = data.rows or {}
    table.sort(rows, function(a, b)
        if a.level ~= b.level then return a.level < b.level end
        return tostring(a.track) < tostring(b.track)
    end)

    local options = {}
    for _, row in ipairs(rows) do
        local mine = (data.levels and data.levels[row.track]) or 1
        local unlocked = mine >= row.level
        options[#options + 1] = {
            title = ('%s level %d - %s'):format(row.trackLabel, row.level, row.label),
            description = row.desc or '',
            icon = unlocked and 'check' or 'lock',
            iconColor = unlocked and '#4ade80' or '#9ca3af',
            readOnly = true,
        }
    end

    if #options == 0 then
        options[1] = { title = 'Everything is open right now.', readOnly = true }
    end

    lib.registerContext({
        id = MARKET_ID,
        title = ('%s - Black Market unlocks'):format(Config.ServerName),
        menu = ROOT_ID,
        options = options,
    })
    lib.showContext(MARKET_ID)
end

---------------------------------------------------------------------------
-- Shortcuts that open another resource, or show a hint
---------------------------------------------------------------------------

local function openRadio()
    if not started('fp_radio') then
        return notify(Config.Hints.resourceOff, 'error')
    end
    ExecuteCommand('radio')
end

local function openBoosting()
    if not started('XS-Boosting') then
        return notify(Config.Hints.resourceOff, 'error')
    end
    -- FiveM Project: do not TriggerEvent('XS-Boosting:client:open') or run
    -- /boosting. /boosting is the admin builder. The tablet only opens from
    -- the boosting_unit item.
    if itemCount(Config.Items.boostingUnit) > 0 then
        notify(Config.Hints.boostingHasItem, 'inform')
    else
        notify(Config.Hints.boostingMissing, 'inform')
    end
end

local function openHunting()
    if not started('xrb-hunting') then
        return notify(Config.Hints.resourceOff, 'error')
    end
    ExecuteCommand('hunting')
end

local function openRacing()
    if not started('cw-racingapp') then
        return notify(Config.Hints.resourceOff, 'error')
    end
    -- OpenUi does not check for the GPS itself, so we check here and only
    -- call the official export when the player actually has the item.
    if itemCount(Config.Items.racingGps) < 1 then
        return notify(Config.Hints.racingMissing, 'inform')
    end
    local ok = pcall(function()
        exports['cw-racingapp']:openRacingApp()
    end)
    if not ok then
        notify(Config.Hints.resourceOff, 'error')
    end
end

local function openJobXp()
    if not started('fp_leveling') then
        return notify(Config.Hints.resourceOff, 'error')
    end
    ExecuteCommand('xp')
end

local function openHelp()
    if not started('fp_help') then
        return notify(Config.Hints.resourceOff, 'error')
    end
    TriggerEvent('fp_help:client:open')
end

---------------------------------------------------------------------------
-- Main menu
---------------------------------------------------------------------------

local function openHub()
    local options = {}

    options[#options + 1] = {
        title = ('Press %s or /%s'):format(Config.KeyLabel or Config.Key, Config.Command),
        description = 'Rebind this key in Settings > Key Bindings > FiveM.',
        icon = 'circle-info',
        disabled = true,
    }

    -- Track levels and XP bars, pulled from the same profile as /progress.
    local profile
    if Config.Show.progress and started('fp_progression') then
        profile = lib.callback.await('fp_progression:getProfile', false)
        if not profile then
            options[#options + 1] = {
                title = 'Progress is still loading',
                description = 'Try opening the menu again in a moment.',
                icon = 'hourglass',
                readOnly = true,
            }
        else
            for _, info in ipairs(profile.tracks or {}) do
                local lines = {}
                if info.title then lines[#lines + 1] = ('"%s"'):format(info.title) end
                if info.needed then
                    lines[#lines + 1] = ('%s / %s XP to level %d'):format(shortNumber(info.into), shortNumber(info.needed), info.level + 1)
                else
                    lines[#lines + 1] = 'Max level'
                end
                if info.nextUnlock then
                    lines[#lines + 1] = ('Next: %s (level %d)'):format(info.nextUnlock.label, info.nextUnlock.level)
                end
                if not info.loaded then
                    lines[#lines + 1] = 'Still loading your progress...'
                end

                options[#options + 1] = {
                    title = ('%s - Level %d'):format(info.label, info.level),
                    description = table.concat(lines, '\n'),
                    icon = info.icon,
                    progress = info.percent,
                    colorScheme = info.color,
                    arrow = true,
                    onSelect = function()
                        openTrackMenu(info, profile.server or Config.ServerName)
                    end,
                }
            end

            if profile.others and #profile.others > 0 then
                local metadata = {}
                for _, row in ipairs(profile.others) do
                    metadata[#metadata + 1] = { label = row.label, value = row.value }
                end
                options[#options + 1] = {
                    title = 'Other ladders',
                    description = 'Reputation kept by individual jobs (read only)',
                    icon = 'ranking-star',
                    readOnly = true,
                    metadata = metadata,
                }
            end
        end
    end

    if Config.Show.perks and started('fp_perks') then
        options[#options + 1] = {
            title = 'Perks',
            description = 'Your current bonuses, and what unlocks at each level',
            icon = 'bolt',
            arrow = true,
            onSelect = openPerksMenu,
        }
    end

    if Config.Show.market and started('fp_blackmarket_tiers') then
        options[#options + 1] = {
            title = 'Black Market unlocks',
            description = 'What opens at each level. Locked items stay locked until you rank up.',
            icon = 'bag-shopping',
            arrow = true,
            onSelect = openMarketMenu,
        }
    end

    if Config.Show.radio and started('fp_radio') then
        options[#options + 1] = {
            title = 'Radio',
            description = 'Open Rank & File Radio (also F4 or /radio)',
            icon = 'radio',
            arrow = true,
            onSelect = openRadio,
        }
    end

    if Config.Show.boosting and started('XS-Boosting') then
        local hasUnit = itemCount(Config.Items.boostingUnit) > 0
        options[#options + 1] = {
            title = 'Boosting',
            description = hasUnit
                and 'You have a Boosting Unit. Use it from your inventory to open the tablet.'
                or 'You need a Boosting Unit in your inventory to open contracts.',
            icon = 'tablet-screen-button',
            arrow = true,
            onSelect = openBoosting,
        }
    end

    if Config.Show.hunting and started('xrb-hunting') then
        options[#options + 1] = {
            title = 'Hunting',
            description = 'Open hunting levels and talents (also /hunting)',
            icon = 'crosshairs',
            arrow = true,
            onSelect = openHunting,
        }
    end

    if Config.Show.racing and started('cw-racingapp') then
        local hasGps = itemCount(Config.Items.racingGps) > 0
        options[#options + 1] = {
            title = 'Racing',
            description = hasGps
                and 'Open the racing app. You have a Racing GPS.'
                or 'You need a Racing GPS in your inventory to open the racing app.',
            icon = 'flag-checkered',
            arrow = true,
            onSelect = openRacing,
        }
    end

    if Config.Show.jobxp and started('fp_leveling') then
        options[#options + 1] = {
            title = 'Job & Gang XP',
            description = 'See job and gang rank XP (also /xp)',
            icon = 'briefcase',
            arrow = true,
            onSelect = openJobXp,
        }
    end

    if Config.Show.help and started('fp_help') then
        options[#options + 1] = {
            title = 'Help',
            description = 'Player commands and keybinds (also /help)',
            icon = 'circle-question',
            arrow = true,
            onSelect = openHelp,
        }
    end

    lib.registerContext({
        id = ROOT_ID,
        title = Config.ServerName,
        options = options,
    })
    lib.showContext(ROOT_ID)
end

RegisterCommand(Config.Command, function()
    openHub()
end, false)

RegisterKeyMapping(Config.Command, 'Open the Rank & File menu', 'keyboard', Config.Key)

TriggerEvent('chat:addSuggestion', '/' .. Config.Command, 'Open the Rank & File menu: progress, perks, unlocks, radio, and help')

exports('OpenMenu', openHub)
