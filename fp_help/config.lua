-- FiveM Project: player-facing command and keybind list for /help
-- Edit this file to add, remove, or reword entries. Restart fp_help after changes
-- (or ask an admin to run: refresh, then ensure fp_help).
--
-- Do not put admin or ACE-restricted commands in this list.

Config = {}

-- Slash commands that open this menu. Both are unregistered by other resources.
Config.Command = 'help'
Config.Aliases = { 'commands' }

-- FiveM Project: 2026-12-01 — renamed player-visible text to Rank & File
Config.MenuTitle = 'Rank & File — player help'
Config.MenuSubtitle = 'Commands and keys you can use. Admin commands are not listed.'

-- Job filters: a category (or an entry) can set `jobs`.
--   jobs = { types = { 'leo' }, names = { 'police', 'bcso', 'sasp' } }
-- The category or entry is shown only if the player's job type or name matches.
-- Police and EMS categories use this so civilians do not see those commands.

-- Each entry:
--   command     = chat command without the slash, or nil for key-only
--   key         = default keybind, if any (players can change binds in Settings)
--   description = short plain-English text
--   run         = if true, choosing it in the menu runs the command (safe no-argument commands only)
--   jobs        = optional filter, same shape as category jobs

Config.Categories = {
    {
        id = 'general',
        title = 'General',
        icon = 'circle-info',
        entries = {
            { command = 'help', description = 'Open this help menu', run = true },
            { command = 'commands', description = 'Same as /help', run = true },
            { command = 'job', description = 'See your current job and rank', run = true },
            { command = 'me', description = 'Describe an action in character, e.g. /me waves' },
            { command = 'ooc', description = 'Send an out-of-character message in chat, e.g. /ooc hello' },
            { command = 'markers', description = 'Show or hide the ground circles at shops and job spots', run = true },
            { command = 'gps', description = 'Set a map waypoint. Type /gps [x] [y] using coordinates from the player guide, or /gps [place] with a name such as pillbox or cityhall. Type /gps clear to remove it, or /gps by itself to see place names. This does not teleport you.', run = true },
            { command = 'wantedgps', description = 'Set a map waypoint to the Most Wanted board in the Mission Row PD lobby', run = true },
            { command = 'evidencegps', description = 'Set a map waypoint to the police evidence room doors in the Mission Row PD basement', run = true },
            { command = 'gpsmlo', description = 'List the GPS commands for the new custom buildings (waypoint only, no teleport)', run = true }, -- FiveM Project 2026-12-04
            { command = 'gpslodge', description = 'Set a map waypoint to the hunting shop lodge cabin near Paleto', run = true }, -- FiveM Project 2026-12-04
            { command = 'gpsrockford', description = 'Set a map waypoint to the Rockford Plaza unit (Burton)', run = true }, -- FiveM Project 2026-12-04
            { command = 'gpshospital', description = 'Set a map waypoint to the Paleto hospital (Paleto Bay Care Center)', run = true }, -- FiveM Project 2026-12-04
            { description = 'West Vinewood walk-in houses: type /gpshouse1 up to /gpshouse6 to set a waypoint to each front door. They are bought in the Keys phone app, For sale tab' }, -- FiveM Project 2026-12-04
            { command = 'reloadskin', description = 'Reload your look if clothing or your character looks wrong', run = true },
            { command = 'clearstuckprops', description = 'Remove objects stuck to your character', run = true },
            { command = 'jailtime', description = 'See how much jail time you have left', run = true },
            { key = 'TAB', description = 'Open your inventory' },
            { key = 'K', description = 'Open a nearby trunk, glovebox, drop, or stash' },
            { key = 'F1', description = 'Show or hide the inventory hotbar' },
            { key = '1–5', description = 'Use the item in that hotbar slot' },
            { key = 'I', description = 'Open HUD settings (minimap, status bars, and related options)' },
            { key = 'HOME', description = 'Open the scoreboard (who is online)' },
            { command = 'emotemenu', key = 'F5', description = 'Open the emote menu (also /em)', run = true },
            { key = 'J', description = 'Put your hands up' },
            { key = 'F6', description = 'Point at something' },
            { key = 'U', description = 'Tackle someone while running (someone has to be close in front of you). E also tackles' }, -- FiveM Project 2026-12-04
            { key = 'Left Ctrl', description = 'Crouch or change stance' },
            { key = 'X', description = 'Cancel an emote or a progress bar' },
            { key = 'Z', description = 'Open the radial (wheel) menu' },
            { key = 'Left Alt', description = 'Hold to target and interact with people, vehicles, and objects' },
            { key = 'Caps Lock', description = 'Talk on the radio (push-to-talk)' },
        },
    },

    {
        id = 'phone_money',
        title = 'Phone & Money',
        icon = 'wallet',
        entries = {
            { command = 'phone', key = 'M', description = 'Open your phone', run = true },
            { key = 'Phone', description = 'Keys app: open your phone (M) and tap Keys. See homes you own and homes you have a key to, and who else has keys. If you own the home, you can give a key by the other player\'s server ID or take a key back. Anyone with a key can set a waypoint to the property. The For sale tab lists homes you can buy (the six West Vinewood walk-in houses are $125,000 each).' }, -- FiveM Project 2026-12-04
            { command = 'loans', description = 'See your bank, cash, credit score, loan limit, and loans, and pay early', run = true },
            { command = 'loan', description = 'Same as /loans', run = true },
            { command = 'credit', description = 'Same as /loans — credit score and loan limit', run = true },
            { command = 'bank', description = 'Same as /loans — bank, cash, credit, and loans', run = true },
            { command = 'xp', description = 'See job and gang XP and how much you need for the next rank', run = true },
            { command = 'givecash', description = 'Give cash to a nearby player (follow the on-screen prompts)' },
        },
    },

    {
        id = 'homes',
        title = 'Homes',
        icon = 'house',
        entries = {
            { key = 'E', description = 'At a property door: view, enter (if you own it or have a key), buy, rent, finance, or ring the doorbell' },
            { key = 'G', description = 'Inside a home, at the exit: open Manage Property. From there you can manage keys, the doorbell, and (if you own it) start decorating' },
            { key = 'Phone', description = 'Keys app: open your phone (M) and tap Keys to see your homes, give or take keys, and set a waypoint. Tap For sale to buy an unowned home' }, -- FiveM Project 2026-12-04
            { description = 'Decorating: the owner presses G at the inside door, then Start Decorating. Press E to add furniture from the list (kitchen, bathroom, electronics, plants, outdoor, and more). T moves, R rotates, G snaps to the ground, ENTER confirms, DEL deletes, BACKSPACE exits, Left Alt is cursor mode' },
            { description = 'Crafting bench: while decorating, open Workshop and place a bench. Walk up to it and press E (or Left Alt) to craft lockpicks, repair kits, bandages, first aid, and similar items from metal scrap, steel, plastic, and other materials you already have. Anyone with a key can use it. The LS Customs workbench and the gang weapons bench are separate and unchanged' },
            { description = 'Storage boxes: while decorating, open Storage Boxes and place a chest, crate, cabinet, wardrobe, or safe. Press E (or Left Alt) to open it. Each box has its own stash that saves. Only the owner and keyholders can open it. Empty a box before you delete it. The built-in stash marker still works' },
            { description = 'House garage: each of the five houses for sale has a driveway or curbside garage. After you own the house (or have a key), walk into the gold circle and use it like any other garage. Public parking garages still work too' },
        },
    },

    {
        id = 'jobs',
        title = 'Jobs',
        icon = 'briefcase',
        entries = {
            { command = 'job', description = 'See your current job and rank', run = true },
            { command = 'joboutfits', description = 'Open job clothing / outfits if your job has them', run = true },
            { command = 'tow', description = 'Tow job: hook or unhook the vehicle in front of your truck' },
            { command = 'npc', description = 'Tow job: toggle NPC tow jobs' },
            { command = 'newscam', description = 'News job: take out the news camera' },
            { command = 'newsmic', description = 'News job: take out the news microphone' },
            { command = 'newsbmic', description = 'News job: take out the boom microphone' },
            { command = 'setmechanic', description = 'Mechanic Manager (boss rank): hire someone as a mechanic by their server ID, e.g. /setmechanic [id]. You can also hire from the boss menu at LS Customs' },
            { command = 'firemechanic', description = 'Mechanic Manager (boss rank): fire a mechanic by their server ID, e.g. /firemechanic [id]. You can also fire from the boss menu at LS Customs' },
            { command = 'postbail', description = 'Lawyer or judge: offer bail to a jailed player (they pay; you earn a fee)' },
            { command = 'sentence', description = 'Judge: set a jailed player\'s sentence' },
            { command = 'release', description = 'Judge: release a jailed player' },
        },
    },

    {
        id = 'police',
        title = 'Police',
        icon = 'shield-halved',
        jobs = { types = { 'leo' }, names = { 'police', 'bcso', 'sasp', 'sheriff' } },
        entries = {
            { key = 'O', description = 'Open the dispatch board' },
            { key = 'E', description = 'Respond to the current dispatch call (when the prompt is shown)' },
            { key = 'F9', description = 'Open Luxart vehicle control (lights and sirens) in an emergency vehicle' },
            { key = 'G', description = 'Toggle the siren in an emergency vehicle (lights must already be on)' },
            { key = 'END', description = 'Traffic stop: with your lights on, pull over the NPC car in front of you (also /trafficstop). Then walk up and use Left Alt on the car. /endstop ends it' }, -- FiveM Project 2026-11-30: fp_trafficstop
            { command = '911p', description = 'Send a police report, e.g. /911p robbery at the bank' },
            { command = 'cuff', description = 'Cuff or uncuff the nearby person' },
            { command = 'sc', description = 'Soft-cuff the nearby person' },
            { command = 'escort', description = 'Escort the nearby person' },
            { command = 'callsign', description = 'Set your callsign, e.g. /callsign 123' },
            { command = 'fine', description = 'Issue a fine to a nearby civilian' },
            { command = 'jail', description = 'Jail a player, e.g. /jail [id] [minutes]' },
            { command = 'unjail', description = 'Release a jailed player, e.g. /unjail [id]' },
            { command = 'spikestrip', description = 'Place a spike strip' },
            { command = 'pobject', description = 'Place or remove a cone, barrier, road sign, tent, or light' },
            { command = 'clearcasings', description = 'Clear nearby bullet casings' },
            { command = 'clearblood', description = 'Clear nearby blood drops' },
            { command = 'takedna', description = 'Take a DNA swab from a player (needs an empty evidence bag), e.g. /takedna [id]' },
            { key = 'Left Alt', description = 'DNA lab: at Mission Row PD, in the back office behind the front desk (near the armory, blue floor marker), third-eye the DNA lab computer. Analyze a filled evidence bag of blood, a DNA swab, or a fingerprint. After about 8 seconds the lab shows the matching name and citizen ID, and writes it on the bag. On-duty police only.' },
            { key = 'Left Alt', description = 'Most Wanted board: in the Mission Row PD lobby (use /wantedgps), third-eye the board. Anyone can read it. On duty you can add a player (tier, reason, bounty) or take one off with a reason. Jail a wanted player to collect the bounty. NPC fugitives get tip-line calls: find them in the dispatch search circle and third-eye them to arrest.' },
            { key = 'Left Alt', description = 'Evidence: third-eye the evidence room doors in the Mission Row PD basement (use /evidencegps) to open police evidence.' },
            { command = 'raid', description = 'Sergeant or higher on duty: plan a police raid on an AI gang hideout (no name opens a menu). Any on-duty officer can join. When it is clear, search the stash for a payout' }, -- FiveM Project 2026-12-04
            { command = 'seizecash', description = 'Seize cash from the nearby person' },
            { command = 'cam', description = 'View a security camera, e.g. /cam [number]' },
            { command = 'flagplate', description = 'Flag a plate, e.g. /flagplate [plate] [reason]' },
            { command = 'unflagplate', description = 'Remove a plate flag, e.g. /unflagplate [plate]' },
            { command = 'plateinfo', description = 'Check whether a plate is flagged, e.g. /plateinfo [plate]' },
            { command = 'depot', description = 'Impound a nearby vehicle for a fee the owner can pay later' },
            { command = 'impound', description = 'Impound a nearby vehicle until an admin or process releases it' },
            { command = 'grantlicense', description = 'Grant a license to a player' },
            { command = 'revokelicense', description = 'Revoke a player\'s license' },
            { command = 'anklet', description = 'Put a tracking anklet on the nearby person, or remove one' },
            { command = 'ankletlocation', description = 'Get the location of a player by citizen id who has an anklet' },
            { command = 'paytow', description = 'Pay a tow driver, e.g. /paytow [id]' },
            { command = 'paylawyer', description = 'Pay a lawyer, e.g. /paylawyer [id]' },
            { key = 'Heist lockout', description = 'If you die on duty at an active bank or jewelry heist, you cannot return to that scene for 3 minutes after you are revived or respawn. A countdown is shown if you get close, and you are eased back (no teleport). The lockout ends early if the heist ends. There is no extra money penalty.' },
        },
    },

    {
        id = 'ems',
        title = 'EMS',
        icon = 'truck-medical',
        jobs = { types = { 'ems' }, names = { 'ambulance' } },
        entries = {
            { command = 'status', description = 'Check a nearby person\'s injuries' },
            { command = 'heal', description = 'Treat a nearby person\'s wounds' },
            { command = 'revivep', description = 'Revive a nearby downed person' },
        },
    },

    {
        id = 'vehicles',
        title = 'Vehicles',
        icon = 'car',
        entries = {
            { key = 'L', description = 'Lock or unlock a nearby vehicle you have keys to' },
            { key = 'P', description = 'Turn the engine on or off (must have keys and be in the driver seat)' },
            { key = 'H', description = 'Search for keys / hotwire when you are in a vehicle you do not have keys for' },
            { key = 'F7', description = 'Shuffle to another seat' },
            { key = 'B', description = 'Put on or take off your seatbelt' },
            { key = 'Y', description = 'Toggle cruise control' },
            { key = 'E', description = 'Refuel at a pump (when close enough and prompted)' },
            { command = 'givekeys', description = 'Hand your vehicle keys to a nearby person, or to a player id' },
            { command = 'transfervehicle', description = 'Transfer ownership of a vehicle you own at the dealership flow' },
            { command = 'getintrunk', description = 'Get into a nearby vehicle\'s trunk' },
            { command = 'putintrunk', description = 'Put a nearby person into a vehicle trunk' },
            { command = 'togglevehradio', description = 'Turn your vehicle radio on or off (GTA radio is on by default; no default key)' },
        },
    },

    {
        id = 'gangs',
        title = 'Gangs',
        icon = 'users',
        entries = {
            { command = 'gang', description = 'See your current gang and rank', run = true },
            { command = 'gangoutfits', description = 'Open gang clothing / outfits if your gang has them', run = true },
            { key = 'Phone', description = 'Gang app: open your phone (M) and tap Gang. See your gang\'s level and progress, your rank, and who is in the gang (online or offline). Bosses can invite, kick, promote, demote, and transfer leadership from the app. You can also start a gang from the app.' },
            { command = 'creategang', description = 'Start your own gang for $10,000 cash. You become the Boss. e.g. /creategang The Kings' },
            { command = 'ganginvite', description = 'Boss: invite a player by their server ID, e.g. /ganginvite [id]' },
            { command = 'gangaccept', description = 'Accept a gang invite' },
            { command = 'gangdeny', description = 'Decline a gang invite' },
            { command = 'gangkick', description = 'Boss: kick a member, e.g. /gangkick [id]' },
            { command = 'gangpromote', description = 'Boss: promote a member one rank (up to Shot Caller), e.g. /gangpromote [id]' },
            { command = 'gangdemote', description = 'Boss: demote a member one rank, e.g. /gangdemote [id]' },
            { command = 'gangleader', description = 'Boss: make a member the new Boss (you become Shot Caller), e.g. /gangleader [id]' },
            { command = 'gangleave', description = 'Leave your gang. A Boss with other members still in the gang has to transfer leadership or disband first' },
            { command = 'gangdisband', description = 'Boss: disband a gang you created. Built-in gangs like Ballas cannot be disbanded' },
            { command = 'xp', description = 'See your personal job and gang rank XP and how much you need for the next rank. This is separate from the gang\'s level in the Gang phone app', run = true },
        },
    },

    {
        id = 'fun',
        title = 'Fun',
        icon = 'dice',
        entries = {
            { command = 'radio', description = 'Open Rank & File Radio settings (GTA radio, Rank & File station, streamer mode, volume). Also /nestradio or F4', run = true },
            { command = 'nestradio', description = 'Same as /radio: open Rank & File Radio settings', run = true },
            { command = 'radionext', description = 'Skip to the next Rank & File Radio song', run = true },
            { command = 'radioprev', description = 'Go back to the previous Rank & File Radio song', run = true },
            { key = 'F4', description = 'Open Rank & File Radio settings (same as /radio). Rebind in GTA Settings > Key Bindings > FiveM. If you used the radio before, this may still be F9' },
            { key = '=', description = 'Open the handheld / in-car talk radio menu (mm_radio)' },
            { command = 'visuals', description = 'Toggle the server lighting look on or off for yourself', run = true },
            { command = 'streamermode', description = 'Streamer mode: mute GTA radio and boombox music for you. Only Rank & File Radio can play. Also a toggle in /radio', run = true },
            { command = 'streetdice', description = 'Start or join a street dice game' },
            { command = 'sdmenu', description = 'Open the street dice menu (after /streetdice)' },
            { command = 'sdjoin', description = 'Join a street dice game' },
            { command = 'sdbet', description = 'Place a street dice bet' },
            { command = 'sdroll', description = 'Roll in a street dice game' },
            { command = 'sdend', description = 'End a street dice game you started' },
            { command = 'checkscore', description = 'See this vehicle\'s performance class and score (racing)', run = true },
            { command = 'createrace', description = 'Start a street race (players bet and join)' },
            { command = 'startrace', description = 'Start the street race you created' },
            { command = 'quitrace', description = 'Leave a street race (your buy-in is not refunded)' },
            { command = 'stoprace', description = 'Stop a street race you created' },
            { command = 'driftchallenge', description = 'Open or start a drift challenge' },
            { command = 'joindrift', description = 'Join a drift challenge' },
            { description = 'Racing tablet: use a Racing GPS item from your inventory to create tracks, host, and join races' },
            { description = 'Casino: walk up to the tables, wheel, and slots inside the casino — no command needed' },
            { description = 'Boombox: use a boombox item from your inventory to place and play music' },
        },
    },

    {
        id = 'crime',
        title = 'Crime',
        icon = 'user-secret',
        entries = {
            { description = 'Crafting tables: inside the meth lab and the coke lockup, use Left Alt on the table to pack weed or coke bricks and to assemble an unregistered pistol, SNS pistol, or Micro SMG. Weapon parts are sold at the Black Market; metal and scrap come from the scrap yard' },
            { description = 'House robberies: you must wait 5 minutes between houses. A robbed house closes and resets after 30 minutes' },
        },
    },

    {
        id = 'reporting',
        title = 'Reporting',
        icon = 'comment',
        entries = {
            { command = 'report', description = 'Send a report to staff on Discord, e.g. /report someone is stuck' },
            { command = '911', description = 'Call emergency services, e.g. /911 car accident on the highway' },
            { command = '911a', description = 'Send an anonymous 911 call' },
            { command = '911p', description = 'Send a report to the police' },
            { command = '911e', description = 'Send a report to EMS / ambulance' },
            { command = '311', description = 'Send a 311 (non-emergency) message' },
            { command = '311a', description = 'Send an anonymous 311 message' },
        },
    },
}
