--[[
    fp_discordlog - server only
    ===========================
    Posts script errors, crash-like player drops, and /report messages
    to a Discord webhook. The webhook URL is read from the server-only
    convar fp_discord_webhook (set in server.cfg). It is never sent to
    clients and is never printed to the console.
]]

-- FiveM Project: Discord error / report log

local CONVAR_NAME = 'fp_discord_webhook'

-- fingerprint -> last sent timestamp
local lastSent = {}
-- timestamps of recent sends, for the per-minute cap
local recentSends = {}
-- source -> last /report time
local lastReport = {}

local function now()
    return os.time()
end

local function getWebhook()
    local url = GetConvar(CONVAR_NAME, '')
    if type(url) ~= 'string' then return '' end
    url = url:gsub('^%s+', ''):gsub('%s+$', '')
    if url == '' or url == '""' then return '' end
    return url
end

local function trimText(text, maxLen)
    text = tostring(text or '')
    maxLen = tonumber(maxLen) or 1500
    if #text <= maxLen then return text end
    return text:sub(1, maxLen - 3) .. '...'
end

-- Remove FiveM color codes (^1, ^2, ...) and leftover backticks of junk.
local function stripColors(text)
    text = tostring(text or '')
    text = text:gsub('%^%d', '')
    text = text:gsub('\x1b%[[0-9;]*m', '')
    return text
end

local function containsIgnored(text)
    local low = text:lower()
    local list = Config.IgnoreContains or {}
    for i = 1, #list do
        local needle = tostring(list[i] or ''):lower()
        if needle ~= '' and low:find(needle, 1, true) then
            return true
        end
    end
    return false
end

local function isErrorLine(text)
    if text:find('SCRIPT ERROR', 1, true) then return true end
    local low = text:lower()
    if low:find('failed to', 1, true) then return true end
    -- "error" as its own word, not "0 errors" style noise only — still
    -- match SCRIPT ERROR (already handled) and messages like "error:".
    if low:find('%f[%w]error%f[%w]') then return true end
    return false
end

-- Channel is often "script:fp_radio". The message often has "@fp_radio/server.lua".
local function extractResource(channel, text)
    channel = tostring(channel or '')
    local fromChannel = channel:match('^script:(.+)$') or channel:match('^resources:([^:%s]+)')
    if fromChannel and fromChannel ~= '' and fromChannel ~= 'monitor' then
        return fromChannel
    end
    local fromText = tostring(text or ''):match('@([%w_%-]+)/')
    if fromText and fromText ~= '' then
        return fromText
    end
    if channel ~= '' and channel ~= 'citizen-server-impl' and channel ~= 'cmd' then
        return channel
    end
    return 'unknown'
end

local function fingerprint(kind, resource, text)
    local key = (kind or '') .. '|' .. (resource or '') .. '|' .. (text or '')
    key = key:gsub('%s+', ' ')
    if #key > 400 then key = key:sub(1, 400) end
    return key
end

local function underRateLimit()
    local t = now()
    local keep = {}
    for i = 1, #recentSends do
        if t - recentSends[i] < 60 then
            keep[#keep + 1] = recentSends[i]
        end
    end
    recentSends = keep
    local cap = tonumber(Config.MaxMessagesPerMinute) or 10
    return #recentSends < cap
end

local function alreadySent(key)
    local t = now()
    local window = (tonumber(Config.DedupeMinutes) or 10) * 60
    local last = lastSent[key]
    if last and (t - last) < window then
        return true
    end
    return false
end

local function markSent(key)
    lastSent[key] = now()
    recentSends[#recentSends + 1] = now()
end

---Post an embed. Never logs the webhook URL.
---@param title string
---@param description string
---@param color number
---@param fields table?
---@param dedupeKey string?
---@return boolean
local function postEmbed(title, description, color, fields, dedupeKey)
    local url = getWebhook()
    if url == '' then
        return false
    end
    if dedupeKey and alreadySent(dedupeKey) then
        return false
    end
    if not underRateLimit() then
        return false
    end
    if dedupeKey then
        markSent(dedupeKey)
    else
        recentSends[#recentSends + 1] = now()
    end

    local embed = {
        title = trimText(title, 250),
        description = trimText(description, Config.MaxTextLength or 1500),
        color = color or 15158332,
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        footer = { text = 'Rank & File' }, -- FiveM Project: 2026-12-01 — renamed to Rank & File
    }
    if fields and #fields > 0 then
        embed.fields = fields
    end

    local body = json.encode({
        username = 'Rank & File', -- FiveM Project: 2026-12-01 — renamed to Rank & File
        embeds = { embed },
    })

    PerformHttpRequest(url, function(status)
        if type(status) == 'number' and status >= 400 then
            -- Do not print the URL. A failed post must not feed the
            -- console listener (we skip our own resource name).
            print(('[fp_discordlog] Discord returned HTTP %s'):format(tostring(status)))
        end
    end, 'POST', body, { ['Content-Type'] = 'application/json' })
    return true
end

---------------------------------------------------------------------------
-- Script / resource errors from the server console
---------------------------------------------------------------------------

local function onConsole(channel, message)
    if Config.LogScriptErrors == false then return end
    message = stripColors(message or '')
    channel = tostring(channel or '')
    if channel == 'script:fp_discordlog' or channel:find('fp_discordlog', 1, true) then
        return
    end
    if message == '' then return end
    if containsIgnored(message) then return end
    if not isErrorLine(message) then return end

    local resource = extractResource(channel, message)
    if resource == 'fp_discordlog' then return end

    local key = fingerprint('error', resource, message)
    postEmbed(
        'Script error',
        trimText(message, Config.MaxTextLength or 1500),
        Config.ColorErrors or 15158332,
        {
            { name = 'Resource', value = trimText(resource, 200), inline = true },
            { name = 'Channel', value = trimText(channel ~= '' and channel or 'console', 200), inline = true },
        },
        key
    )
end

local function attachConsoleListener()
    if type(RegisterConsoleListener) ~= 'function' then
        print('[fp_discordlog] RegisterConsoleListener is not available on this FXServer. Server script errors will not be forwarded.')
        return
    end
    local ok, err = pcall(RegisterConsoleListener, onConsole)
    if not ok then
        print(('[fp_discordlog] Could not attach the console listener: %s'):format(tostring(err)))
    end
end

---------------------------------------------------------------------------
-- Crash-like player drops
---------------------------------------------------------------------------

AddEventHandler('playerDropped', function(reason)
    if Config.LogPlayerCrashes == false then return end
    local src = source
    reason = stripColors(tostring(reason or ''))
    local low = reason:lower()
    if not (low:find('crash', 1, true) or low:find('timed out', 1, true)) then
        return
    end
    local name = GetPlayerName(src) or 'unknown'
    local cid = 'unknown'
    local ok, player = pcall(function()
        return exports.qbx_core:GetPlayer(src)
    end)
    if ok and player and player.PlayerData and player.PlayerData.citizenid then
        cid = tostring(player.PlayerData.citizenid)
    end
    local key = fingerprint('drop', name, reason)
    postEmbed(
        'Player drop (crash or timeout)',
        trimText(reason, Config.MaxTextLength or 1500),
        Config.ColorCrashes or 15105570,
        {
            { name = 'Player', value = trimText(name, 200), inline = true },
            { name = 'Server ID', value = tostring(src), inline = true },
            { name = 'Citizen ID', value = trimText(cid, 200), inline = true },
        },
        key
    )
end)

---------------------------------------------------------------------------
-- /report
---------------------------------------------------------------------------

local function notify(src, message, nType)
    if src < 1 then return end
    if lib and lib.notify then
        lib.notify(src, {
            title = 'Report',
            description = message,
            type = nType or 'inform',
        })
        return
    end
    if GetResourceState('qbx_core') == 'started' then
        exports.qbx_core:Notify(src, message, nType or 'inform')
    end
end

local function registerReportCommand()
    if not lib or not lib.addCommand then
        print('[fp_discordlog] ox_lib addCommand is not available. /report was not registered.')
        return
    end
    lib.addCommand('report', {
        help = 'Send a report to the server staff Discord',
        params = {
            { name = 'text', type = 'longString', help = 'What happened, in your own words' },
        },
    }, function(source, args)
        if Config.EnableReports == false then
            notify(source, 'Reports are turned off right now.', 'error')
            return
        end
        if getWebhook() == '' then
            notify(source, 'Reports are not set up yet.', 'error')
            return
        end
        local text = args and args.text or ''
        text = tostring(text):gsub('^%s+', ''):gsub('%s+$', '')
        if text == '' then
            notify(source, 'Type /report and then a short message.', 'error')
            return
        end
        local cooldown = tonumber(Config.ReportCooldownSeconds) or 60
        local last = lastReport[source]
        local t = now()
        if last and (t - last) < cooldown then
            local left = cooldown - (t - last)
            notify(source, ('Please wait %s more seconds before sending another report.'):format(tostring(left)), 'error')
            return
        end

        local name = GetPlayerName(source) or 'unknown'
        local cid = 'unknown'
        local ok, player = pcall(function()
            return exports.qbx_core:GetPlayer(source)
        end)
        if ok and player and player.PlayerData and player.PlayerData.citizenid then
            cid = tostring(player.PlayerData.citizenid)
        end
        local coordsText = 'unknown'
        local ped = GetPlayerPed(source)
        if ped and ped ~= 0 then
            local c = GetEntityCoords(ped)
            coordsText = ('%.2f, %.2f, %.2f'):format(c.x + 0.0, c.y + 0.0, c.z + 0.0)
        end

        -- Reports are not deduped against each other (different players /
        -- different messages should all go through), but they still share
        -- the per-minute cap.
        local sent = postEmbed(
            'Player report',
            trimText(text, Config.MaxTextLength or 1500),
            Config.ColorReports or 3447003,
            {
                { name = 'Player', value = trimText(name, 200), inline = true },
                { name = 'Server ID', value = tostring(source), inline = true },
                { name = 'Citizen ID', value = trimText(cid, 200), inline = true },
                { name = 'Coords', value = coordsText, inline = false },
            },
            nil
        )
        if sent then
            lastReport[source] = t
            notify(source, 'Your report was sent. Thank you.', 'success')
        else
            notify(source, 'Your report could not be sent right now. Please try again in a minute.', 'error')
        end
    end)
end

AddEventHandler('playerDropped', function()
    lastReport[source] = nil
end)

CreateThread(function()
    attachConsoleListener()
    registerReportCommand()
    if getWebhook() == '' then
        print('[fp_discordlog] Ready, but fp_discord_webhook is not set. Add it to server.cfg (server-only convar) and Restart, or set it in the Live Console and restart fp_discordlog.')
    else
        print('[fp_discordlog] Ready. /report, crash drops, and script errors will go to Discord.')
    end
end)
