-- ==================================== Listeners ====================================
-- Every Osiris event the mod cares about, registered once for the whole mod.

local Mimics = Ext.Require("MonsterJam/Common/Mimics.lua")
local WLD    = Ext.Require("MonsterJam/Levels/Wildlands.lua")      -- Act 1: Wilderness, Underdark, Grymforge
local CRE    = Ext.Require("MonsterJam/Levels/Crechelands.lua")    -- Act 1b: Mountain Pass and Creche
local SCL    = Ext.Require("MonsterJam/Levels/Shadowlands.lua")    -- Act 2: Shadow-Cursed Lands
local BGO    = Ext.Require("MonsterJam/Levels/Rivingtonlands.lua") -- Act 3: Rivington
local CTY    = Ext.Require("MonsterJam/Levels/Citylands.lua")      -- Act 3b: Lower City
local END    = Ext.Require("MonsterJam/Levels/Brainlands.lua")     -- Act 3c: Upper City

local Helpers    = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua") or {}
local UUID       = Helpers.UUID
local Log        = Helpers.Logger("Listeners")
local LogEntity  = Helpers.Logger("Entities")

local LEVEL_MODULES = {
    WLD_Main_A = WLD,
    CRE_Main_A = CRE,
    SCL_Main_A = SCL,
    BGO_Main_A = BGO,
    CTY_Main_A = CTY,
    END_Main   = END,
}

-- The level you're on. Set every time a level finishes loading
local level

-- Runs the current level's handler for an event, if it has one
local function Dispatch(handler, ...)
    local module = LEVEL_MODULES[level]
    if module and module[handler] then
        module[handler](...)
    end
end

-- TODO: Scrap the regex after putting all the dudes into SE.
local function LogEntityEvent(what, object)
    local entry = Encounters[UUID(object)]
    if entry then
        LogEntity("%s: [%s] %s (%s)", what, entry.encounter, entry.name, object)
    elseif string.find(object, "^MMM_") then
        LogEntity("%s: %s", what, object)
    end
end

-- ==================================== Loading ====================================

Ext.Events.SessionLoaded:Subscribe(function()
    CRE.ResetCounters()
    Log("Session loaded")
end)

Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function(level_name, is_editor_mode)
    level = level_name
    Log("Level loaded: %s", level_name)
    Mimics.Create(level_name)
    Dispatch("Load")
end)

-- ==================================== Combat ====================================

Ext.Osiris.RegisterListener("EnteredCombat", 2, "after", function(object, combat)
    LogEntityEvent("Entered combat", object)
    Dispatch("OnEnteredCombat", object, combat)
end)

-- Alive from script load regardless of when combat started
Ext.Osiris.RegisterListener("CombatRoundStarted", 2, "after", function(combatGuid, round)
    Dispatch("OnCombatRoundStarted", combatGuid, round)
end)

Ext.Osiris.RegisterListener("TurnStarted", 1, "before", function(object)
    Dispatch("OnTurnStarted", object)
end)

Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object)
    Dispatch("OnTurnStartedAfter", object)
end)

Ext.Osiris.RegisterListener("AttackedBy", 7, "after",
    function(defender, attackerOwner, attacker2, damageType, damageAmount, damageCause, storyActionID)
        Dispatch("OnAttackedBy", defender, attackerOwner)
    end)

Ext.Osiris.RegisterListener("CombatEnded", 1, "after", function(combatGuid)
    Dispatch("OnCombatEnded", combatGuid)
end)

Ext.Osiris.RegisterListener("Died", 1, "after", function(character)
    LogEntityEvent("Died", character)
    Dispatch("OnDied", character)
end)

Ext.Osiris.RegisterListener("Resurrected", 1, "after", function(character)
    LogEntityEvent("Resurrected", character)
end)

-- ==================================== Seeing things ====================================

Ext.Osiris.RegisterListener("Saw", 3, "after", function(character, targetcharacter, targetwassneaking)
    Dispatch("OnSaw", character, targetcharacter)
end)

-- Fires for every status on everything, so each level only checks its own statuses
Ext.Osiris.RegisterListener("StatusApplied", 4, "before", function(object, status, cause, storyActionID)
    Dispatch("OnStatusApplied", object, status, cause)
end)

-- TODO: Shouldn't they just be hidden instead of Invisible? (This is based on vanilla stuff and Invisible is used there... but is that good enough?)
Ext.Osiris.RegisterListener("RollResult", 6, "after",
    function(eventName, roller, rollsubject, resultType, isActiveRoll, criticality)
        Dispatch("OnRollResult", eventName, roller, rollsubject, resultType, isActiveRoll)
    end)

-- ==================================== Items ====================================

Ext.Osiris.RegisterListener("Opened", 1, "before", function(item)
    Dispatch("OnOpened", item)
end)

-- Open item listener
-- Ext.Osiris.RegisterListener("Opened", 1, "before", function(item)
--     if item == BODE then
-- -- print("BODE WORKING")
--     end
-- end)

Ext.Osiris.RegisterListener("UseStarted", 2, "after", function(character, item)
    Mimics.TurnIntoMimic(item, character)
    Dispatch("OnUseStarted", character, item)
end)

Ext.Osiris.RegisterListener("DestroyedBy", 4, "before", function(item, destroyer, destroyerOwner, storyActionID)
    Mimics.TurnIntoMimic(item, destroyer)
    Dispatch("OnDestroyedBy", item, destroyer)
end)

Ext.Osiris.RegisterListener("AddedTo", 3, "after", function(object, inventoryHolder, addType)
    Dispatch("OnAddedTo", object, inventoryHolder)
end)

Ext.Osiris.RegisterListener("CharacterLootedCharacter", 2, "after", function(player, lootedCharacter)
    Dispatch("OnCharacterLootedCharacter", player, lootedCharacter)
end)

Ext.Osiris.RegisterListener("GameBookInterfaceClosed", 2, "after", function(item, character)
    Dispatch("OnGameBookInterfaceClosed", item, character)
end)

Ext.Osiris.RegisterListener("UsingSpellOnTarget", 6, "after",
    function(caster, target, spell, spellType, spellElement, storyActionID)
        Dispatch("OnUsingSpellOnTarget", caster, target, spell)
    end)

-- ==================================== Everything else ====================================

Ext.Osiris.RegisterListener("DialogStartRequested", 2, "after", function(target, player)
    Dispatch("OnDialogStartRequested", target, player)
end)

Ext.Osiris.RegisterListener("FlagSet", 3, "after", function(flag, speaker, dialogInstance)
    Dispatch("OnFlagSet", flag)
end)

Ext.Osiris.RegisterListener("EntityEvent", 2, "before", function(object, event)
    Dispatch("OnEntityEvent", object, event)
end)

Ext.Osiris.RegisterListener("WentOnStage", 2, "after", function(object, isOnStageNow)
    LogEntityEvent(isOnStageNow == 1 and "On stage" or "Off stage", object)
    Dispatch("OnWentOnStage", object, isOnStageNow)
end)
