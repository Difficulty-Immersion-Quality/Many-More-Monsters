-- ==================================== Config ====================================
-- Load with: local Config = Ext.Require("MonsterJam/Common/Config.lua")
-- No MCM = everything on.

local Config = {}

-- A setting from MCM_blueprint.json, or the fallback if MCM isn't installed
function Config.Get(id, fallback)
    if MCM == nil then
        return fallback
    end
    return MCM.Get(id)
end

-- Encounter toggles are named after the level and the encounter header, e.g. Config.EncounterOn("WLD", 9) or Config.EncounterOn("WLD", "Boss1")
function Config.EncounterOn(level, encounter)
    return Config.Get(level .. "_" .. encounter, true)
end

return Config
