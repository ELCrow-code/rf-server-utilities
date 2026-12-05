-- FiveM Project: /help and /commands open the player command list (no ACE restriction)

local function openHelp(source)
    if not source or source < 1 then return end
    TriggerClientEvent('fp_help:client:open', source)
end

lib.addCommand(Config.Command or 'help', {
    help = 'Open a list of player commands and keybinds',
}, openHelp)

local aliases = Config.Aliases or {}
for i = 1, #aliases do
    local name = aliases[i]
    if name and name ~= '' and name ~= Config.Command then
        lib.addCommand(name, {
            help = 'Open a list of player commands and keybinds (same as /help)',
        }, openHelp)
    end
end
