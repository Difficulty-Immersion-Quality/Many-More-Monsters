-- ==================================== Config ====================================
-- Load with: local Config = Ext.Require("MonsterJam/Common/Config.lua")
-- No MCM = everything on.

local Config = {}

-- A setting from MCM_blueprint.json, or the fallback if MCM isn't installed
function Config.Get(id, fallback)
    if MCM == nil then
        return fallback
    end
    local value = MCM.Get(id)
    if value == nil then
        Logger:BasicWarning("Nothing called %s in MCM_blueprint.json", id)
    end
    return value
end

-- Encounter toggles are named after the level and the encounter header, e.g. Config.EncounterOn("WLD", 9) or Config.EncounterOn("WLD", "Boss1")
function Config.EncounterOn(level, encounter)
    return Config.Get(level .. "_" .. encounter, true)
end

return Config
