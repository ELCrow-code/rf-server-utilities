-- FiveM Project: scan song folders and tell clients what is available
local AUDIO_EXT = {
    mp3 = true, ogg = true, wav = true, m4a = true,
    aac = true, flac = true, opus = true, weba = true,
}

local stations = {}

local function urlEncode(s)
    return (s:gsub('([^%w%-%._~])', function(c)
        return string.format('%%%02X', string.byte(c))
    end))
end

local function listFiles(folder)
    local path = GetResourcePath(GetCurrentResourceName()) .. '/html/songs/' .. folder
    local names = {}
    -- FiveM Project: list songs on both Windows and Linux (ZAP host)
    -- Quoted path so folders with [brackets] work on either OS
    -- FiveM Project: package.config is nil on some Linux FXServer builds, which
    -- crashed listFiles with "attempt to index a nil value (field 'config')".
    local isWindows = (os.getenv('OS') or ''):match('Windows') ~= nil
    if not isWindows and package and type(package.config) == 'string' then
        isWindows = package.config:sub(1, 1) == '\\'
    end
    local cmd
    if isWindows then
        path = path:gsub('/', '\\')
        cmd = 'cmd /d /c dir /b /a-d "' .. path .. '" 2>nul'
    else
        path = path:gsub('\\', '/')
        cmd = 'ls -1A "' .. path .. '" 2>/dev/null'
    end
    local ok, p = pcall(io.popen, cmd)
    if not ok or not p then return names end
    for line in p:lines() do
        if line and line ~= '' then
            names[#names + 1] = line
        end
    end
    p:close()
    return names
end

local function songSrc(folder, file)
    -- FiveM Project: path relative to html/index.html so CEF loads it from the
    -- cfx-nui origin. nui:// URLs were dropping playback after a couple of tracks.
    return ('songs/%s/%s'):format(folder, urlEncode(file))
end

local function prettyTitle(file)
    local name = file:gsub('%.[%w]+$', '')
    name = name:gsub('[_]+', ' ')
    name = name:gsub('%s+', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    return name
end

local function buildFolderStation(station)
    local songs, seen = {}, {}
    if station.songs then
        for s = 1, #station.songs do
            local entry = station.songs[s]
            if entry.url and entry.url ~= '' then
                songs[#songs + 1] = {
                    src = entry.url,
                    title = entry.title or 'Stream',
                    artist = entry.artist or station.defaultArtist or '',
                }
            elseif entry.file and entry.file ~= '' and station.folder then
                songs[#songs + 1] = {
                    src = songSrc(station.folder, entry.file),
                    title = entry.title or prettyTitle(entry.file),
                    artist = entry.artist or station.defaultArtist or '',
                }
                seen[entry.file:lower()] = true
            end
        end
    end
    if station.folder then
        local files = listFiles(station.folder)
        table.sort(files, function(a, b) return a:lower() < b:lower() end)
        for f = 1, #files do
            local file = files[f]
            local ext = file:match('%.([%w]+)$')
            if ext and AUDIO_EXT[ext:lower()] and not seen[file:lower()] then
                songs[#songs + 1] = {
                    src = songSrc(station.folder, file),
                    title = prettyTitle(file),
                    artist = station.defaultArtist or '',
                }
            end
        end
    end
    return {
        name = station.name or 'Station',
        description = station.description or '',
        folder = station.folder,
        songs = songs,
    }
end

local function buildStations()
    local built = {}
    local list = Config.CustomRadio and Config.CustomRadio.stations or {}
    local allSongs = {}
    for i = 1, #list do
        local st = buildFolderStation(list[i])
        built[#built + 1] = st
        for s = 1, #st.songs do
            allSongs[#allSongs + 1] = st.songs[s]
        end
    end
    -- FiveM Project: 2026-12-02 show only one playlist, Rank & File Radio, with every song
    if #built > 0 then
        -- FiveM Project: 2026-12-02 replace the separate playlists instead of adding one in front
        built = {
            {
                name = 'Rank & File Radio',
                description = 'Every track on the server',
                folder = nil,
                songs = allSongs,
            }
        }
    elseif #built == 0 then
        built[1] = {
            name = 'Rank & File Radio',
            description = 'Drop mp3s in html/songs/elcrow or html/songs/royaltyfree',
            folder = nil,
            songs = {},
        }
    end
    return built
end

local function refresh()
    stations = buildStations()
    TriggerClientEvent('fp_radio:stations', -1, stations)
    local total = 0
    for i = 1, #stations do
        total = total + #stations[i].songs
        print(('[fp_radio] %s: %d song(s)'):format(stations[i].name, #stations[i].songs))
    end
    if total == 0 then
        print('[fp_radio] No songs yet. Drop mp3s in html/songs/elcrow or html/songs/royaltyfree, then restart fp_radio.')
    end
end

CreateThread(function()
    -- FiveM Project: qbx_vehicleradio reads this. 'true' means GTA radio is
    -- allowed; per-player Streamer Mode is handled on the client.
    -- Config.VanillaRadio = false force-mutes GTA radio for everyone.
    SetConvarReplicated('fp_radio:vanilla', Config.VanillaRadio == false and 'false' or 'true')
    Wait(250)
    refresh()
end)

RegisterNetEvent('fp_radio:requestStations', function()
    TriggerClientEvent('fp_radio:stations', source, stations)
end)

-- FiveM Project: refresh the playlist after dropping files (still need to restart the resource so FiveM serves new files)
CreateThread(function()
    if not lib or not lib.addCommand then return end
    lib.addCommand('radiorefresh', {
        help = 'Reload custom radio song folders (admin). New files also need: restart fp_radio',
        restricted = 'group.admin',
    }, function(source)
        refresh()
        if source ~= 0 then
            exports.qbx_core:Notify(source, 'Radio playlists reloaded. If a new song is missing, restart fp_radio from txAdmin.', 'inform')
        end
    end)
end)
