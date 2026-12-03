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
        return fallback
    end
    return value
end

return Config
