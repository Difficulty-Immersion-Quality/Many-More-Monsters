-- ==================================== Listeners ====================================
-- Every Osiris event the mod cares about, registered once for the whole mod.

local Mimics     = Ext.Require("MonsterJam/Common/Mimics.lua")
local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Patrols    = Ext.Require("MonsterJam/Common/Patrols.lua")
local Log        = Helpers.Logger("Listeners")
local LogEntity  = Helpers.Logger("Entities")

local LEVEL_MODULES = {
    WLD_Main_A = Ext.Require("MonsterJam/Levels/Wildlands.lua"),      -- Act 1: Wilderness, Underdark, Grymforge
    CRE_Main_A = Ext.Require("MonsterJam/Levels/Crechelands.lua"),    -- Act 1b: Mountain Pass and Creche
    SCL_Main_A = Ext.Require("MonsterJam/Levels/Shadowlands.lua"),    -- Act 2: Shadow-Cursed Lands
    BGO_Main_A = Ext.Require("MonsterJam/Levels/Rivingtonlands.lua"), -- Act 3: Rivington
    CTY_Main_A = Ext.Require("MonsterJam/Levels/Citylands.lua"),      -- Act 3b: Lower City
    END_Main   = Ext.Require("MonsterJam/Levels/Brainlands.lua"),     -- Act 3c: Upper City
}

-- The level you're on and its file. Set every time a level finishes loading
local level
local current = {}

-- Runs the current level's handler for an event, if it has one
local function Dispatch(handler, ...)
    local levelHandler = current[handler]
    if levelHandler then
        levelHandler(...)
    end
end

-- Logs anything that's in Encounters.lua
local function LogEntityEvent(what, object)
    if not level or not Logger:IsLogLevelEnabled(Logger.PrintTypes.DEBUG) then
        return
    end
    local label, name = Encounters.Find(object, string.sub(level, 1, 3))
    if label then
        LogEntity("%s: [%s] %s %n", what, label, name, object)
    end
end

-- ==================================== Loading ====================================

Ext.Events.SessionLoaded:Subscribe(function()
    Log("Session loaded")
end)

--[[
Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function(level_name, is_editor_mode)
    Patrols.LevelStarted(level_name)
    level = level_name
    current = LEVEL_MODULES[level_name] or {}
    Log("Level loaded: %s", level_name)
    local code = string.sub(level_name, 1, 3)
    Encounters.Restore(code)
    Mimics.Create(level_name)
    Dispatch("Load")
    Encounters.Hide(code)
end)]]
Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function(level_name)
    Patrols.LevelStarted(level_name)
    level = level_name
    current = LEVEL_MODULES[level_name] or {}
    Log("Level loaded: %s", level_name)
    local code = string.sub(level_name, 1, 3)
    Encounters.Restore(code)
    Mimics.Create(level_name)
    Dispatch("Load")
    Encounters.Hide(code)
end)

--[[
Ext.Osiris.RegisterListener("LevelUnloading", 1, "before", function(level_name)
    Patrols.LevelUnloading()
end)]]
Ext.Osiris.RegisterListener("LevelUnloading", 1, "before", function()
    Patrols.LevelUnloading()
end)

-- Immediate disabling/enabling of encounters, no loading required
-- Heads up: turning an encounter off halfway through its event doesn't stop the event's timers, so anything
-- they put on stage afterwards (bulette hatchlings, Lolth's drow, Balthazar's zombies...) still shows up.
-- Hide catches them on the next level load, it's just not immediate for those.
if Ext.ModEvents.BG3MCM then
    Ext.ModEvents.BG3MCM["MCM_Setting_Saved"]:Subscribe(function(payload)
        if payload.modUUID ~= ModuleUUID or not level then
            return
        end
        Log("MCM %s set to %s", payload.settingId, tostring(payload.value))
        local code = string.sub(level, 1, 3)
        Encounters.Restore(code)
        -- Added: some encounters only get set on stage (or started) in the level's Load, like Team Trajectile. If it was off
        -- when the level loaded, Hide never wrote it down, so Restore had nothing to bring back. Same order as loading.
        Dispatch("OnSettingSaved", payload.settingId)
        Encounters.Hide(code)
        Ext.Timer.WaitFor(500, Patrols.Restart)
    end)
end

-- ==================================== Combat ====================================

-- Patrols need to drop their moves before the fight starts
--[[
Ext.Osiris.RegisterListener("EnteredCombat", 2, "before", function(object, combat)
    Patrols.EnteredCombat(object)
end)]]
Ext.Osiris.RegisterListener("EnteredCombat", 2, "before", function(object)
    Patrols.EnteredCombat(object)
end)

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

--[[
Ext.Osiris.RegisterListener("AttackedBy", 7, "after", function(defender, attackerOwner, attacker2, damageType, damageAmount, damageCause, storyActionID)
    Mimics.TurnIntoMimic(defender, attackerOwner)
    Dispatch("OnAttackedBy", defender, attackerOwner)
end)]]
Ext.Osiris.RegisterListener("AttackedBy", 7, "after", function(defender, attackerOwner)
    Mimics.TurnIntoMimic(defender, attackerOwner)
    Dispatch("OnAttackedBy", defender, attackerOwner)
end)

--[[
Ext.Osiris.RegisterListener("LeftCombat", 2, "after", function(object, combatGuid)
    Patrols.LeftCombat(object)
end)]]
Ext.Osiris.RegisterListener("LeftCombat", 2, "after", function(object)
    Patrols.LeftCombat(object)
end)

Ext.Osiris.RegisterListener("CombatEnded", 1, "after", function(combatGuid)
    Dispatch("OnCombatEnded", combatGuid)
end)

Ext.Osiris.RegisterListener("Died", 1, "after", function(character)
    LogEntityEvent("Died", character)
    Patrols.Died(character)
    Dispatch("OnDied", character)
end)

Ext.Osiris.RegisterListener("Resurrected", 1, "after", function(character)
    LogEntityEvent("Resurrected", character)
end)

-- ==================================== Seeing things ====================================

--[[
Ext.Osiris.RegisterListener("Saw", 3, "after", function(character, targetcharacter, targetwassneaking)
    Dispatch("OnSaw", character, targetcharacter)
end)]]
Ext.Osiris.RegisterListener("Saw", 3, "after", function(character, targetcharacter)
    Dispatch("OnSaw", character, targetcharacter)
end)

-- Fires for every status on everything, so each level only checks its own statuses
--[[
Ext.Osiris.RegisterListener("StatusApplied", 4, "before", function(object, status, cause, storyActionID)
    Dispatch("OnStatusApplied", object, status, cause)
end)]]
Ext.Osiris.RegisterListener("StatusApplied", 4, "before", function(object, status, cause)
    Dispatch("OnStatusApplied", object, status, cause)
end)

--[[
Ext.Osiris.RegisterListener("RollResult", 6, "after", function(eventName, roller, rollsubject, resultType, isActiveRoll, criticality)
    Dispatch("OnRollResult", eventName, roller, rollsubject, resultType, isActiveRoll)
end)]]
Ext.Osiris.RegisterListener("RollResult", 6, "after", function(eventName, roller, rollsubject, resultType, isActiveRoll)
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

--[[
Ext.Osiris.RegisterListener("DestroyedBy", 4, "before", function(item, destroyer, destroyerOwner, storyActionID)
    Mimics.TurnIntoMimic(item, destroyer)
    Dispatch("OnDestroyedBy", item, destroyer)
end)]]
Ext.Osiris.RegisterListener("DestroyedBy", 4, "before", function(item, destroyer)
    Mimics.TurnIntoMimic(item, destroyer)
    Dispatch("OnDestroyedBy", item, destroyer)
end)

--[[
Ext.Osiris.RegisterListener("AddedTo", 3, "after", function(object, inventoryHolder, addType)
    Dispatch("OnAddedTo", object, inventoryHolder)
end)]]
Ext.Osiris.RegisterListener("AddedTo", 3, "after", function(object, inventoryHolder)
    Dispatch("OnAddedTo", object, inventoryHolder)
end)

Ext.Osiris.RegisterListener("CharacterLootedCharacter", 2, "after", function(player, lootedCharacter)
    Dispatch("OnCharacterLootedCharacter", player, lootedCharacter)
end)

Ext.Osiris.RegisterListener("GameBookInterfaceClosed", 2, "after", function(item, character)
    Dispatch("OnGameBookInterfaceClosed", item, character)
end)

--[[
Ext.Osiris.RegisterListener("UsingSpellOnTarget", 6, "after", function(caster, target, spell, spellType, spellElement, storyActionID)
    Dispatch("OnUsingSpellOnTarget", caster, target, spell)
end)]]
Ext.Osiris.RegisterListener("UsingSpellOnTarget", 6, "after", function(caster, target, spell)
    Dispatch("OnUsingSpellOnTarget", caster, target, spell)
end)

-- ==================================== Everything else ====================================

Ext.Osiris.RegisterListener("DialogStartRequested", 2, "after", function(target, player)
    Dispatch("OnDialogStartRequested", target, player)
end)

--[[
Ext.Osiris.RegisterListener("FlagSet", 3, "after", function(flag, speaker, dialogInstance)
    Dispatch("OnFlagSet", flag)
end)]]
Ext.Osiris.RegisterListener("FlagSet", 3, "after", function(flag)
    Dispatch("OnFlagSet", flag)
end)

Ext.Osiris.RegisterListener("EntityEvent", 2, "before", function(object, event)
    Patrols.MoveDone(object, event)
    Dispatch("OnEntityEvent", object, event)
end)

Ext.Osiris.RegisterListener("WentOnStage", 2, "after", function(object, isOnStageNow)
    LogEntityEvent(isOnStageNow == 1 and "On stage" or "Off stage", object)
    Patrols.WentOnStage(object, isOnStageNow)
    Dispatch("OnWentOnStage", object, isOnStageNow)
end)
