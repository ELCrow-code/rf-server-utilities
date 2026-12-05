-- FiveM Project: discard a character that was just created and never saved an appearance,
-- then send the player back to character selection.
local pending = {} -- [src] = citizenid being discarded

RegisterNetEvent('fp_charback:server:discard', function()
    local src = source
    if pending[src] then return end
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local cid = player.PlayerData.citizenid

    -- Safety: only a brand-new character (no saved look yet) can be thrown away this way
    local hasSkin = MySQL.scalar.await('SELECT 1 FROM playerskins WHERE citizenid = ? LIMIT 1', { cid })
    if hasSkin then
        print(('[fp_charback] refused discard for %s (%s): character already has an appearance'):format(GetPlayerName(src), cid))
        return
    end

    pending[src] = cid
    exports.qbx_core:Logout(src)          -- returns them to character selection
    exports.qbx_core:DeleteCharacter(cid) -- full cleanup of any leftover rows (player is unloaded now, so no kick)
    print(('[fp_charback] %s discarded new character %s'):format(GetPlayerName(src), cid))
    pending[src] = nil
end)

-- Runs inside Logout, before the character list is sent, so the discarded character never shows up
AddEventHandler('QBCore:Server:OnPlayerUnload', function(src)
    local cid = pending[src]
    if not cid then return end
    MySQL.query.await('DELETE FROM players WHERE citizenid = ?', { cid })
end)

AddEventHandler('playerDropped', function() pending[source] = nil end)
