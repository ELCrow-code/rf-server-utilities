-- FiveM Project: player /unstuck settings
-- Edit this file, then in the txAdmin Live Console run:
--     refresh
--     ensure fp_unstuck
-- (or Restart the server).

Config = {}

-- How long the player must stand still (milliseconds).
Config.ProgressMs = 5000

-- How long a player must wait between uses (milliseconds).
-- Admins (group.admin) skip this cooldown.
Config.CooldownMs = 180000 -- 3 minutes

-- Block /unstuck this long after shooting or taking weapon damage.
-- Crash and fall damage do not count. This stops combat escapes.
Config.CombatBlockMs = 60000 -- 60 seconds

-- The new spot must be within this many meters of where they started.
Config.MaxDistance = 150.0

-- Progress cancels if the player moves farther than this (meters).
Config.CancelMoveDistance = 0.85
Config.CancelMoveDistanceVehicle = 1.5

-- FiveM Project: known interiors a player can get trapped in when the property
-- system did not register them as "inside" (no exit marker, no way out).
-- If a player types /unstuck while inside one of these spheres, they are sent to
-- the `outside` spot (the front door of the building). The nearest centre wins
-- when two spheres overlap. Coordinates match qbx_properties/config/shared.lua.
Config.Interiors = {
    { name = 'Integrity Way Apt 28',  center = vec3(-26.0, -590.0, 80.0),   radius = 28.0, outside = vec4(-59.40, -616.29, 37.36, 70.0) },
    { name = 'Integrity Way Apt 30',  center = vec3(-26.0, -585.0, 90.0),   radius = 28.0, outside = vec4(-47.52, -585.86, 37.95, 70.0) },
    { name = 'Del Perro Heights Apt 4', center = vec3(-1457.0, -540.0, 73.5), radius = 32.0, outside = vec4(-1447.35, -537.84, 34.74, 215.0) },
    { name = 'Del Perro Heights Apt 7', center = vec3(-1462.0, -530.0, 54.0), radius = 32.0, outside = vec4(-1447.35, -537.84, 34.74, 215.0) },
    { name = 'Richards Majestic Apt 2', center = vec3(-914.0, -369.0, 113.5), radius = 32.0, outside = vec4(-936.15, -378.91, 38.96, 115.0) },
    { name = 'Tinsel Towers Apt 42',  center = vec3(-608.0, 55.0, 97.5),    radius = 32.0, outside = vec4(-614.58, 46.52, 43.59, 90.0) },
    { name = 'GTA house (medium)',    center = vec3(349.0, -1000.0, -99.0), radius = 28.0, outside = vec4(8.68, 540.13, 176.03, 60.0) },
    { name = 'GTA house (small)',     center = vec3(263.0, -1003.0, -100.0), radius = 22.0, outside = vec4(-14.47, -1441.14, 31.10, 0.0) },
}
