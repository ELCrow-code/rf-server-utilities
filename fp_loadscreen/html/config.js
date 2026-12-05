// FiveM Project
// ============================================================
//  The Nest loading screen — settings.
//
//  For the "Latest Patch Notes" panel, edit patchnotes.json
//  in this same folder (see the HOW_TO_EDIT.txt in the parent
//  folder). This file is for the name, colors, music, QR,
//  and rotating tips.
//
//  Save, restart the server (or run:  restart fp_loadscreen),
//  then reconnect. The loading screen only appears when you join.
// ============================================================
window.FP_LOADSCREEN = {
    // FiveM Project: 2026-12-01 — renamed player-visible text to Rank & File
    serverName: 'Rank & File',
    subtitle: 'Casual Cops vs Criminals RP',

    // Drop a picture named bg.jpg (or bg.png) in this same html
    // folder, then set this to 'bg.jpg'. Leave '' to keep the
    // animated burning-nest background.
    backgroundImage: '',

    // FiveM Project: 2026-12-01 - several backgrounds that crossfade. Leave [] to turn this off.
    // Pictures live in this html folder. backgroundSeconds = how long each stays before fading to the next (the fade itself takes 2s).
    backgroundImages: ['rankfile-bg-01.png', 'rankfile-bg-02.png'],
    backgroundSeconds: 9,

    // Drop a video named video.webm (or video.mp4) in this folder,
    // then set this to 'video.webm'. Leave '' for no video.
    // If both an image and a video are set, the video is used.
    backgroundVideo: '',

    // Set to false if you want to hide the animated fire.
    // The nest image and the orange glow stay either way.
    // FiveM Project: 2026-12-01 - OFF: the fire, embers and falling bullets were drawn around the old burning nest and do not fit the new Rank & File badge. Set to true to bring them back.
    showFire: false,

    // Set to true to bring back the big flames around the nest (embers, glow and bullets stay either way).
    showFlames: false,

    // A few individual bullets falling around the nest (not over it).
    showBullets: true,

    // Drop a song named music.mp3 in this folder, then set this to
    // 'music.mp3'. Use your own music (ElCrow) or a royalty-free track.
    // Copyrighted songs can get streamers in trouble.
    // Leave '' for silence — recommended until you have a safe track.
    music: '',
    musicVolume: 0.25, // 0.0 (silent) to 1.0 (full)

    // Colors. Orange matches the burning nest and the server banner.
    // The loading bar, panel accent, and highlights use primaryColor.
    primaryColor: '#ff8a1a',
    textColor: '#f6efe6',

    showLoadingBar: true,

    // Discord invite QR in the top-right corner.
    // Set showDiscordQR to false to hide it.
    // To use a different image, put a PNG in this html folder and change
    // discordQR to that filename (plain black-on-white works best).
    showDiscordQR: true,
    discordQR: 'qr-discord.png',
    discordQRLabel: 'Scan to join our Discord',
    discordQRUrl: 'discord.gg/YOUR-INVITE',

    // The patch-notes panel is filled from patchnotes.json.
    // Set this to false to hide the panel.
    showPatchNotes: true,
    patchNotesFile: 'patchnotes.json',

    // The "New to The Nest?" panel (keys, jobs, crime, loans)
    // is filled from starter.json. Set this to false to hide it.
    showStarterGuide: true,
    starterFile: 'starter.json',

    // After the game finishes loading, the boards stay up until the
    // player clicks this button (or presses Enter or Space).
    // Set showClickToStart to false to close the screen automatically.
    showClickToStart: true,
    clickToStartLabel: 'Click to start',
    clickToStartHint: 'Press Enter or Space, or click the button. Take your time to read the boards.',

    // Tips cycle under the loading bar. Add, remove, or rewrite any of these.
    tips: [
        'Press Left Alt to interact with people, doors and objects.',
        'Open your inventory with Tab. Type /hud to customize your HUD.',
        'Open your phone with M, or type /phone. Try the Bank, Gang, and Keys apps.',
        'Type /gps followed by a place name or coordinates to set a waypoint. /gps clear removes it.',
        'An EMS revive takes nothing. On a hospital respawn, a weapon license lets civilians keep their guns. Drugs are still taken.',
        'Type /radio or press F4 for Rank & File Radio and Streamer mode. GTA radio plays in cars by default.',
        'Take a job at City Hall. Type /gps cityhall, or apply for police and EMS in Discord.',
        'Finance a car at the PDM desk, or a house from the door menu. Type /loans to pay early.',
        'This is a casual after-work server. Have fun, and don\'t take it too seriously.',
    ],
    tipSeconds: 6,
};
