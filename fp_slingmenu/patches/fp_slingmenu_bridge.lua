-- FiveM Project: exports used by fp_slingmenu (presets and fine-tune sliders)
-- Keeps force-sling's saved positions and attachments in sync with the menu.

local DEFAULT_POS = {
  coords = { x = 0.0, y = -0.15, z = 0.0 },
  rot = { x = 0.0, y = 0.0, z = 0.0 },
  boneId = 24816
}

local function copyPosition(entry)
  entry = NormalizePosition(entry)
  if not entry then return nil end
  return {
    coords = { x = entry.coords.x, y = entry.coords.y, z = entry.coords.z },
    rot = { x = entry.rot.x, y = entry.rot.y, z = entry.rot.z },
    boneId = entry.boneId
  }
end

local function configuredName(weaponName)
  if type(weaponName) ~= "string" then return nil end
  weaponName = weaponName:lower()
  return Config.Weapons[weaponName] and weaponName or nil
end

exports("GetBones", function()
  return Config.Bones
end)

exports("GetWeaponData", function(weaponName)
  weaponName = configuredName(weaponName)
  if not weaponName then return nil end
  if Sling.SyncWeapons then Sling:SyncWeapons() end
  local cfg = Config.Weapons[weaponName]
  local personal = Sling.cachedPositions[weaponName]
  local preset = Sling.cachedPresets[weaponName]
  return {
    name = weaponName,
    model = cfg.model,
    hash = cfg.name,
    inInventory = Sling.cachedWeapons[weaponName] ~= nil,
    personal = personal ~= nil,
    position = copyPosition(personal or preset or DEFAULT_POS)
  }
end)

exports("GetInventoryWeapons", function()
  if Sling.SyncWeapons then Sling:SyncWeapons() end
  local list = {}
  for name, val in pairs(Sling.cachedWeapons) do
    if Config.Weapons[name] then
      list[#list + 1] = name
    end
  end
  table.sort(list)
  return list
end)

--- Apply a personal sling position, optionally saving it. Recreates the attached prop right away.
--- @param weaponName string
--- @param entry table { coords, rot, boneId }
--- @param save boolean
--- @return boolean
exports("SetPosition", function(weaponName, entry, save)
  weaponName = configuredName(weaponName)
  entry = copyPosition(entry)
  if not weaponName or not entry then return false end

  local allowed = false
  for _, boneId in pairs(Config.Bones) do
    if boneId == entry.boneId then
      allowed = true
      break
    end
  end
  if not allowed then return false end

  Sling.cachedPositions[weaponName] = entry
  Utils:DeleteWeapon(weaponName)

  local playerPed = PlayerPedId()
  local weaponVal = Sling.cachedWeapons[weaponName]
  if not weaponVal and Sling.SyncWeapons then
    Sling:SyncWeapons()
    weaponVal = Sling.cachedWeapons[weaponName]
  end
  if weaponVal and GetSelectedPedWeapon(playerPed) ~= weaponVal.name then
    Utils:CreateAndAttachWeapon(weaponName, weaponVal, entry, playerPed)
  end

  if save then
    TriggerServerEvent("force-sling:server:saveWeaponPosition", entry.coords, entry.rot,
      Config.Weapons[weaponName].model, weaponName, entry.boneId, false)
  end
  return true
end)

exports("ResetPosition", function(weaponName)
  weaponName = configuredName(weaponName)
  if not weaponName then return false end
  local ok, positions = pcall(lib.callback.await, "force-sling:callback:resetWeaponPositions", false, weaponName)
  if ok and type(positions) == "table" then
    Sling.cachedPositions = NormalizePositions(positions)
  end
  Utils:DeleteWeapon(weaponName)
  return ok and true or false
end)
