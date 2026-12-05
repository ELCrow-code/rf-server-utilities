Rank & File — player hub menu (fp_menu)
=======================================

One key opens a menu so players do not have to type /progress, /radio, /help
and the rest. Nothing in this folder overwrites an existing resource.

Default key:  minus / dash (-)
Fallback:     /menu
Rebind:       Settings > Key Bindings > FiveM > "Open the Rank & File menu"

Why not F6?
  F4 is Rank & File Radio.
  F5 is the emote menu (scully_emotemenu).
  F6 is the police radar toggle (sd-policeradar) and cw-performance's default button.
  F7 is seat shuffle (qbx_noshuff), arena host controls (XS-Arena), and radar interact.
  The minus key had no RegisterKeyMapping or defaultKey on this server.

This resource is staged only. It is not started until you add the ensure line
(see INSTALL.txt) and restart, or run `ensure fp_menu` yourself.

What each row does
------------------
Progress tracks     Levels and XP bars from fp_progression:getProfile.
                    Choosing a track opens its unlock list. Back returns here.
Perks               Read-only list of current bonuses (sprint, swim, carry,
                    GTA skills) plus every perk, locked or unlocked.
                    fp_perks has no player menu of its own.
Black Market        Player-friendly unlock list from
                    fp_blackmarket_tiers:getTiers (same data as /marketlevels).
                    /markettiers stays admin-only and is not used here.
Radio               Runs /radio (fp_radio). Also bound to F4.
Boosting            Hint only. The tablet is item-gated to boosting_unit.
                    This menu will not open it, and will not run /boosting
                    (that command is the admin builder).
Hunting             Runs /hunting (xrb-hunting levels and talents).
Racing              Opens cw-racingapp only if the player has a racing_gps.
                    Otherwise a hint. The export would otherwise skip the item.
Job & Gang XP       Runs /xp (fp_leveling). That command shows a notification,
                    not a full menu.
Help                Triggers fp_help:client:open (same as /help).

Gaps
----
- fp_perks has no client open function. The Perks page is built by this menu.
- XS-Boosting has no player command or client export that is safe to call
  without bypassing the item. Hint only.
- /boosting is the admin location builder, not the tablet.
- fp_leveling /xp is a notify, not a menu.

Files
-----
  fxmanifest.lua
  config.lua          key, command, feature toggles, item names, hint text
  client/menu.lua     the menu
  server/main.lua     fp_menu:getPerks callback
