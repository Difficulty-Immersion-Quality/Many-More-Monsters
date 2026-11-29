-- ==================================== Helpers ====================================
-- Load with: local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")

local Helpers = {}

-- ==================================== Helpers - Overhead dialogue
-- TODO: This could be more robust than just checking SG_Silenced.

function Helpers.SpeakOverhead(character, speakOverheadStatus)
    if Osi.HasActiveStatus(character, "SG_Silenced") == 0 then
        Osi.ApplyStatus(character, speakOverheadStatus, -1, 1, "")
    else
        Osi.ApplyStatus(character, "MMM_SPEAKOVERHEAD_BLOCKED", -1, 1, "")
    end
end

-- ==================================== Helpers - UUID
-- Osiris gives objects and flags as "Name_uuid", this cuts it down to the uuid so comparisons work either way

function Helpers.UUID(guid)
    return guid and string.sub(guid, -36) or nil
end

-- ==================================== Helpers - Prepared
-- Gives the party MMM_PREPARED for the given number of turns, for when they spot an ambush coming

function Helpers.PreparedBoost(duration)
    for _, v in ipairs(Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter")) do
        local character = v.Uuid.EntityUuid
        if Osi.IsTagged(character, "25bf5042-5bf6-4360-8df8-ab107ccb0d37") == 1 then
            Osi.ApplyStatus(character, "MMM_PREPARED", duration, 1, character)
        end
    end
end

return Helpers
