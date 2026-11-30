-- ==================================== Listeners ====================================
-- Every Osiris event the mod cares about, registered once for the whole mod.
-- Only the functions for the level you're on get called, and each one just returns if the event isn't for it.

local Mimics = Ext.Require("MonsterJam/Common/Mimics.lua")
local WLD    = Ext.Require("MonsterJam/Wildlands.lua")      -- Act 1: Wilderness, Underdark, Grymforge
local CRE    = Ext.Require("MonsterJam/Crechelands.lua")    -- Act 1b: Mountain Pass and Creche
local SCL    = Ext.Require("MonsterJam/Shadowlands.lua")    -- Act 2: Shadow-Cursed Lands
local BGO    = Ext.Require("MonsterJam/Rivingtonlands.lua") -- Act 3: Rivington
local CTY    = Ext.Require("MonsterJam/Citylands.lua")      -- Act 3b: Lower City
local END    = Ext.Require("MonsterJam/Brainlands.lua")     -- Act 3c: Upper City

local Helpers    = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua") or {}
local UUID       = Helpers.UUID
local Log        = Helpers.Logger("Listeners")
local LogEntity  = Helpers.Logger("Entities")

-- The level you're on. Set every time a level finishes loading
local level

-- Anything in the encounter list or named MMM_ gets logged
local function LogEntityEvent(what, object)
    if type(object) ~= "string" then
        return
    end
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
    if level == "WLD_Main_A" then
        WLD.Load()
    elseif level == "CRE_Main_A" then
        CRE.Load()
    elseif level == "SCL_Main_A" then
        SCL.Load()
    elseif level == "BGO_Main_A" then
        BGO.Load()
    elseif level == "CTY_Main_A" then
        CTY.Load()
    elseif level == "END_Main" then
        END.Load()
    end
end)

-- ==================================== Combat ====================================

Ext.Osiris.RegisterListener("EnteredCombat", 2, "after", function(object, combat)
    LogEntityEvent("Entered combat", object)
    if level == "WLD_Main_A" then
        WLD.FlayerAmbushFight(object)            -- 5
        WLD.GoblinAmbushFight(object)            -- 6
        WLD.BugbearChampionFight(object, combat) -- 18
        WLD.GnollBackdoorCancel(object)          -- 31
        WLD.DrowAmbushFight(object)              -- 32
        WLD.DragonJoinsFight(object)             -- 33
        WLD.DuergarMarchFight(object)            -- 36
    elseif level == "CRE_Main_A" then
        CRE.MountainChickenFight(object)         -- 1
        CRE.GondolaFight(object)                 -- 4
        CRE.PrisonBreakFight(object)             -- 10
    elseif level == "SCL_Main_A" then
        SCL.ZombieChatterFight(object)           -- 11
    elseif level == "BGO_Main_A" then
        BGO.TrajectileFight(object)              -- 1
    end
end)

-- Alive from script load regardless of when combat started
Ext.Osiris.RegisterListener("CombatRoundStarted", 2, "after", function(combatGuid, round)
    if level == "WLD_Main_A" then
        if round == 2 then
            WLD.ZakrugReinforcements() -- 9
            WLD.ItsComplicated()       -- 21
        elseif round == 3 then
            WLD.SpawnOof()             -- 9
        end
    elseif level == "CRE_Main_A" then
        if round == 3 then
            CRE.AbsoluteMarch()        -- 2
        end
        CRE.MadHandPunRound(round)     -- 11
    end
end)

Ext.Osiris.RegisterListener("TurnStarted", 1, "before", function(object)
    if level == "CRE_Main_A" then
        CRE.MadHandTurn(object)           -- 11
        CRE.DawnmasterTurn(object)        -- 12
    elseif level == "SCL_Main_A" then
        SCL.SpiderKingTurnStarted(object) -- 12
    elseif level == "CTY_Main_A" then
        CTY.TeamTrajectileLoss(object)    -- 1
    end
end)

Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object)
    if level == "WLD_Main_A" then
        WLD.OofTurn(object) -- 9
    end
end)

Ext.Osiris.RegisterListener("AttackedBy", 7, "after",
    function(defender, attackerOwner, attacker2, damageType, damageAmount, damageCause, storyActionID)
        if level == "SCL_Main_A" then
            SCL.BalthazarAttacked(defender, attackerOwner) -- 11
        end
    end)

Ext.Osiris.RegisterListener("CombatEnded", 1, "after", function(combatGuid)
    if level == "SCL_Main_A" then
        SCL.RelightGraveyardTorches() -- 11
    end
end)

Ext.Osiris.RegisterListener("Died", 1, "after", function(character)
    LogEntityEvent("Died", character)
    if level == "WLD_Main_A" then
        WLD.TrajectileDied(character)      -- 3
        WLD.SpiderHordeDied(character)     -- 30
        WLD.MimicBossDied(character)       -- 40
        WLD.GrymDied(character)            -- 43
        WLD.GreggDied(character)           -- Boss 1
    elseif level == "CRE_Main_A" then
        CRE.TrajectileDied(character)      -- 5
        CRE.SpiritualWeaponDied(character) -- 9
        CRE.DawnmasterDied(character)      -- 12
    elseif level == "SCL_Main_A" then
        SCL.SpiderKingDied(character)      -- 12
        SCL.TrajectileDied(character)      -- 14
    elseif level == "BGO_Main_A" then
        BGO.TrajectileDied(character)      -- 1
    end
end)

Ext.Osiris.RegisterListener("Resurrected", 1, "after", function(character)
    LogEntityEvent("Resurrected", character)
end)

-- ==================================== Seeing things ====================================

Ext.Osiris.RegisterListener("Saw", 3, "after", function(character, targetcharacter, targetwassneaking)
    if level == "WLD_Main_A" then
        WLD.GoblinAmbushSpring(character, targetcharacter)   -- 6
        WLD.ChickenRunSpotted(character, targetcharacter)    -- 28
        WLD.GnollBackdoorSpotted(character, targetcharacter) -- 31
        WLD.DrowAmbushSpring(character, targetcharacter)     -- 32
    elseif level == "SCL_Main_A" then
        SCL.ChildWraithSeen(character, targetcharacter)      -- 7
        SCL.MausoleumSeen(character, targetcharacter)        -- 13
    elseif level == "BGO_Main_A" then
        BGO.PatrolSeen(character, targetcharacter)           -- 7
    end
end)

local function IsParty(object)
    return Osi.IsTagged(object, "25bf5042-5bf6-4360-8df8-ab107ccb0d37") == 1
end

-- Fires for every status on everything, so the status name gets checked here before calling anything.
-- Every status here only exists on its own level, so there's no level check
Ext.Osiris.RegisterListener("StatusApplied", 4, "before", function(object, status, cause, storyActionID)
    -- Act 1: Wilderness, Underdark, Grymforge
    if status == "MMM_DETECTION_CRASH" then                    -- 6
        WLD.GoblinAmbushRoll(object, cause)
    elseif status == "MMM_DETECTION_DROW1" then                -- 32
        WLD.DrowAmbushRoll(1, object, cause)
    elseif status == "MMM_DETECTION_DROW2" then
        WLD.DrowAmbushRoll(2, object, cause)
    elseif status == "MMM_DETECTION_DROW3" then
        WLD.DrowAmbushRoll(3, object, cause)
    elseif status == "MMM_DETECTION_DUERGAR1" then             -- 36
        WLD.DuergarMarch(1, cause)
    elseif status == "MMM_DETECTION_DUERGAR2" then
        WLD.DuergarMarch(2, cause)
    elseif status == "MMM_DETECTION_BULETTE" then              -- 39
        WLD.BuletteHatch()
    elseif status == "BURNING" and level == "WLD_Main_A" then  -- Boss 2
        WLD.CandleLit(object)

    -- Act 1b: Mountain Pass and Creche
    elseif status == "MMM_DETECTION_MOUNTAINBATTLEFIELD" or
        status == "MMM_DETECTION_MOUNTAINBATTLEFIELD2" then    -- 2
        CRE.MountainArmyMarch()
    elseif status == "MMM_DETECTION_MOUNTAINSHADOWCURSED" then -- 3
        CRE.ShadowKnightDoor()
    elseif status == "MMM_DETECTION_GISHRA" then               -- 8
        CRE.GishraAmbush()
    elseif status == "MMM_DETECTION_DAWNMASTER" then           -- 12
        CRE.DawnmasterTrigger()

    -- Act 2: Shadow-Cursed Lands
    elseif status == "MMM_DETECTION_UNDEADDRUIDS" then         -- 4
        SCL.RaiseDruids()
    elseif status == "MMM_DETECTION_MEAZELS" then              -- 6
        SCL.MeazelsAmbush()
    elseif status == "MMM_DETECTION_BALTHAZAR" then            -- 11
        SCL.BalthazarEventTown()
    elseif status == "MMM_DETECTION_THIEFTRIOPIXIE" then       -- 14
        if IsParty(object) then
            SCL.ThiefPixieLeaves()
        end

    -- Act 3: Rivington
    elseif status == "MMM_DETECTION_SAHUAGIN1" then            -- 3
        BGO.SeaCreatureAmbush1()
    elseif status == "MMM_DETECTION_SAHUAGIN2" then            -- 4
        BGO.SeaCreatureAmbush2()

    -- Act 3b: Lower City
    elseif status == "MMM_DETECTION_THIEFTRIOBOSS" then        -- 1
        if IsParty(object) then
            CTY.TeamTrajectileBoss()
        end
    elseif status == "MMM_DETECTION_THIEFTRIOJAIL" then        -- 1
        if IsParty(object) then
            CTY.TrajectileJailTaunt()
        end

    -- Act 3c: Upper City
    elseif status == "MMM_DETECTION_THIEFTRIOEND" then         -- 2
        if IsParty(object) then
            END.TrioArrives(object)
        end
    end
end)

-- TODO: Shouldn't they just be hidden instead of Invisible? (This is based on vanilla stuff and Invisible is used there... but is that good enough?)
-- Roll names are all our own, so like statuses there's no level check
Ext.Osiris.RegisterListener("RollResult", 6, "after",
    function(eventName, roller, rollsubject, resultType, isActiveRoll, criticality)
        -- Act 1: Wilderness, Underdark, Grymforge
        if eventName == "AMBUSHROLL" then           -- 6
            WLD.GoblinAmbushRollResult(resultType)
        elseif eventName == "DROWROLL1" then        -- 32
            WLD.DrowAmbushRollResult(1, resultType)
        elseif eventName == "DROWROLL2" then
            WLD.DrowAmbushRollResult(2, resultType)
        elseif eventName == "DROWROLL3" then
            WLD.DrowAmbushRollResult(3, resultType)
        elseif eventName == "DUERGARROLL1" then     -- 36
            WLD.DuergarRollResult(1, resultType)
        elseif eventName == "DUERGARROLL2" then
            WLD.DuergarRollResult(2, resultType)
        elseif eventName == "CAVEINROLL" then       -- 37
            WLD.CaveInRollResult(resultType)

        -- Act 1b: Mountain Pass and Creche
        elseif eventName == "GondolaRoll" then      -- 4
            CRE.GondolaRollResult(resultType)
        elseif eventName == "GishraDetectRoll" then -- 8
            CRE.GishraRollResult(roller, resultType)
        elseif eventName == "DawnmasterRoll" then   -- 12
            CRE.DawnmasterRollResult(resultType)

        -- Act 2: Shadow-Cursed Lands
        elseif eventName == "ChildWrathRoll" then   -- 7
            SCL.ChildWraithRollResult(roller, resultType)

        -- Act 3: Rivington
        elseif eventName == "SeaCreature1Roll" then -- 3
            BGO.SeaCreatureRollResult(roller, resultType)
        elseif eventName == "SeaCreature2Roll" then -- 4
            BGO.SeaCreatureRollResult(roller, resultType)
        elseif eventName == "BODERoll" then         -- 6
            BGO.BodeRollResult(roller, resultType)
        end

        -- Vanilla roll on the hidden door, so it's matched on what was rolled against rather than the name
        if level == "CRE_Main_A" then
            CRE.LathanderRoll(rollsubject, resultType, isActiveRoll) -- 9
        end
    end)

-- ==================================== Items ====================================

Ext.Osiris.RegisterListener("Opened", 1, "before", function(item)
    if level == "WLD_Main_A" then
        WLD.VoyeurBarrelOpened(item) -- 21
    elseif level == "CTY_Main_A" then
        CTY.PrisonDoorOpened(item)   -- 1
    end
end)

-- Open item listener
-- Ext.Osiris.RegisterListener("Opened", 1, "before", function(item)
--     if item == BODE then
-- -- print("BODE WORKING")
--     end
-- end)

Ext.Osiris.RegisterListener("UseStarted", 2, "after", function(character, item)
    Mimics.TurnIntoMimic(item, character)
    if level == "WLD_Main_A" then
        WLD.BossMarkerUsed(character, item) -- 33, 43
    elseif level == "SCL_Main_A" then
        SCL.ToiletDoorUsed(character, item) -- 2
        SCL.SquirrelChest(item)             -- 8
    end
end)

Ext.Osiris.RegisterListener("DestroyedBy", 4, "before", function(item, destroyer, destroyerOwner, storyActionID)
    Mimics.TurnIntoMimic(item, destroyer)
    if level == "WLD_Main_A" then
        WLD.VoyeurBarrelBroken(item)          -- 21
        WLD.BossMarkerBroken(item)            -- 33, 43
        WLD.CaveInRockBroken(item, destroyer) -- 37
        WLD.MithralVeinBroken(item)           -- 41
    elseif level == "SCL_Main_A" then
        SCL.SquirrelChest(item)               -- 8
    end
end)

Ext.Osiris.RegisterListener("AddedTo", 3, "after", function(object, inventoryHolder, addType)
    if level == "SCL_Main_A" then
        SCL.RingReturned(object, inventoryHolder) -- 10
    end
end)

Ext.Osiris.RegisterListener("CharacterLootedCharacter", 2, "after", function(player, lootedCharacter)
    if level == "BGO_Main_A" then
        BGO.ChickenLooted(lootedCharacter) -- 2
    end
end)

Ext.Osiris.RegisterListener("GameBookInterfaceClosed", 2, "after", function(item, character)
    if level == "BGO_Main_A" then
        BGO.BodeClosed(item, character) -- 6
    end
end)

Ext.Osiris.RegisterListener("UsingSpellOnTarget", 6, "after",
    function(caster, target, spell, spellType, spellElement, storyActionID)
        if level == "WLD_Main_A" and spell == "MMM_Target_CONSUMEBULETTE" then
            WLD.ConsumeBulette(target) -- 39
        end
    end)

-- ==================================== Everything else ====================================

Ext.Osiris.RegisterListener("DialogStartRequested", 2, "after", function(target, player)
    if level == "SCL_Main_A" then
        SCL.EllieMayTalk(target, player) -- 10
    elseif level == "END_Main" then
        END.TrioJoins(target, player)    -- 2
    end
end)

Ext.Osiris.RegisterListener("FlagSet", 3, "after", function(flag, speaker, dialogInstance)
    if level == "WLD_Main_A" then
        WLD.GreggFlagSet(flag) -- Boss 1
    elseif level == "CRE_Main_A" then
        CRE.FerryFlagSet(flag) -- 4
    end
end)

Ext.Osiris.RegisterListener("EntityEvent", 2, "before", function(object, event)
    if level == "WLD_Main_A" then
        if event == "DEN_RaidingParty_ZevlorUsedHorn" then
            WLD.GroveGuardians()               -- 9
        end
    elseif level == "CRE_Main_A" then
        CRE.DawnmasterTargeting(object, event) -- 12
    end
end)

Ext.Osiris.RegisterListener("WentOnStage", 2, "after", function(object, isOnStageNow)
    LogEntityEvent(isOnStageNow == 1 and "On stage" or "Off stage", object)
    if level == "WLD_Main_A" then
        WLD.GrymOnStage(object) -- 43
    end
end)
