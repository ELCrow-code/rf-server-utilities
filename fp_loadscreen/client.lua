-- FiveM Project: hold the custom loading screen until the player
-- clicks "Click to start" (or presses Enter / Space).
-- ShutdownLoadingScreen (the default GTA spinner) can close when the
-- session is ready. ShutdownLoadingScreenNui must wait for that click
-- so players can finish reading the boards.
--
-- Click/key is delivered by an NUI callback from the loadscreen page.
-- Enter/Space are also read in Lua as a backup if the callback fails.
-- If neither arrives, auto-start after 5 minutes so a player cannot
-- be soft-locked on the loading screen.

local playerStarted = false
local sessionReady = false

-- FiveM Project: generous read time for the boards, then fail-safe start.
local START_TIMEOUT_MS = 5 * 60 * 1000

local function notifyNuiReady()
    SendLoadingScreenMessage(json.encode({
        eventName = 'fpLoadscreenReady',
        ready = true,
    }))
end

local function startGame()
    if playerStarted then return end
    playerStarted = true
    ShutdownLoadingScreenNui()
end

CreateThread(function()
    while not NetworkIsSessionStarted() do
        Wait(100)
    end
    sessionReady = true
    -- Close the default GTA loading screen only. Keep our NUI up.
    ShutdownLoadingScreen()
    notifyNuiReady()

    local readyAt = GetGameTimer()
    local nextNotify = readyAt + 500
    local notifyUntil = readyAt + 10000

    while not playerStarted do
        -- Frontend Enter / accept and Space, including disabled controls
        -- in case the loadscreen NUI has focus.
        if IsControlJustPressed(0, 18) or IsDisabledControlJustPressed(0, 18)
            or IsControlJustPressed(0, 191) or IsDisabledControlJustPressed(0, 191)
            or IsControlJustPressed(0, 201) or IsDisabledControlJustPressed(0, 201)
            or IsControlJustPressed(0, 22) or IsDisabledControlJustPressed(0, 22)
        then
            startGame()
            break
        end

        local now = GetGameTimer()
        if now >= notifyUntil then
            -- stop re-sending after 10s; the page already has the button
        elseif now >= nextNotify then
            notifyNuiReady()
            nextNotify = now + 500
        end

        if now - readyAt >= START_TIMEOUT_MS then
            startGame()
            break
        end

        Wait(0)
    end
end)

RegisterNUICallback('fpLoadscreenStart', function(_, cb)
    cb({ ok = true })
    startGame()
end)

--- True after the player has confirmed Click to start.
exports('HasPlayerStarted', function()
    return playerStarted
end)

--- Yields until the player has confirmed Click to start.
--- Used by qbx_core character select so it does not dismiss the boards.
exports('WaitUntilStarted', function()
    while not playerStarted do
        Wait(100)
    end
end)
