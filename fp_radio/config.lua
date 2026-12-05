-- FiveM Project
-- ============================================================
--  The Nest radio — this is the ONLY file you normally edit
--  for on/off switches. To add songs, drop mp3s in the folders
--  listed below and Restart (or in txAdmin: restart fp_radio).
-- ============================================================

Config = {}

-- GTA'S BUILT-IN RADIO
-- true  = GTA radio stations play in cars, the usual way.
--         This is the default. Each player can mute them for
--         themselves with Streamer Mode in /radio.
-- false = force-mute GTA radio for everyone (the old
--         streamer-safe default). Players can still use
--         The Nest Radio.
Config.VanillaRadio = true

-- Mute GTA ambient / club / casino / store soundtrack for a
-- player who has Streamer Mode on (or when VanillaRadio is
-- false for everyone). Set to false if streamers should still
-- hear club and store music.
Config.MuteAmbientMusic = true

-- The Nest Radio: a custom station on the GTA radio wheel
-- (the Self Radio slot) that plays files from the folders
-- below. Players also open settings with /radio, /nestradio,
-- or the menu key. Each player can turn this station off.
Config.CustomRadio = {
    enabled = true,
    menuKey = 'F4',          -- key that opens the radio menu (also /radio). Players can rebind it.
    defaultVolume = 0.35,    -- 0.0 to 1.0; each player can change this in the menu
    -- Stations / playlists. "folder" is a subfolder of html/songs/.
    -- Any .mp3, .ogg, .wav, .m4a, or .flac you drop in that folder is
    -- picked up automatically after a Restart. You do not have to list them here.
    -- Use the songs list only for stream URLs, or to give a file a nicer title.
    -- All folders play on the single wheel station "The Nest Radio".
    stations = {
        {
            name = 'ElCrow Radio',
            description = "Dominic's own tracks. Drop mp3s in html/songs/elcrow/",
            folder = 'elcrow',
            defaultArtist = 'ElCrow',
            songs = {
                -- Examples — remove the -- at the start of a line to use it:
                -- { file = 'my-track.mp3', title = 'My Track', artist = 'ElCrow' },
                -- { url = 'https://example.com/live.mp3', title = 'Live Stream', artist = 'ElCrow' },
                -- FiveM Project: listed explicitly because the folder scan does not work on this server
                { file = "Angelic.mp3", title = "Angelic", artist = "ElCrow" },
                { file = "Arise.mp3", title = "Arise", artist = "ElCrow" },
                { file = "Eternal Rise.mp3", title = "Eternal Rise", artist = "ElCrow" },
                { file = "Hypersensitive.mp3", title = "Hypersensitive", artist = "ElCrow" },
                { file = "Hypertrap Type Beat.mp3", title = "Hypertrap Type Beat", artist = "ElCrow" },
                { file = "Lies.mp3", title = "Lies", artist = "ElCrow" },
                { file = "Light Rain.mp3", title = "Light Rain", artist = "ElCrow" },
                { file = "LoHeart.mp3", title = "LoHeart", artist = "ElCrow" },
                { file = "McCoy's Argument.mp3", title = "McCoy's Argument", artist = "ElCrow" },
                { file = "Minor Cut.mp3", title = "Minor Cut", artist = "ElCrow" },
                { file = "Moo Latte Beat.mp3", title = "Moo Latte Beat", artist = "ElCrow" },
                { file = "New Slate.mp3", title = "New Slate", artist = "ElCrow" },
                { file = "Ready.mp3", title = "Ready", artist = "ElCrow" },
                { file = "Run.mp3", title = "Run", artist = "ElCrow" },
                { file = "See Right Through Me.mp3", title = "See Right Through Me", artist = "ElCrow" },
                { file = "Smile for Long.mp3", title = "Smile for Long", artist = "ElCrow" },
                { file = "Soft Gold Rose.mp3", title = "Soft Gold Rose", artist = "ElCrow" },
                { file = "Still Gone.mp3", title = "Still Gone", artist = "ElCrow" },
                { file = "The New One.mp3", title = "The New One", artist = "ElCrow" },
                { file = "Tides Splashing In.mp3", title = "Tides Splashing In", artist = "ElCrow" },
            },
        },
        {
            name = 'Royalty Free',
            description = 'Safe for streamers. Drop royalty-free mp3s in html/songs/royaltyfree/',
            folder = 'royaltyfree',
            defaultArtist = '',
            songs = {
                -- { file = 'calm-drive.mp3', title = 'Calm Drive' },
                -- { url = 'https://example.com/radio-stream.mp3', title = 'Royalty-Free Stream' },
            },
        },
    },
}
