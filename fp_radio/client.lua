-- FiveM Project: GTA vanilla radio on by default, plus Rank & File Radio
-- and a per-player Streamer Mode.
--
-- Rank & File Radio uses GTA's empty Self Radio slot (RADIO_19_USER) on the
-- radio wheel, renamed with AddTextEntry, and plays drop-in mp3s through
-- an NUI audio player when that station is selected. A true custom station
-- made of GTA .awc / .rel audio data would need converted game files and
-- would break the easy drop-in folders, so this hybrid is the reliable
-- choice. If the wheel slot is not selectable on a given client, /radio
-- still mutes vanilla radio for that player and plays through NUI;
-- switching back restores GTA radio.

local NEST_STATION = 'RADIO_19_USER'

local stations = {}
local currentStation = 1
local currentTrack = 0
local playing = false
local volume = 0.35
local inVehicle = false
local failStreak = 0
local nestEnabled = true
local streamerMode = false
local nestSoftTuned = false
local softTuneAtStation = nil
local notifiedEmpty = false
local lastTunedNest = false
local playGen = 0
local loadDeadline = 0
local advanceDeadline = 0

local RADIO_STATIONS = {
    'RADIO_01_CLASS_ROCK', 'RADIO_02_POP', 'RADIO_03_HIPHOP_NEW', 'RADIO_04_PUNK',
    'RADIO_05_TALK_01', 'RADIO_06_COUNTRY', 'RADIO_07_DANCE_01', 'RADIO_08_MEXICAN',
    'RADIO_09_HIPHOP_OLD', 'RADIO_11_TALK_02', 'RADIO_12_REGGAE', 'RADIO_13_JAZZ',
    'RADIO_14_DANCE_02', 'RADIO_15_MOTOWN', 'RADIO_16_SILVERLAKE', 'RADIO_17_FUNK',
    'RADIO_18_90S_ROCK', 'RADIO_19_USER', 'RADIO_20_THELAB', 'RADIO_21_DLC_XM17',
    'RADIO_22_DLC_BATTLE_MIX1_RADIO', 'RADIO_23_DLC_XM19_RADIO', 'RADIO_27_DLC_PRHEI4',
    'RADIO_34_DLC_HEI4_KULT', 'RADIO_35_DLC_HEI4_MLR', 'RADIO_36_AUDIOPLAYER',
    'RADIO_37_MOTOMAMI',
    -- Hidden stations used by clubs, casinos, stores and interiors
    'HIDDEN_RADIO_01_CLASS_ROCK', 'HIDDEN_RADIO_02_POP', 'HIDDEN_RADIO_03_HIPHOP_NEW',
    'HIDDEN_RADIO_04_PUNK', 'HIDDEN_RADIO_06_COUNTRY', 'HIDDEN_RADIO_07_DANCE_01',
    'HIDDEN_RADIO_09_HIPHOP_OLD', 'HIDDEN_RADIO_12_REGGAE', 'HIDDEN_RADIO_13_JAZZ',
    'HIDDEN_RADIO_15_MOTOWN', 'HIDDEN_RADIO_16_SILVERLAKE', 'HIDDEN_RADIO_17_FUNK',
    'HIDDEN_RADIO_ADVERTS', 'HIDDEN_RADIO_AMBIENT_TV_NEWS', 'HIDDEN_RADIO_ARCADE_EDM',
    'HIDDEN_RADIO_ARCADE_MIRROR_PARK', 'HIDDEN_RADIO_ARCADE_POP', 'HIDDEN_RADIO_ARCADE_WWFM',
    'HIDDEN_RADIO_ASTU_FUNK', 'HIDDEN_RADIO_BIKER_CLASSIC_ROCK', 'HIDDEN_RADIO_BIKER_HIPHOP',
    'HIDDEN_RADIO_BIKER_MODERN_ROCK', 'HIDDEN_RADIO_CASINO', 'HIDDEN_RADIO_CASINO_PENTHOUSE_P',
    'HIDDEN_RADIO_IFRUIT', 'HIDDEN_RADIO_MLR', 'HIDDEN_RADIO_THE_LAB', 'HIDDEN_RADIO_TUNER',
    'HIDDEN_RADIO_TUNER_TEST',
}

-- Well-known GTA emitters that play the soundtrack in clubs, shops and the casino
local EMITTERS = {
    'LOS_SANTOS_VANILLA_UNICORN_01_STAGE',
    'LOS_SANTOS_VANILLA_UNICORN_02_BACK_ROOM',
    'LOS_SANTOS_VANILLA_UNICORN_03_BACK_ROOM',
    'se_ba_int_02_ba_workshop_radio',
    'se_ba_int_02_ba_dj1', 'se_ba_int_02_ba_dj2', 'se_ba_int_02_ba_dj3', 'se_ba_int_02_ba_dj4',
    'se_ba_int_03_ba_garage_radio',
    'se_ba_dlc_int_01_bars',
    'SE_BA_DLC_INT_01_ENTRY_HALL',
    'SE_BA_DLC_INT_01_REAR_LOUNGE',
    'SE_BA_DLC_INT_01_BOWSLING',
    'SE_BA_DLC_INT_01_MAIN_AREA',
    'SE_BA_DLC_INT_01_MAIN_AREA_2',
    'SE_BA_DLC_INT_01_BAR',
    'SE_BA_DLC_INT_01_BAR_2',
    'se_vw_dlc_casino_apart_apart_arcade_room_radio',
    'se_vw_dlc_casino_apart_apart_default_room_radio',
    'se_vw_dlc_casino_apart_apart_lounge_room_radio',
    'se_vw_dlc_casino_apart_apart_party_room_radio',
    'se_vw_dlc_casino_exterior_terrace_bar',
    'se_vw_dlc_casino_main_rm_lounge_radio',
    'se_vw_dlc_casino_main_rm_slotgamemachine_radio',
    'se_vw_dlc_casino_main_rm_tablegames_radio',
    'se_vw_dlc_casino_main_rm_betting_radio',
    'se_vw_dlc_casino_main_rm_gamingfloor_radio',
    'se_vw_dlc_casino_main_rm_walla',
    'SE_DLC_AW_Arena_Crowd_Background',
    'SE_DLC_AW_yy_Club_01',
    'SE_DLC_AW_yy_Club_02',
    'SE_DLC_AW_yy_Club_03',
    'SE_DLC_APT_Yacht_Bedroom',
    'SE_DLC_APT_Yacht_Exterior_01',
    'SE_DLC_APT_Yacht_Exterior_02',
    'SE_DLC_APT_Yacht_Exterior_03',
    'SE_DLC_APT_Yacht_Exterior_04',
    'SE_AMMUNATION_CYPRESS_FLATS_GUN_RANGE',
    'SE_AMMUNATION_HAWICK',
    'SE_AMMUNATION_LA_MESA',
    'SE_AMMUNATION_PILLBOX_HILL',
    'SE_AMMUNATION_PLEASURE_PIER',
    'SE_COUNTRY_SA_DELTA_BOAT_RADIO',
    'LOS_SANTOS_RESTAURANT_01',
    'LOS_SANTOS_RESTAURANT_02',
    'SE_LOS_SANTOS_EPSILONISM_BUILDING_01',
    'SE_script_mic_tvs',
}

local function notify(msg, kind)
    exports.qbx_core:Notify(msg, kind or 'inform')
end

local function serverForcesStreamer()
    return Config.VanillaRadio == false
end

local function streamerActive()
    return streamerMode or serverForcesStreamer()
end

local function nestAvailable()
    return nestEnabled and Config.CustomRadio and Config.CustomRadio.enabled ~= false
end

local function nui(payload)
    SendNUIMessage(payload)
end

local function isHiddenStation(name)
    return type(name) == 'string' and name:sub(1, 13) == 'HIDDEN_RADIO'
end

local function nameNestStation()
    -- FiveM Project: 2026-12-01 — renamed player-visible text to Rank & File
    AddTextEntry('RADIO_19_USER', 'Rank & File Radio')
    AddTextEntry('RADIO_19_USER_N', 'Rank & File Radio')
end

local function currentVehicle()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then return 0 end
    return GetVehiclePedIsIn(ped, false)
end

local function stationName()
    local name = GetPlayerRadioStationName()
    if not name or name == '' then return 'OFF' end
    return name
end

local function setEmitters(enabled)
    for i = 1, #EMITTERS do
        SetStaticEmitterEnabled(EMITTERS[i], enabled)
        if not enabled then
            pcall(SetEmitterRadioStation, EMITTERS[i], 'OFF')
        end
    end
end

-- Mutes native GTA radio audio (used while Nest NUI is playing, and
-- in Streamer Mode). NUI HTML5 audio is not affected by this scene.
local function setNativeRadioMuted(mute)
    if mute then
        SetAudioFlag('DisableFlightMusic', true)
        SetAudioFlag('WantedMusicDisabled', true)
        if not IsAudioSceneActive('DLC_MPHEIST_TRANSITION_TO_APT_FADE_IN_RADIO_SCENE') then
            StartAudioScene('DLC_MPHEIST_TRANSITION_TO_APT_FADE_IN_RADIO_SCENE')
        end
        if IsAudioSceneActive('DLC_VW_Casino_General') then
            StopAudioScene('DLC_VW_Casino_General')
        end
    else
        SetAudioFlag('DisableFlightMusic', false)
        SetAudioFlag('WantedMusicDisabled', false)
        if IsAudioSceneActive('DLC_MPHEIST_TRANSITION_TO_APT_FADE_IN_RADIO_SCENE') then
            StopAudioScene('DLC_MPHEIST_TRANSITION_TO_APT_FADE_IN_RADIO_SCENE')
        end
    end
end

local function applyStationVisibility()
    nameNestStation()
    local showNest = nestAvailable()
    SetRadioStationIsVisible(NEST_STATION, showNest)
    LockRadioStation(NEST_STATION, not showNest)
    pcall(SetRadioStationDisabled, NEST_STATION, not showNest)
    pcall(SetRadioStationMusicOnly, NEST_STATION, true)

    local allowVanilla = not streamerActive()

    local function applyOne(name)
        if not name or name == '' or name == 'OFF' or name == NEST_STATION then return end
        if allowVanilla then
            LockRadioStation(name, false)
            pcall(SetRadioStationDisabled, name, false)
            -- Do not force hidden club/casino stations onto the car wheel
            if isHiddenStation(name) then
                SetRadioStationIsVisible(name, false)
            else
                SetRadioStationIsVisible(name, true)
            end
        else
            LockRadioStation(name, true)
            SetRadioStationIsVisible(name, false)
            pcall(SetRadioStationDisabled, name, true)
        end
    end

    for i = 1, #RADIO_STATIONS do
        applyOne(RADIO_STATIONS[i])
    end
    for i = 0, 40 do
        applyOne(GetRadioStationName(i))
    end
end

local function applyAmbient()
    local muteAmbient = streamerActive() and Config.MuteAmbientMusic ~= false
    if muteAmbient then
        setEmitters(false)
        setNativeRadioMuted(true)
    else
        setEmitters(true)
        if not lastTunedNest then
            setNativeRadioMuted(false)
        end
    end
end

local function saveSettings()
    -- FiveM Project: per-player settings, client KVP
    SetResourceKvp('fp_radio:nest', nestEnabled and '1' or '0')
    SetResourceKvp('fp_radio:streamer', streamerMode and '1' or '0')
    SetResourceKvp('fp_radio:volume', tostring(volume))
    SetResourceKvp('fp_radio:playlist', tostring(currentStation))
end

local function loadSettings()
    local n = GetResourceKvpString('fp_radio:nest')
    if n == '0' or n == 'false' then
        nestEnabled = false
    elseif n == '1' or n == 'true' then
        nestEnabled = true
    end

    local s = GetResourceKvpString('fp_radio:streamer')
    if s == '1' or s == 'true' then
        streamerMode = true
    elseif s == '0' or s == 'false' then
        streamerMode = false
    end

    local vol = GetResourceKvpString('fp_radio:volume')
    if vol and vol ~= '' then
        volume = math.max(0.0, math.min(1.0, tonumber(vol) or volume))
    else
        local savedVol = GetResourceKvpFloat('fp_radio:volume')
        if savedVol and savedVol > 0.0 then
            volume = math.max(0.0, math.min(1.0, savedVol))
        elseif Config.CustomRadio and Config.CustomRadio.defaultVolume then
            volume = Config.CustomRadio.defaultVolume
        end
    end

    local pl = GetResourceKvpString('fp_radio:playlist')
    if pl and tonumber(pl) and tonumber(pl) > 0 then
        currentStation = tonumber(pl)
        currentTrack = 1
    else
        local savedSt = GetResourceKvpInt('fp_radio:station')
        if savedSt and savedSt > 0 then
            currentStation = savedSt
            currentTrack = 1
        end
    end
end

local function syncXsound(want)
    if GetResourceState('xsound') ~= 'started' then return end
    local ok, current = pcall(function()
        return exports.xsound:isPlayerInStreamerMode()
    end)
    if not ok then return end
    local now = current and true or false
    local target = want and true or false
    if now ~= target then
        ExecuteCommand('streamermode')
    end
end

local function isTunedToNest()
    if not inVehicle or not nestAvailable() then return false end
    local st = stationName()
    if st == NEST_STATION then
        nestSoftTuned = false
        softTuneAtStation = nil
        return true
    end
    if nestSoftTuned then
        -- Player moved the wheel to a different station: leave Nest
        if st ~= softTuneAtStation then
            nestSoftTuned = false
            softTuneAtStation = nil
            return false
        end
        return true
    end
    return false
end

local function currentSong()
    local st = stations[currentStation]
    if not st or not st.songs or not st.songs[currentTrack] then return nil, st end
    return st.songs[currentTrack], st
end

local function stopPlayback()
    playing = false
    loadDeadline = 0
    advanceDeadline = 0
    playGen = playGen + 1
    nui({ action = 'stop' })
end

local function totalSongs()
    local n = 0
    for i = 1, #stations do
        n = n + #(stations[i].songs or {})
    end
    return n
end

local function firstStationWithSongs()
    for i = 1, #stations do
        if stations[i].songs and #stations[i].songs > 0 then
            return i
        end
    end
    return 0
end

local function playCurrent()
    local song, st = currentSong()
    if not song then
        stopPlayback()
        return
    end
    if not inVehicle then
        stopPlayback()
        return
    end
    playGen = playGen + 1
    loadDeadline = GetGameTimer() + 12000
    advanceDeadline = 0
    playing = true
    nui({
        action = 'play',
        src = song.src,
        volume = volume,
        gen = playGen,
    })
    local label = song.title or 'Unknown'
    if song.artist and song.artist ~= '' then
        label = song.artist .. ' — ' .. label
    end
    local stName = (st and st.name) or 'Rank & File Radio'
    notify(('Rank & File Radio: %s  (%s)'):format(label, stName), 'inform')
end

local function startRadio()
    if not nestAvailable() or not inVehicle then return end
    if totalSongs() == 0 then
        stopPlayback()
        if not notifiedEmpty then
            notifiedEmpty = true
            notify('No songs yet', 'error')
        end
        return
    end
    if currentStation == 0 or not stations[currentStation] or not stations[currentStation].songs or #stations[currentStation].songs == 0 then
        currentStation = firstStationWithSongs()
        currentTrack = 1
        saveSettings()
    end
    if currentStation == 0 then
        stopPlayback()
        if not notifiedEmpty then
            notifiedEmpty = true
            notify('No songs yet', 'error')
        end
        return
    end
    if currentTrack < 1 then currentTrack = 1 end
    playCurrent()
end

local function nextTrack(dir)
    dir = dir or 1
    local st = stations[currentStation]
    if not st or not st.songs or #st.songs == 0 then
        currentStation = firstStationWithSongs()
        currentTrack = 1
        if currentStation == 0 then
            stopPlayback()
            if not notifiedEmpty then
                notifiedEmpty = true
                notify('No songs yet', 'error')
            end
            return
        end
        playCurrent()
        return
    end
    currentTrack = currentTrack + dir
    if currentTrack > #st.songs then currentTrack = 1 end
    if currentTrack < 1 then currentTrack = #st.songs end
    playCurrent()
end

local function setPlaylist(index)
    if not stations[index] or not stations[index].songs or #stations[index].songs == 0 then
        notify('No songs yet', 'error')
        return
    end
    currentStation = index
    currentTrack = 1
    saveSettings()
    if inVehicle and nestAvailable() then
        -- Tune to Nest and play this playlist
        local veh = currentVehicle()
        if veh ~= 0 then
            SetVehicleRadioEnabled(veh, true)
            SetVehRadioStation(veh, NEST_STATION)
            SetRadioToStationName(NEST_STATION)
        end
        playCurrent()
    else
        notify(('Playlist set to %s. Get in a car and tune to Rank & File Radio.'):format(stations[index].name), 'inform')
    end
end

local function tuneToNest()
    if not inVehicle then
        notify('Get in a vehicle to play Rank & File Radio.', 'error')
        return
    end
    if not nestAvailable() then
        notify('Rank & File Radio is turned off. Open /radio to enable it.', 'inform')
        return
    end
    local veh = currentVehicle()
    if veh ~= 0 then
        SetVehicleRadioEnabled(veh, true)
        SetUserRadioControlEnabled(true)
        SetVehRadioStation(veh, NEST_STATION)
        SetRadioToStationName(NEST_STATION)
    end
    SetTimeout(150, function()
        if stationName() == NEST_STATION then
            nestSoftTuned = false
            softTuneAtStation = nil
        else
            -- Wheel slot was not selectable; play through NUI anyway
            nestSoftTuned = true
            softTuneAtStation = stationName()
        end
        startRadio()
    end)
end

local function backToGta()
    nestSoftTuned = false
    softTuneAtStation = nil
    notifiedEmpty = false
    lastTunedNest = false
    stopPlayback()
    if not streamerActive() then
        setNativeRadioMuted(false)
    end
    local veh = currentVehicle()
    if veh ~= 0 then
        SetVehicleRadioEnabled(veh, true)
        SetUserRadioControlEnabled(true)
        if streamerActive() then
            -- Streamer Mode: no GTA stations, just turn the radio off
            SetVehRadioStation(veh, 'OFF')
            notify('Rank & File Radio off. Streamer mode is on, so GTA radio stays muted.', 'inform')
            return
        end
        if stationName() == NEST_STATION then
            SetVehRadioStation(veh, 'RADIO_01_CLASS_ROCK')
        end
    end
    notify('GTA radio on.', 'inform')
end

local function kickOffVanillaIfNeeded()
    if not streamerActive() or not inVehicle then return end
    local st = stationName()
    if st ~= 'OFF' and st ~= NEST_STATION and not nestSoftTuned then
        local veh = currentVehicle()
        if veh ~= 0 then
            if nestAvailable() then
                SetVehRadioStation(veh, NEST_STATION)
                SetRadioToStationName(NEST_STATION)
            else
                SetVehRadioStation(veh, 'OFF')
            end
        end
    end
end

local function setNestEnabled(on)
    nestEnabled = on and true or false
    saveSettings()
    if not nestEnabled then
        nestSoftTuned = false
        softTuneAtStation = nil
        notifiedEmpty = false
        lastTunedNest = false
        stopPlayback()
        local veh = currentVehicle()
        if veh ~= 0 and stationName() == NEST_STATION then
            if streamerActive() then
                SetVehRadioStation(veh, 'OFF')
            else
                SetVehRadioStation(veh, 'RADIO_01_CLASS_ROCK')
            end
        end
        if not streamerActive() then
            setNativeRadioMuted(false)
        end
    end
    applyStationVisibility()
    applyAmbient()
    notify(nestEnabled and 'Rank & File Radio is on.' or 'Rank & File Radio is off.', 'inform')
end

local function setStreamerMode(on, fromXsound)
    streamerMode = on and true or false
    saveSettings()
    applyStationVisibility()
    if streamerMode then
        kickOffVanillaIfNeeded()
        setNativeRadioMuted(true)
        if Config.MuteAmbientMusic ~= false then
            setEmitters(false)
        end
        notify('Streamer mode on. GTA radio is muted. Only Rank & File Radio can play.', 'inform')
    else
        if not lastTunedNest and not nestSoftTuned then
            setNativeRadioMuted(false)
        end
        setEmitters(true)
        notify('Streamer mode off. GTA radio is back.', 'inform')
    end
    applyAmbient()
    if not fromXsound then
        syncXsound(streamerMode)
    end
end

RegisterNetEvent('fp_radio:stations', function(list)
    stations = list or {}
    if currentStation > #stations then
        currentStation = firstStationWithSongs()
        currentTrack = 1
        saveSettings()
    end
    if playing then
        playCurrent()
    end
end)

-- FiveM Project: ignore stale NUI events from a previous track
local function isCurrentGen(data)
    local gen = tonumber(data and data.gen)
    if not gen then return true end
    return gen == playGen
end

local function scheduleAdvance(duration)
    duration = tonumber(duration)
    if duration and duration > 0 and duration < 86400 then
        advanceDeadline = GetGameTimer() + math.floor(duration * 1000) + 1500
    end
end

local function skipFailedTrack()
    if not playing then return end
    failStreak = failStreak + 1
    local st = stations[currentStation]
    local max = (st and st.songs and #st.songs) or 1
    if failStreak >= max then
        stopPlayback()
        failStreak = 0
        notify('No tracks on this station could be played.', 'error')
        return
    end
    notify('A radio track failed to play. Skipping to the next one.', 'error')
    nextTrack(1)
end

RegisterNUICallback('ended', function(data, cb)
    cb('ok')
    if not isCurrentGen(data) then return end
    failStreak = 0
    loadDeadline = 0
    advanceDeadline = 0
    if playing then
        nextTrack(1)
    end
end)

RegisterNUICallback('playing', function(data, cb)
    cb('ok')
    if not isCurrentGen(data) then return end
    failStreak = 0
    loadDeadline = 0
    scheduleAdvance(data and data.duration)
end)

RegisterNUICallback('metadata', function(data, cb)
    cb('ok')
    if not isCurrentGen(data) then return end
    scheduleAdvance(data and data.duration)
end)

RegisterNUICallback('error', function(data, cb)
    cb('ok')
    if not isCurrentGen(data) then return end
    loadDeadline = 0
    advanceDeadline = 0
    skipFailedTrack()
end)

local function volumeLabel()
    return ('Volume: %d%%'):format(math.floor(volume * 100 + 0.5))
end

local function nowPlayingLabel()
    if totalSongs() == 0 then
        return 'No songs yet'
    end
    if playing then
        local song, st = currentSong()
        if song then
            local label = song.title or 'Unknown'
            if song.artist and song.artist ~= '' then
                label = song.artist .. ' — ' .. label
            end
            return ('Now playing: %s (%s)'):format(label, (st and st.name) or 'Rank & File Radio')
        end
    end
    if isTunedToNest() then
        return 'Tuned to Rank & File Radio'
    end
    return 'Tune to Rank & File Radio on the wheel, or pick it below'
end

local function openMenu()
    local options = {}

    options[#options + 1] = {
        title = nowPlayingLabel(),
        description = nestAvailable() and 'Rank & File Radio is enabled' or 'Rank & File Radio is turned off',
        icon = 'circle-info',
        disabled = true,
    }

    options[#options + 1] = {
        title = nestEnabled and 'Rank & File Radio: On' or 'Rank & File Radio: Off',
        description = 'Show Rank & File Radio on the radio wheel and allow it to play',
        icon = nestEnabled and 'toggle-on' or 'toggle-off',
        checked = nestEnabled,
        onSelect = function()
            setNestEnabled(not nestEnabled)
            openMenu()
        end,
    }

    options[#options + 1] = {
        title = streamerMode and 'Streamer mode: On' or 'Streamer mode: Off',
        description = 'Mute GTA radio (and boombox music) for you. Only Rank & File Radio can play. Saved for you.',
        icon = streamerMode and 'toggle-on' or 'toggle-off',
        checked = streamerMode,
        onSelect = function()
            setStreamerMode(not streamerMode, false)
            openMenu()
        end,
    }

    if serverForcesStreamer() then
        options[#options + 1] = {
            title = 'GTA radio is force-muted on this server',
            description = 'Config.VanillaRadio is false. Streamer Mode stays in effect for everyone.',
            icon = 'circle-exclamation',
            disabled = true,
        }
    end

    options[#options + 1] = {
        title = 'Tune to Rank & File Radio',
        description = inVehicle and 'Select the Rank & File station and start playing' or 'Get in a vehicle first',
        icon = 'play',
        disabled = not nestAvailable() or not inVehicle,
        onSelect = function()
            tuneToNest()
        end,
    }

    options[#options + 1] = {
        title = 'Back to GTA radio',
        description = streamerActive() and 'Streamer mode is on, so GTA stations stay muted' or 'Stop Rank & File Radio and restore GTA stations',
        icon = 'arrow-rotate-left',
        disabled = not inVehicle,
        onSelect = function()
            backToGta()
        end,
    }

    if #stations > 0 then
        for i = 1, #stations do
            local st = stations[i]
            local n = st.songs and #st.songs or 0
            local desc
            if n == 0 then
                desc = 'No songs yet — drop mp3s in this playlist\'s folder'
            elseif currentStation == i and playing then
                local song = st.songs[currentTrack]
                desc = 'Now playing: ' .. ((song and song.title) or 'Unknown')
            else
                desc = n .. (n == 1 and ' song' or ' songs')
            end
            options[#options + 1] = {
                title = 'Playlist: ' .. (st.name or ('Station ' .. i)),
                description = desc,
                icon = (currentStation == i and playing) and 'volume-high' or 'radio',
                disabled = n == 0 or not nestAvailable(),
                onSelect = function()
                    setPlaylist(i)
                end,
            }
        end
    else
        options[#options + 1] = {
            title = 'No songs yet',
            description = 'Drop mp3s in resources/[music]/fp_radio/html/songs/elcrow or royaltyfree, then restart fp_radio.',
            disabled = true,
            icon = 'circle-info',
        }
    end

    options[#options + 1] = {
        title = 'Next track',
        icon = 'forward',
        disabled = not playing,
        onSelect = function() nextTrack(1) end,
    }
    options[#options + 1] = {
        title = 'Previous track',
        icon = 'backward',
        disabled = not playing,
        onSelect = function() nextTrack(-1) end,
    }
    options[#options + 1] = {
        title = volumeLabel(),
        description = 'Click to set Rank & File Radio volume (0 to 100). Saved for you.',
        icon = 'sliders',
        onSelect = function()
            local input = lib.inputDialog('Rank & File Radio volume', {
                { type = 'slider', label = 'Volume', min = 0, max = 100, default = math.floor(volume * 100 + 0.5) },
            })
            if not input or input[1] == nil then
                openMenu()
                return
            end
            volume = math.max(0.0, math.min(1.0, (tonumber(input[1]) or 0) / 100.0))
            saveSettings()
            nui({ action = 'volume', volume = volume })
            notify(('Rank & File Radio volume: %d%%'):format(math.floor(volume * 100 + 0.5)), 'inform')
            openMenu()
        end,
    }

    lib.registerContext({
        id = 'fp_radio_menu',
        title = 'Rank & File Radio',
        options = options,
    })
    lib.showContext('fp_radio_menu')
end

RegisterCommand('radio', function()
    openMenu()
end, false)

RegisterCommand('nestradio', function()
    openMenu()
end, false)

RegisterCommand('radionext', function()
    if not nestAvailable() then
        notify('Rank & File Radio is turned off. Open /radio to enable it.', 'inform')
        return
    end
    if not inVehicle then
        notify('Get in a vehicle to play Rank & File Radio.', 'error')
        return
    end
    if totalSongs() == 0 then
        notify('No songs yet', 'error')
        return
    end
    if not isTunedToNest() then
        tuneToNest()
        return
    end
    nextTrack(1)
end, false)

RegisterCommand('radioprev', function()
    if not nestAvailable() then
        notify('Rank & File Radio is turned off. Open /radio to enable it.', 'inform')
        return
    end
    if not inVehicle then
        notify('Get in a vehicle to play Rank & File Radio.', 'error')
        return
    end
    if totalSongs() == 0 then
        notify('No songs yet', 'error')
        return
    end
    if not isTunedToNest() then
        tuneToNest()
        return
    end
    nextTrack(-1)
end, false)

local menuKey = (Config.CustomRadio and Config.CustomRadio.menuKey) or 'F4'
RegisterKeyMapping('radio', 'Rank & File Radio Menu', 'keyboard', menuKey)
RegisterKeyMapping('radionext', 'Rank & File Radio: next track', 'keyboard', '')
RegisterKeyMapping('radioprev', 'Rank & File Radio: previous track', 'keyboard', '')

TriggerEvent('chat:addSuggestion', '/radio', 'Open Rank & File Radio settings (station, streamer mode, volume)')
TriggerEvent('chat:addSuggestion', '/nestradio', 'Open Rank & File Radio settings (same as /radio)')
TriggerEvent('chat:addSuggestion', '/radionext', 'Next Rank & File Radio track')
TriggerEvent('chat:addSuggestion', '/radioprev', 'Previous Rank & File Radio track')

lib.onCache('vehicle', function(veh)
    inVehicle = veh and veh ~= 0
    if inVehicle then
        applyStationVisibility()
        applyAmbient()
        if isTunedToNest() then
            startRadio()
        end
    else
        nestSoftTuned = false
        softTuneAtStation = nil
        lastTunedNest = false
        notifiedEmpty = false
        stopPlayback()
        if not streamerActive() then
            setNativeRadioMuted(false)
        end
    end
end)

AddEventHandler('xsound:streamerMode', function(status)
    local want = status and true or false
    if streamerMode == want then return end
    -- FiveM Project: keep /streamermode (xsound / boomboxes) in sync
    setStreamerMode(want, true)
end)

CreateThread(function()
    loadSettings()
    nameNestStation()
    TriggerServerEvent('fp_radio:requestStations')
    applyStationVisibility()
    applyAmbient()

    SetTimeout(1500, function()
        if streamerMode then
            syncXsound(true)
        end
    end)

    local ped = PlayerPedId()
    inVehicle = IsPedInAnyVehicle(ped, false)

    local lastVisKey = nil -- FiveM Project: only re-apply the station list when something changes (stops the radio wheel flicker)
    while true do
        local wheelOpen = IsControlPressed(0, 85) or IsDisabledControlPressed(0, 85) -- FiveM Project: Q radio wheel
        local visKey = tostring(nestAvailable()) .. '|' .. tostring(streamerActive()) .. '|' .. tostring(IsPedInAnyVehicle(PlayerPedId(), false))
        if visKey ~= lastVisKey and not wheelOpen then
            lastVisKey = visKey
            applyStationVisibility()
        end
        local tuned = isTunedToNest()
        if tuned ~= lastTunedNest then
            lastTunedNest = tuned
            if not tuned then
                notifiedEmpty = false
                if playing then stopPlayback() end
            end
        end
        if tuned then
            setNativeRadioMuted(true)
            if not playing then
                startRadio()
            end
        end
        applyAmbient()
        kickOffVanillaIfNeeded()
        -- FiveM Project: keep the playlist moving if the NUI ended/error callback never arrives
        if playing then
            local now = GetGameTimer()
            if loadDeadline > 0 and now >= loadDeadline then
                loadDeadline = 0
                skipFailedTrack()
            elseif advanceDeadline > 0 and now >= advanceDeadline then
                advanceDeadline = 0
                failStreak = 0
                nextTrack(1)
            end
        end
        Wait(400)
    end
end)
