-- FiveM Project: client for the player /help menu

local function playerMatchesJobs(filter)
    if not filter then return true end
    if GetResourceState('qbx_core') ~= 'started' then return false end
    local data = exports.qbx_core:GetPlayerData()
    if not data or not data.job then return false end
    local name = data.job.name
    local typ = data.job.type
    if filter.types then
        for i = 1, #filter.types do
            if typ == filter.types[i] then return true end
        end
    end
    if filter.names then
        for i = 1, #filter.names do
            if name == filter.names[i] then return true end
        end
    end
    return false
end

local function entryTitle(entry)
    local bits = {}
    if entry.command and entry.command ~= '' then
        bits[#bits + 1] = '/' .. entry.command
    end
    if entry.key and entry.key ~= '' then
        bits[#bits + 1] = entry.key
    end
    if #bits == 0 then
        return entry.description or 'Info'
    end
    return table.concat(bits, '   ·   ')
end

local function openHelpMenu()
    local categories = Config.Categories or {}
    local rootOptions = {}

    for c = 1, #categories do
        local cat = categories[c]
        if playerMatchesJobs(cat.jobs) then
            local menuId = 'fp_help_cat_' .. (cat.id or tostring(c))
            local options = {}
            local entries = cat.entries or {}
            for e = 1, #entries do
                local entry = entries[e]
                if playerMatchesJobs(entry.jobs) then
                    options[#options + 1] = {
                        title = entryTitle(entry),
                        description = entry.description or '',
                        icon = entry.icon or 'angle-right',
                        onSelect = function()
                            if entry.run and entry.command and entry.command ~= '' then
                                ExecuteCommand(entry.command)
                            end
                        end,
                    }
                end
            end

            lib.registerContext({
                id = menuId,
                title = cat.title or 'Commands',
                menu = 'fp_help_root',
                options = options,
            })

            rootOptions[#rootOptions + 1] = {
                title = cat.title or 'Commands',
                description = ('%s items'):format(#options),
                icon = cat.icon or 'list',
                arrow = true,
                menu = menuId,
            }
        end
    end

    local options = {
        {
            title = Config.MenuSubtitle or 'Player commands and keys. Admin commands are not listed.',
            icon = 'circle-info',
            disabled = true,
        },
    }
    for i = 1, #rootOptions do
        options[#options + 1] = rootOptions[i]
    end

    lib.registerContext({
        id = 'fp_help_root',
        title = Config.MenuTitle or 'Player help',
        options = options,
    })
    lib.showContext('fp_help_root')
end

RegisterNetEvent('fp_help:client:open', function()
    openHelpMenu()
end)

CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/help', 'Open a list of player commands and keybinds')
    TriggerEvent('chat:addSuggestion', '/commands', 'Open a list of player commands and keybinds (same as /help)')
end)
