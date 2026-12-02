-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("WLD")
local Null     = Data.Null
local Factions = Data.Factions
local Flags    = Data.Flags
local Tags     = Data.Tags
local DCs      = Data.DCs
local Text     = Data.Text

local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead     = Helpers.CountDead
local AllDead       = Helpers.AllDead
local InList        = Helpers.InList
local DisplayName   = Helpers.DisplayName
local Print         = Helpers.Print
local Notify        = Helpers.Notify
local MessageBox    = Helpers.MessageBox
local OnLevel       = Helpers.OnLevel("WLD_Main_A")
local EncounterOn   = Encounters.EncounterOn("WLD")
local Log           = Helpers.Logger("WLD")

local GetEventState, SetEventState = Helpers.EventState("WildlandsEvents", Log)

local WLD = {}
local running = {}

-- ==================================== Stuff ====================================

--Everything to run on first load
local function InitiateMonsters()
    Osi.SetOnStage(E.Oof, 0)
    Osi.SetOnStage(E.Bogsnap, 0)
    Osi.SetOnStage(E.Slegbezzle, 0)
    Osi.SetOnStage(E.Chickenrunner, 0)
    Osi.SetOnStage(E.Chicken1, 0)
    Osi.SetOnStage(E.Chicken2, 0)
    Osi.SetOnStage(E.Chicken3, 0)
    Osi.SetOnStage(E.Chicken4, 0)
    Osi.SetOnStage(E.Chicken5, 0)
    Osi.SetOnStage(E.OlGregg, 0)
    Osi.SetOnStage(E.DSpider11, 0)
    Osi.SetOnStage(E.DSpider12, 0)
    Osi.SetOnStage(E.DSpider13, 0)
    Osi.SetOnStage(E.DSpider14, 0)
    Osi.SetOnStage(E.DSpider15, 0)
    Osi.SetOnStage(E.DSpider16, 0)
    Osi.SetOnStage(E.DSpider17, 0)
    Osi.SetOnStage(E.DSpider18, 0)
    Osi.SetOnStage(E.DSpider19, 0)
    Osi.SetOnStage(E.DSpider110, 0)
    Osi.SetOnStage(E.DSpider111, 0)
    Osi.SetOnStage(E.DSpider112, 0)
    Osi.SetOnStage(E.DSpider21, 0)
    Osi.SetOnStage(E.DSpider22, 0)
    Osi.SetOnStage(E.DSpider23, 0)
    Osi.SetOnStage(E.DSpider24, 0)
    Osi.SetOnStage(E.DSpider25, 0)
    Osi.SetOnStage(E.DSpider26, 0)
    Osi.SetOnStage(E.DSpider27, 0)
    Osi.SetOnStage(E.DSpider28, 0)
    Osi.SetOnStage(E.DSpider29, 0)
    Osi.SetOnStage(E.DSpider210, 0)
    Osi.SetOnStage(E.DSpider211, 0)
    Osi.SetOnStage(E.DSpider212, 0)
    Osi.SetOnStage(E.WeakBeholder, 0)
    Osi.SetOnStage(E.LolthRanger, 0)
    Osi.SetOnStage(E.LolthCleric, 0)
    Osi.SetOnStage(E.LolthDrider, 0)
    Osi.SetOnStage(E.Bulette1, 0)
    Osi.SetOnStage(E.Bulette2, 0)
    Osi.SetOnStage(E.Bulette3, 0)
    Osi.SetOnStage(E.Bulette4, 0)
    Osi.SetOnStage(E.Bulette5, 0)
    Osi.SetOnStage(E.Bulette6, 0)
    Osi.SetOnStage(E.Bulette7, 0)
    Osi.SetOnStage(E.Bulette8, 0)
    Osi.SetOnStage(E.Bulette9, 0)
    Osi.SetOnStage(E.MegaMimic, 0)
    Osi.SetOnStage(E.LavaElemental, 0)
    Osi.SetOnStage(E.Grym2, 0)
    Osi.SetOnStage(E.ForgeGhost1, 0)
    Osi.SetOnStage(E.ForgeGhost2, 0)
    Osi.SetOnStage(E.JuvDragon, 0)
end

--Things to run each time the map loads
local function ModifyMonsters()
    Osi.PROC_SelfHealing_Disable(E.LostID)
    Osi.PROC_SelfHealing_Disable(E.AmbushMF)
    Osi.PROC_SelfHealing_Disable(E.AmbushID1)
    Osi.PROC_SelfHealing_Disable(E.AmbushID2)
    Osi.PROC_SelfHealing_Disable(E.BackdoorGnoll1)
    Osi.PROC_SelfHealing_Disable(E.BackdoorGnoll2)
    Osi.PROC_SelfHealing_Disable(E.BackdoorGnoll3)
    Ext.Timer.WaitFor(100, function()
        -- Osi.SetHitpointsPercentage(LostID, 60.0)
        Osi.SetHitpointsPercentage(E.LostID, 45.0)
        -- Osi.SetHitpointsPercentage(AmbushMF, 50.0)
        Osi.SetHitpointsPercentage(E.AmbushMF, 35.0)
        -- Osi.SetHitpointsPercentage(AmbushID1, 60.0)
        Osi.SetHitpointsPercentage(E.AmbushID1, 45.0)
        -- Osi.SetHitpointsPercentage(AmbushID2, 60.0)
        Osi.SetHitpointsPercentage(E.AmbushID2, 45.0)
    end)
    Osi.AddBoosts(E.AmbushID1, "StatusImmunity(BURNING)", "", E.AmbushID1) -- prevent Intellect Devourers from being damaged in case they walk through fire surface
    Osi.AddBoosts(E.AmbushID2, "StatusImmunity(BURNING)", "", E.AmbushID2) -- prevent Intellect Devourers from being damaged in case they walk through fire surface
end

--if anything needs to be removed
local function RemoveItems()
    Osi.SetOnStage("91995501-aae2-4de9-97d3-f7c3f228c004", 0)
    Osi.SetOnStage("aff0d85e-5f14-4bbd-b7f0-eccde077e2c3", 0)
    Osi.SetOnStage("PUZ_Underdark_Mushroom_Timmask_B_003_54e4f416-1212-43a6-9544-6a6bdde1a17b", 0)
    Osi.SetOnStage("PUZ_Underdark_Mushroom_Timmask_A_002_f2707952-6099-40ff-9f48-314b05c4e07c", 0)
end

--set urinating goblin animation
local function UrinatingGoblin()
    if (Osi.IsDead(E.GoblinPee) == 0) then
        Osi.PlayLoopingAnimation(E.GoblinPee, "CUST_Stretching_01_9af703b0-c02f-4c17-bfee-7e11f1f80d6b",
            "CUST_Urinating_01_d7b689ac-2183-4c62-a481-eb5db76ac243",
            "CUST_Stretching_01_9af703b0-c02f-4c17-bfee-7e11f1f80d6b", "", "", "", "")
    end
end

-- Each party member rolls once as they walk into an ambush aura, until someone spots it or it springs
-- TODO: Move to Helpers.lua so Crechelands can use it for Gish'ra
-- TODO: Shouldn't they just be hidden instead of Invisible? (This is based on vanilla stuff and Invisible is used there... but is that good enough?)
local function AmbushRoll(character, ambusher, flag, tag, difficulty, rollName)
    if Osi.GetFlag(flag, Null) == 1 or Osi.IsTagged(character, tag) == 1 then
        return
    end
    Osi.SetTag(character, tag)
    Log("%n rolls Perception for %s", character, rollName)
    Osi.RequestPassiveRoll(character, ambusher, "", "Perception", difficulty, 0, rollName)
end

-- ==================================== 3. Team Trajectile event #1 ====================================

--Mike Talking
-- TODO: Commented out MikeTalking function because in seemingly niche circumstances it can cause a recursive loop that lags the hell out of the game; lowkey save killer.
-- local function MikeTalking()
--     if not Osi.IsCharacter(Mike1) then
--         return
--     end

--     if Osi.IsInCombat(Mike1) == 0 then
--         SpeakOverhead(Mike1, "MMM_MIKECOMBAT")
--         Ext.Timer.WaitFor(10000, function()
--             -- Only repeat if still valid and not in combat
--             if Osi.IsInCombat(Mike1) == 0 then
--                 MikeTalking()
--             end
--         end)
--     end
-- end

-- They get knocked down, get back up and run for it
function WLD.TrajectileDied(character)
    if UUID(character) == UUID(E.Adam1) then
        Osi.SetFlag(Flags.Act1Adam, Null, 0, 1)
        Log("Team Trajectile: Adam goes down and runs for it")
        Osi.SetCanFight(E.Adam1, 0)
        Osi.Resurrect(E.Adam1, "", 0)
        Osi.AddBoosts(E.Adam1, "Invulnerable", "", E.Adam1)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Adam1, 166.20626831055, 4.8772296905518, 265.26229858398, "Sprint", "", 0)
            SpeakOverhead(E.Adam1, "MMM_ADAMRUNAWAY1")
            Osi.ApplyStatus(E.Adam1, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Adam1, 166.20626831055, 4.8772296905518, 265.26229858398, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Adam1, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Adam1, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Liam1) then
        Osi.SetFlag(Flags.Act1Liam, Null, 0, 1)
        Log("Team Trajectile: Liam goes down and runs for it")
        Osi.SetCanFight(E.Liam1, 0)
        Osi.Resurrect(E.Liam1, "", 0)
        Osi.AddBoosts(E.Liam1, "Invulnerable", "", E.Liam1)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Liam1, 166.20626831055, 4.8772296905518, 265.26229858398, "Sprint", "", 0)
            SpeakOverhead(E.Liam1, "MMM_LIAMRUNAWAY1")
            Osi.ApplyStatus(E.Liam1, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Liam1, 166.20626831055, 4.8772296905518, 265.26229858398, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Liam1, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Liam1, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Mike1) then
        Osi.SetFlag(Flags.Act1Mike, Null, 0, 1)
        Log("Team Trajectile: Mike goes down and runs for it")
        Osi.SetCanFight(E.Mike1, 0)
        Osi.Resurrect(E.Mike1, "", 0)
        Osi.AddBoosts(E.Mike1, "Invulnerable", "", E.Mike1)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Mike1, 166.20626831055, 4.8772296905518, 265.26229858398, "Sprint", "", 0)
            SpeakOverhead(E.Mike1, "MMM_MIKERUNAWAY1")
            Osi.ApplyStatus(E.Mike1, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Mike1, 166.20626831055, 4.8772296905518, 265.26229858398, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Mike1, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Mike1, 0)
                    end)
                end)
            end)
        end)
    end
end

-- ==================================== 5. Mind flayer ambush ====================================

--Intellect devourer 1 moving randomly
local function ID1WalkAround()
    if not OnLevel() then
        return
    end
    if ((Osi.IsDead(E.AmbushID1) == 0) and Osi.IsInCombat(E.AmbushID1) == 0) then
        local ID1RandomNumber = Ext.Math.Random(1, 6)
        if ID1RandomNumber == 1 then
            Osi.CharacterMoveToPosition(E.AmbushID1, 175.19821166992, 11.845703125, 321.48937988281, "Walk", "", 0)
        elseif ID1RandomNumber == 2 then
            Osi.CharacterMoveToPosition(E.AmbushID1, 178.29122924805, 11.8056640625, 326.66683959961, "Walk", "", 0)
        elseif ID1RandomNumber == 3 then
            Osi.CharacterMoveToPosition(E.AmbushID1, 183.79467773438, 12.64453125, 324.28033447266, "Walk", "", 0)
        elseif ID1RandomNumber == 4 then
            Osi.CharacterMoveToPosition(E.AmbushID1, 171.04406738281, 12.0458984375, 324.17138671875, "Walk", "", 0)
        elseif ID1RandomNumber == 5 then
            Osi.CharacterMoveToPosition(E.AmbushID1, 173.46469116211, 12.380859375, 332.41180419922, "Walk", "", 0)
        elseif ID1RandomNumber == 6 then
            Osi.CharacterMoveToPosition(E.AmbushID1, 179.89080810547, 11.873046875, 320.41668701172, "Walk", "", 0)
        end
        local ID1WaitTImer = Ext.Math.Random(1, 6)
        if ID1WaitTImer == 1 then
            Ext.Timer.WaitFor(6000, function()
                ID1WalkAround()
            end)
        elseif ID1WaitTImer == 2 then
            Ext.Timer.WaitFor(4000, function()
                ID1WalkAround()
            end)
        elseif ID1WaitTImer == 3 then
            Ext.Timer.WaitFor(6000, function()
                ID1WalkAround()
            end)
        elseif ID1WaitTImer == 4 then
            Ext.Timer.WaitFor(8000, function()
                ID1WalkAround()
            end)
        elseif ID1WaitTImer == 5 then
            Ext.Timer.WaitFor(10000, function()
                ID1WalkAround()
            end)
        elseif ID1WaitTImer == 6 then
            Ext.Timer.WaitFor(12000, function()
                ID1WalkAround()
            end)
        end
    end
end

--Intellect devourer 2 moving randomly
local function ID2WalkAround()
    if not OnLevel() then
        return
    end
    if ((Osi.IsDead(E.AmbushID2) == 0) and Osi.IsInCombat(E.AmbushID2) == 0) then
        local ID1RandomNumber = Ext.Math.Random(1, 6)
        if ID1RandomNumber == 1 then
            Osi.CharacterMoveToPosition(E.AmbushID2, 175.19821166992, 11.845703125, 321.48937988281, "Walk", "", 0)
        elseif ID1RandomNumber == 2 then
            Osi.CharacterMoveToPosition(E.AmbushID2, 178.29122924805, 11.8056640625, 326.66683959961, "Walk", "", 0)
        elseif ID1RandomNumber == 3 then
            Osi.CharacterMoveToPosition(E.AmbushID2, 183.79467773438, 12.64453125, 324.28033447266, "Walk", "", 0)
        elseif ID1RandomNumber == 4 then
            Osi.CharacterMoveToPosition(E.AmbushID2, 171.04406738281, 12.0458984375, 324.17138671875, "Walk", "", 0)
        elseif ID1RandomNumber == 5 then
            Osi.CharacterMoveToPosition(E.AmbushID2, 173.46469116211, 12.380859375, 332.41180419922, "Walk", "", 0)
        elseif ID1RandomNumber == 6 then
            Osi.CharacterMoveToPosition(E.AmbushID2, 179.89080810547, 11.873046875, 320.41668701172, "Walk", "", 0)
        end
        local ID1WaitTImer = Ext.Math.Random(1, 6)
        if ID1WaitTImer == 1 then
            Ext.Timer.WaitFor(6000, function()
                ID2WalkAround()
            end)
        elseif ID1WaitTImer == 2 then
            Ext.Timer.WaitFor(4000, function()
                ID2WalkAround()
            end)
        elseif ID1WaitTImer == 3 then
            Ext.Timer.WaitFor(6000, function()
                ID2WalkAround()
            end)
        elseif ID1WaitTImer == 4 then
            Ext.Timer.WaitFor(8000, function()
                ID2WalkAround()
            end)
        elseif ID1WaitTImer == 5 then
            Ext.Timer.WaitFor(10000, function()
                ID2WalkAround()
            end)
        elseif ID1WaitTImer == 6 then
            Ext.Timer.WaitFor(12000, function()
                ID2WalkAround()
            end)
        end
    end
end

-- The patrolling Intellect Devourers lose their fire immunity once the fight starts
function WLD.FlayerAmbushFight(object)
    if UUID(object) == UUID(E.AmbushID1) then
        Osi.RemoveBoosts(E.AmbushID1, "StatusImmunity(BURNING)", 0, "", E.AmbushID1)
        Log("Mind flayer ambush: Intellect Devourer 1 loses fire immunity")
    end
    if UUID(object) == UUID(E.AmbushID2) then
        Osi.RemoveBoosts(E.AmbushID2, "StatusImmunity(BURNING)", 0, "", E.AmbushID2)
        Log("Mind flayer ambush: Intellect Devourer 2 loses fire immunity")
    end
end

-- ==================================== 6. Goblin scout ambush ====================================

function WLD.GoblinAmbushFight(object)
    if UUID(object) == UUID(E.AmbushGob1) then
        Log("Goblin ambush: fight started, no more rolls")
        Osi.SetFlag(Flags.GoblinCrash, Null, 0, 1)
    end
end

function WLD.GoblinAmbushRoll(object, cause)
    AmbushRoll(object, cause, Flags.GoblinCrash, Tags.GoblinCrash, DCs.Act1Hard, "AMBUSHROLL")
end

-- Spotted them, so they lose the jump
function WLD.GoblinAmbushRollResult(resultType)
    Log("Goblin ambush roll: %s", resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        Osi.RemoveStatus(E.AmbushGob1, "INVISIBLE", "")
        Osi.RemoveStatus(E.AmbushGob2, "INVISIBLE", "")
        Osi.RemoveStatus(E.AmbushGob3, "INVISIBLE", "")
        Osi.RemoveStatus(E.AmbushGob3, "MMM_DETECTION_CRASH_AURA", "")
        Osi.SetFlag(Flags.GoblinCrash, Null, 0, 1)
    end
end

-- Not spotted, so whoever sees a player first jumps them
function WLD.GoblinAmbushSpring(character, targetcharacter)
    if ((UUID(character) == UUID(E.AmbushGob1)) or
            (UUID(character) == UUID(E.AmbushGob2)) or
            (UUID(character) == UUID(E.AmbushGob3))) then
        if ((Osi.HasActiveStatus(character, "INVISIBLE") == 1) and (Osi.IsPlayer(targetcharacter) == 1)) then
            Osi.UseSpell(character, "Projectile_EnsnaringStrike", targetcharacter)
            Log("Goblin ambush sprung on %n", targetcharacter)
            Osi.ApplyStatus(targetcharacter, "SURPRISED", 6, 0, character)
            Osi.RemoveStatus(E.AmbushGob1, "INVISIBLE", "")
            Osi.RemoveStatus(E.AmbushGob2, "INVISIBLE", "")
            Osi.RemoveStatus(E.AmbushGob3, "INVISIBLE", "")
        end
    end
end

-- ==================================== 9. Oof the clumsy ogre ====================================

local OofDestination = { 190.48854064941, 23.5986328125, 416.283203125 }

-- Runs to the edge of the fight out of combat so he isn't teleported, then gets pulled in
local function OofRunsIn()
    Log("Oof running in")
    Osi.CharacterMoveToPosition(E.Oof, OofDestination[1], OofDestination[2], OofDestination[3], "Run", "", 0)
    local function WaitForOof()
        if Osi.GetDistanceToPosition(E.Oof, OofDestination[1], OofDestination[2], OofDestination[3]) < 3 then
            Log("Oof arrived, pulling him into combat")
            Osi.SetHostileAndEnterCombat(Factions.GoblinRaiders, Factions.Zevlor, E.Oof, E.Zevlor)
            return
        end
        Ext.Timer.WaitFor(1000, WaitForOof)
    end
    Ext.Timer.WaitFor(1000, WaitForOof)
end

--Spawn Oof, once, only after Za'krug's horn
local function SpawnOof()
    if not EncounterOn(9) or running.Oof or Osi.GetFlag(Flags.Oof, Null) == 0 then
        return
    end
    if (Osi.IsDead(E.Oof) == 0) and (Osi.IsInCombat(E.Zevlor) == 1) then
        running.Oof = true
        Log("Oof joins the fight")
        Osi.SetOnStage(E.Oof, 1)
        -- Osi.AppearOutOfSightTo(Oof, Wyll, BridgeTroll, 0, "", "OOFAPPEARED", 0)
        -- Osi.TeleportToPosition(Oof, 173.67250061035, 21.856609344482, 414.58654785156, OofTeleport, 0, 0, 0, 1, 1)
        Osi.SetFaction(E.Oof, Factions.GoblinRaiders)
        Ext.Timer.WaitFor(100, OofRunsIn)
    end
end

--Za'krug call reinforcements, once, while he's alive and fighting
local function ZakrugReinforcements()
    if not EncounterOn(9) or Osi.GetFlag(Flags.Oof, Null) == 1 or Osi.IsDead(E.Zakrug) == 1 or Osi.IsInCombat(E.Zakrug) == 0 then
        return
    end
    Log("Za'krug calls reinforcements")
    Osi.SetFlag(Flags.Oof, Null, 0, 1)
    Osi.PlaySound(E.Zakrug, "II_Quest_DEN_BattleHorn")
    Osi.PlayEffect(E.Zakrug, "a5b7b36f-8033-c0cb-4767-801ab6214323", "", 2)
    Notify(Osi.GetHostCharacter(), Text.ZakrugHorn)
    -- Oof comes running once the horn's had a sec to play
    Ext.Timer.WaitFor(2000, SpawnOof)
end

--Oof clumsy roller
local function ClumsyOof(character)
    local OofClumsySelector = Ext.Math.Random(1, 6)
    Log("Oof clumsy roll: %s", OofClumsySelector)

    if OofClumsySelector == 1 then
        Osi.ApplyStatus(character, "MMM_OOFDISARMED", 6, 1, character)
    elseif OofClumsySelector == 2 then
        Osi.ApplyStatus(character, "MMM_OOFSPLINTER", 6, 1, character)
    elseif OofClumsySelector == 3 then
        Osi.ApplyStatus(character, "MMM_OOFDRUNK", 6, 1, character)
    elseif OofClumsySelector == 4 then
        Osi.ApplyStatus(character, "MMM_OOFBUMBLE", 6, 1, character)
        Osi.UseSpell(character, "MMM_Projectile_AlchemistFire_Ogre", character)
    elseif OofClumsySelector == 5 then
        Osi.ApplyStatus(character, "MMM_OOFHAMSTRING", 6, 1, character)
    elseif OofClumsySelector == 6 then
        Osi.ApplyStatus(character, "MMM_OOFSLIPPED", 6, 1, character)
    end
end

-- Oof randomly slipping and getting up
-- local function TrippyOof()
--     if (Osi.IsDead(Oof) == 0) then
--         local OofSlipRoll = Ext.Math.Random(1, 6)
--         if OofSlipRoll == 1 then
--             Osi.ApplyStatus(Oof, "PRONE", 1, 1, Oof)
--             Ext.Timer.WaitFor(2000, function()
--                 Osi.RemoveStatus(Oof, "PRONE", "")
--             end)
--         end
--         Ext.Timer.WaitFor(8000, function()
--             TrippyOof()
--         end)
--     elseif (Osi.IsDead(Oof) == 1) then
--         -- print("RIP Oof - Slipped and fell too many times.")
--         return
--     end
-- end

--Zevlor summoning more units
local function GroveGuardians()
    return
end

-- Za'krug's horn calls him in
WLD.ZakrugReinforcements = ZakrugReinforcements

function WLD.OofTurn(object)
    if UUID(object) == UUID(E.Oof) then
        Ext.Timer.WaitFor(100, function()
            ClumsyOof(E.Oof)
        end)
    end
end

-- Zevlor summoning more units
WLD.GroveGuardians = GroveGuardians

-- ==================================== 18. Bugbear champion ====================================

-- Invulnerable while it's just him and Aradin's lot, normal once a player joins
function WLD.BugbearChampionFight(object, combat)
    if UUID(object) == UUID(E.BugbearChallenger) then
        running.BugbearCombat = combat
        Log("Bugbear champion fight, %s players involved", Osi.CombatGetInvolvedPlayersCount(combat))
        if Osi.CombatGetInvolvedPlayersCount(combat) == 0 then
            Osi.AddBoosts(E.BugbearChallenger, "Invulnerable", "", E.BugbearChallenger)                  --Bugbear
            Osi.AddBoosts(E.BugbearChallenger, "ActionResourceBlock(Movement)", "", E.BugbearChallenger) --Bugbear movement so he doesn't chase Remira
            Osi.AddBoosts("4faf77a0-b883-4f7b-acbf-4500973f446d", "Invulnerable", "",
                "4faf77a0-b883-4f7b-acbf-4500973f446d")                                              --Remira
            Osi.AddBoosts("534bceaf-678c-40a0-8ca9-e1134f95ba0d", "Invulnerable", "",
                "534bceaf-678c-40a0-8ca9-e1134f95ba0d")                                              --Barth
            Osi.AddBoosts("82d1b843-9e8c-48a5-9d87-caddea5c193c", "Invulnerable", "",
                "82d1b843-9e8c-48a5-9d87-caddea5c193c")                                              --Aradin
        end
    end
    --Remove bugbear immunities when player arrives
    if ((Osi.IsPlayer(object) == 1) and (combat == running.BugbearCombat)) then
        Log("%n joined the bugbear fight, invulnerability off", object)
        Osi.RemoveBoosts(E.BugbearChallenger, "Invulnerable", 0, "", E.BugbearChallenger)                  --Bugbear
        Osi.RemoveBoosts(E.BugbearChallenger, "ActionResourceBlock(Movement)", 0, "", E.BugbearChallenger) --Bugbear movement so he doesn't chase Remira
        Osi.RemoveBoosts("4faf77a0-b883-4f7b-acbf-4500973f446d", "Invulnerable", 0, "",
            "4faf77a0-b883-4f7b-acbf-4500973f446d")                                                    --Remira
        Osi.RemoveBoosts("534bceaf-678c-40a0-8ca9-e1134f95ba0d", "Invulnerable", 0, "",
            "534bceaf-678c-40a0-8ca9-e1134f95ba0d")                                                    --Barth
        Osi.RemoveBoosts("82d1b843-9e8c-48a5-9d87-caddea5c193c", "Invulnerable", 0, "",
            "82d1b843-9e8c-48a5-9d87-caddea5c193c")                                                    --Aradin
    end
end

-- ==================================== 21. It's Complicated ====================================

-- TODO: Funny dialogue for ex boyfriend and maybe the vanilla characters too?
--Ex walks over to fight, ex and bf hate each other
local function ItsComplicated()
    if not EncounterOn(21) then
        return
    end
    if ((Osi.IsDead(E.Buthir) == 0) and (Osi.IsInCombat(E.Buthir) == 1) and (Osi.IsOnStage(E.Bogsnap) == 0)) then
        Osi.SetOnStage(E.Bogsnap, 1)
        Log("It's Complicated: Bogsnap turns up")
        Osi.AppearOutOfSightToPosition(E.Bogsnap, 32.818363189697, 33.46484375, 468.50390625, "West", 0, "", "", 0)
        Ext.Timer.WaitFor(1000, function()
            Osi.CharacterMoveToPosition(E.Bogsnap, 32.818363189697, 33.46484375, 468.50390625, "Run", "", 0)
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.SexCouple, E.Bogsnap, E.Grukkoh)
        end)
    end
end

-- Bogsnap turns up on round 2, and the voyeur's hiding in a barrel
WLD.ItsComplicated = ItsComplicated

function WLD.VoyeurBarrelOpened(item)
    --Destroy voyeur barrel when opening
    if UUID(item) == UUID(E.VoyeurBarrel) then
        Osi.ApplyDamage(E.VoyeurBarrel, 20, "Bludgeoning", "")
        Log("Voyeur barrel opened, breaking it")
    end
end

function WLD.VoyeurBarrelBroken(item)
    --Put voyeur on stage
    if UUID(item) == UUID(E.VoyeurBarrel) then
        local x, y, z = Osi.GetPosition(E.VoyeurBarrel)
        Osi.AppearAtPosition(E.Slegbezzle, x, y, z, 1, "", "", 0)
        Osi.SetOnStage(E.Slegbezzle, 1)
        Log("Voyeur barrel broken, Slegbezzle's out")
        Osi.SetHostileAndEnterCombat(Factions.SexCouple, Factions.Evil, E.Grukkoh, E.Slegbezzle)
    end
end

-- ==================================== 28. Chicken run ====================================

--Run chicken event
local function ChickenEvent()
    if not EncounterOn(28) or running.Chicken or Osi.IsDead(E.Chickenrunner) == 1 then
        return
    end
    running.Chicken = true
    Log("Chicken run started")
    Osi.SetOnStage(E.Chickenrunner, 1)
    Osi.SetOnStage(E.Chicken1, 1)
    Osi.SetOnStage(E.Chicken2, 1)
    Osi.SetOnStage(E.Chicken3, 1)
    Osi.SetOnStage(E.Chicken4, 1)
    Osi.SetOnStage(E.Chicken5, 1)
    Ext.Timer.WaitFor(1000, function()
        Osi.CharacterMoveToPosition(E.Chickenrunner, -159.52056884766, 24.0712890625, 331.99102783203, "Sprint", "", 0)
        Osi.CharacterMoveToPosition(E.Chicken1, -159.52056884766, 24.0712890625, 331.99102783203, "Sprint", "", 0)
        Osi.CharacterMoveToPosition(E.Chicken2, -159.52056884766, 24.0712890625, 331.99102783203, "Sprint", "", 0)
        Osi.CharacterMoveToPosition(E.Chicken3, -159.52056884766, 24.0712890625, 331.99102783203, "Sprint", "", 0)
        Osi.CharacterMoveToPosition(E.Chicken4, -159.52056884766, 24.0712890625, 331.99102783203, "Sprint", "", 0)
        Osi.CharacterMoveToPosition(E.Chicken5, -159.52056884766, 24.0712890625, 331.99102783203, "Sprint", "", 0)
        Ext.Timer.WaitFor(6000, function()
            Osi.CharacterMoveToPosition(E.Chickenguard, -159.52056884766, 24.0712890625, 331.99102783203, "Sprint", "", 0)
            Ext.Timer.WaitFor(20000, function()
                Osi.SetOnStage(E.Chickenrunner, 0)
                Osi.SetOnStage(E.Chicken1, 0)
                Osi.SetOnStage(E.Chicken2, 0)
                Osi.SetOnStage(E.Chicken3, 0)
                Osi.SetOnStage(E.Chicken4, 0)
                Osi.SetOnStage(E.Chicken5, 0)
                Osi.SetOnStage(E.Chickenguard, 0)
                Osi.ApplyDamage(E.Chickenrunner, 200, "Piercing", "")
                Osi.ApplyDamage(E.Chicken1, 200, "Piercing", "")
                Osi.ApplyDamage(E.Chicken2, 200, "Piercing", "")
                Osi.ApplyDamage(E.Chicken3, 200, "Piercing", "")
                Osi.ApplyDamage(E.Chicken4, 200, "Piercing", "")
                Osi.ApplyDamage(E.Chicken5, 200, "Piercing", "")
                Osi.ApplyDamage(E.Chickenguard, 200, "Piercing", "")
            end)
        end)
    end)
end

--Kill chicken event
local function ChickenKiller()
    if running.ChickenKilled then
        return
    end
    running.ChickenKilled = true
    Osi.SetOnStage(E.Chickenguard, 0)
    Osi.ApplyDamage(E.Chickenrunner, 200, "Piercing", "")
    Osi.ApplyDamage(E.Chicken1, 200, "Piercing", "")
    Osi.ApplyDamage(E.Chicken2, 200, "Piercing", "")
    Osi.ApplyDamage(E.Chicken3, 200, "Piercing", "")
    Osi.ApplyDamage(E.Chicken4, 200, "Piercing", "")
    Osi.ApplyDamage(E.Chicken5, 200, "Piercing", "")
    Osi.ApplyDamage(E.Chickenguard, 200, "Piercing", "")
end

-- Starts when you see the guard, cleared up if you get to the trader first
function WLD.ChickenRunSpotted(character, targetcharacter)
    if Osi.IsPlayer(character) == 0 then
        return
    end
    --Set off chicken run event when seeing guard
    if UUID(targetcharacter) == UUID(E.Chickenguard) then
        ChickenEvent()
    end
    --Remove chicken run event if gone past it
    if UUID(targetcharacter) == UUID("S_GOB_Festivities_Trader_3c9f9d17-835c-46bf-929d-240e3b4adb55") then
        ChickenKiller()
    end
end

-- ==================================== 30. Defiled temple spiders ====================================

--Defiled Spider moving randomly
local function SpiderWalkAround()
    if not OnLevel() then
        return
    end
    if ((Osi.IsDead(E.DSpider0) == 0) and Osi.IsInCombat(E.DSpider0) == 0) then
        local SpiderRandomNumber = Ext.Math.Random(1, 7)
        if SpiderRandomNumber == 1 then
            Osi.CharacterMoveToPosition(E.DSpider0, 438.22686767578, 25.8388671875, 57.966297149658, "Walk", "", 0)
        elseif SpiderRandomNumber == 2 then
            Osi.CharacterMoveToPosition(E.DSpider0, 442.64138793945, 26.888671875, 56.68480682373, "Walk", "", 0)
        elseif SpiderRandomNumber == 3 then
            Osi.CharacterMoveToPosition(E.DSpider0, 444.71240234375, 26.8505859375, 51.396965026855, "Walk", "", 0)
        elseif SpiderRandomNumber == 4 then
            Osi.CharacterMoveToPosition(E.DSpider0, 436.45941162109, 26.681640625, 48.620922088623, "Walk", "", 0)
        elseif SpiderRandomNumber == 5 then
            Osi.CharacterMoveToPosition(E.DSpider0, 433.31500244141, 25.83984375, 51.7145652771, "Walk", "", 0)
        elseif SpiderRandomNumber == 6 then
            Osi.CharacterMoveToPosition(E.DSpider0, 428.85806274414, 27.0302734375, 52.572315216064, "Walk", "", 0)
        elseif SpiderRandomNumber == 7 then
            Osi.CharacterMoveToPosition(E.DSpider0, 430.55804443359, 26.470703125, 57.241092681885, "Walk", "", 0)
        end
        local SpiderWaitTImer = Ext.Math.Random(1, 6)
        if SpiderWaitTImer == 1 then
            Ext.Timer.WaitFor(1000, function()
                SpiderWalkAround()
            end)
        elseif SpiderWaitTImer == 2 then
            Ext.Timer.WaitFor(2000, function()
                SpiderWalkAround()
            end)
        elseif SpiderWaitTImer == 3 then
            Ext.Timer.WaitFor(3000, function()
                SpiderWalkAround()
            end)
        elseif SpiderWaitTImer == 4 then
            Ext.Timer.WaitFor(4000, function()
                SpiderWalkAround()
            end)
        elseif SpiderWaitTImer == 5 then
            Ext.Timer.WaitFor(5000, function()
                SpiderWalkAround()
            end)
        elseif SpiderWaitTImer == 6 then
            Ext.Timer.WaitFor(6000, function()
                SpiderWalkAround()
            end)
        end
    end
end

--Summon the spider horde wave 1
local function SpiderHorde()
    Log("Defiled spiders: wave 1")
    if (Osi.IsDead(E.DSpider11) == 0) then
        Osi.AppearAtPosition(E.DSpider11, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider11, 1)
        Osi.CharacterMoveToPosition(E.DSpider11, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider12) == 0) then
        Osi.AppearAtPosition(E.DSpider12, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider12, 1)
        Osi.CharacterMoveToPosition(E.DSpider12, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider13) == 0) then
        Osi.AppearAtPosition(E.DSpider13, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider13, 1)
        Osi.CharacterMoveToPosition(E.DSpider13, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider14) == 0) then
        Osi.AppearAtPosition(E.DSpider14, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider14, 1)
        Osi.CharacterMoveToPosition(E.DSpider14, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider15) == 0) then
        Osi.AppearAtPosition(E.DSpider15, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider15, 1)
        Osi.CharacterMoveToPosition(E.DSpider15, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider16) == 0) then
        Osi.AppearAtPosition(E.DSpider16, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider16, 1)
        Osi.CharacterMoveToPosition(E.DSpider16, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider17) == 0) then
        Osi.AppearAtPosition(E.DSpider17, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider17, 1)
        Osi.CharacterMoveToPosition(E.DSpider17, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider18) == 0) then
        Osi.AppearAtPosition(E.DSpider18, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider18, 1)
        Osi.CharacterMoveToPosition(E.DSpider18, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider19) == 0) then
        Osi.AppearAtPosition(E.DSpider19, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider19, 1)
        Osi.CharacterMoveToPosition(E.DSpider19, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider110) == 0) then
        Osi.AppearAtPosition(E.DSpider110, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider110, 1)
        Osi.CharacterMoveToPosition(E.DSpider110, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider111) == 0) then
        Osi.AppearAtPosition(E.DSpider111, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider111, 1)
        Osi.CharacterMoveToPosition(E.DSpider111, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider112) == 0) then
        Osi.AppearAtPosition(E.DSpider112, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider112, 1)
        Osi.CharacterMoveToPosition(E.DSpider112, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
end

--Spider horde wave 2
local function SpiderHorde2()
    Log("Defiled spiders: wave 2")
    if (Osi.IsDead(E.DSpider21) == 0) then
        Osi.AppearAtPosition(E.DSpider21, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider21, 1)
        Osi.CharacterMoveToPosition(E.DSpider21, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider22) == 0) then
        Osi.AppearAtPosition(E.DSpider22, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider22, 1)
        Osi.CharacterMoveToPosition(E.DSpider22, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider23) == 0) then
        Osi.AppearAtPosition(E.DSpider23, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider23, 1)
        Osi.CharacterMoveToPosition(E.DSpider23, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider24) == 0) then
        Osi.AppearAtPosition(E.DSpider24, 436.22869873047, 26.849609375, 45.836368560791, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider24, 1)
        Osi.CharacterMoveToPosition(E.DSpider24, 436.36901855469, 25.83984375, 51.633331298828, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider25) == 0) then
        Osi.AppearAtPosition(E.DSpider25, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider25, 1)
        Osi.CharacterMoveToPosition(E.DSpider25, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider26) == 0) then
        Osi.AppearAtPosition(E.DSpider26, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider26, 1)
        Osi.CharacterMoveToPosition(E.DSpider26, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider27) == 0) then
        Osi.AppearAtPosition(E.DSpider27, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider27, 1)
        Osi.CharacterMoveToPosition(E.DSpider27, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider28) == 0) then
        Osi.AppearAtPosition(E.DSpider28, 425.29034423828, 26.849609375, 54.974563598633, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider28, 1)
        Osi.CharacterMoveToPosition(E.DSpider28, 430.04388427734, 26.875, 54.684524536133, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider29) == 0) then
        Osi.AppearAtPosition(E.DSpider29, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider29, 1)
        Osi.CharacterMoveToPosition(E.DSpider29, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider210) == 0) then
        Osi.AppearAtPosition(E.DSpider210, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider210, 1)
        Osi.CharacterMoveToPosition(E.DSpider210, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider211) == 0) then
        Osi.AppearAtPosition(E.DSpider211, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider211, 1)
        Osi.CharacterMoveToPosition(E.DSpider211, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
    if (Osi.IsDead(E.DSpider212) == 0) then
        Osi.AppearAtPosition(E.DSpider212, 446.75, 26.849609375, 55.75, 1,
            "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c", "", 0)
        Osi.SetOnStage(E.DSpider212, 1)
        Osi.CharacterMoveToPosition(E.DSpider212, 442.81484985352, 26.888671875, 55.478549957275, "Run", "", 0)
    end
end

-- Spider horde: second wave comes once 7 of the first wave are dead
local SpiderWave1 = { E.DSpider11, E.DSpider12, E.DSpider13, E.DSpider14, E.DSpider15, E.DSpider16, E.DSpider17, E.DSpider18, E.DSpider19,
    E.DSpider110, E.DSpider111, E.DSpider112 }

local function CheckSpiderWave2()
    if not EncounterOn(30) or Osi.IsOnStage(E.DSpider21) == 1 or Osi.IsDead(E.DSpider21) == 1 then
        return
    end
    if CountDead(SpiderWave1) >= 7 then
        SpiderHorde2()
    end
end

-- Kill the bait and the first wave comes, kill 7 of those and the second comes
function WLD.SpiderHordeDied(character)
    if (UUID(character) == UUID(E.DSpider0)) then
        SpiderHorde()
    end
    if InList(SpiderWave1, character) then
        CheckSpiderWave2()
    end
end

-- ==================================== 31. Gnoll backdoor ====================================

-- They walk in and set off the trap, unless you went in the front
function WLD.GnollBackdoorSpotted(character, targetcharacter)
    if Osi.IsPlayer(character) == 1 and
        UUID(targetcharacter) == UUID(E.BackdoorGnoll3) and
        Osi.IsDestroyed("S_PLA_BanditCave_PlatformBarricade_01_f82470f0-72b2-487e-9b0b-10a4a3388d99") == 0 and
        not running.GnollBackdoor then
        running.GnollBackdoor = true
        Osi.CharacterMoveToPosition(E.BackdoorGnoll3, 49.923347473145, 28.5263671875, 563.97900390625, "Walk", "", 0)
        Log("Gnoll backdoor: they're breaking in")
        Ext.Timer.WaitFor(4000, function()
            Osi.Attack(E.BackdoorGnoll3, "S_PLA_BanditCave_PlatformBarricade_01_f82470f0-72b2-487e-9b0b-10a4a3388d99", 1)
            Osi.ApplyDamage("f82470f0-72b2-487e-9b0b-10a4a3388d99", 25, "Bludgeoning", E.BackdoorGnoll3)
            Ext.Timer.WaitFor(2000, function()
                Osi.CharacterMoveToPosition(E.BackdoorGnoll1, 50.958168029785, 30.1865234375, 591.98620605469, "Walk", "",
                    0)
                Osi.CharacterMoveToPosition(E.BackdoorGnoll2, 49.56689453125, 29.6904296875, 588.1772460937, "Walk", "", 0)
                Osi.CharacterMoveToPosition(E.BackdoorGnoll3, 52.401023864746, 29.3310546875, 587.01403808594, "Walk", "",
                    0)
            end)
        end)
    end
end

--If using front of cave turn off backdoor
function WLD.GnollBackdoorCancel(object)
    if UUID(object) == UUID(E.Flind) then
        Log("Gnoll backdoor: front door fight started, backdoor gnolls removed")
        Osi.SetOnStage(E.BackdoorGnoll1, 0)
        Osi.SetOnStage(E.BackdoorGnoll2, 0)
        Osi.SetOnStage(E.BackdoorGnoll3, 0)
    end
end

-- ==================================== 32. Drow assassins ====================================

-- Each one has its own aura, roll and flag
local DrowAssassins = {
    { assassin = E.DrowAssassin1, flag = Flags.DrowAmbush1, tag = Tags.DrowAmbush1, aura = "MMM_DETECTION_DROW1_AURA", roll = "DROWROLL1" },
    { assassin = E.DrowAssassin2, flag = Flags.DrowAmbush2, tag = Tags.DrowAmbush2, aura = "MMM_DETECTION_DROW2_AURA", roll = "DROWROLL2" },
    { assassin = E.DrowAssassin3, flag = Flags.DrowAmbush3, tag = Tags.DrowAmbush3, aura = "MMM_DETECTION_DROW3_AURA", roll = "DROWROLL3" },
}

function WLD.DrowAmbushRoll(which, object, cause)
    local drow = DrowAssassins[which]
    AmbushRoll(object, cause, drow.flag, drow.tag, DCs.Act1VeryHard, drow.roll)
end

-- Spotted, so they lose the jump
function WLD.DrowAmbushRollResult(which, resultType)
    Log("Drow %s roll: %s", which, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        local drow = DrowAssassins[which]
        Osi.RemoveStatus(drow.assassin, "INVISIBLE", "")
        Osi.RemoveStatus(drow.assassin, drow.aura, "")
        Osi.SetFlag(drow.flag, Null, 0, 1)
    end
end

-- Not spotted, so they jump the first player they see
function WLD.DrowAmbushSpring(character, targetcharacter)
    for _, drow in ipairs(DrowAssassins) do
        if UUID(character) == UUID(drow.assassin) then
            if ((Osi.HasActiveStatus(character, "INVISIBLE") == 1) and (Osi.IsPlayer(targetcharacter) == 1)) then
                Osi.UseSpell(character, "Projectile_SneakAttack", targetcharacter)
                Log("Drow assassin ambush sprung on %n", targetcharacter)
                Osi.ApplyStatus(targetcharacter, "SURPRISED", 6, 0, character)
                Osi.RemoveStatus(drow.assassin, "INVISIBLE", "")
            end
        end
    end
end

function WLD.DrowAmbushFight(object)
    for _, drow in ipairs(DrowAssassins) do
        if UUID(object) == UUID(drow.assassin) then
            Osi.SetFlag(drow.flag, Null, 0, 1)
            Log("Drow assassin %n in combat, no more rolls", drow.assassin)
        end
    end
end

-- ==================================== 33. Juvenile red dragon ====================================

-- Break the tombstone to let him out, he sides with the gith
function WLD.DragonJoinsFight(object)
    if UUID(object) == UUID("S_GLO_GithCaptain_27fa0802-fa38-4eea-9c03-496f2e022259") and EncounterOn(33) then
        Osi.SetFaction(E.JuvDragon, Factions.HostileGith)
        Log("Red dragon sides with the gith")
        Osi.SetHostileAndEnterCombat(Factions.HostileGith, Factions.Player, E.JuvDragon, Osi.GetHostCharacter())
    end
end

-- ==================================== 36. Duergar patrol ====================================

--DUERGAR Army 1
local function DUERGARARMYMARCH1()
    Osi.CharacterMoveToPosition(E.DArmyRanger, 110.90492248535, 35.689453125, -139.38722229004, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyCleric1, 112.53665924072, 35.4873046875, -142.98348999023, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyNecro, 114.25225067139, 35.4716796875, -146.46734619141, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyFighter, 115.45721435547, 35.5302734375, -142.65972900391, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyCleric2, 110.30414581299, 35.236328125, -143.58641052246, "Walk", "", 0)
    Osi.SetOnStage(E.DuergarTrigger1, 0)
    Osi.SetOnStage(E.DuergarTrigger2, 0)
end

--DUERGAR Army 2
local function DUERGARARMYMARCH2()
    Osi.CharacterMoveToPosition(E.DArmyRanger, 34.75, 23.7255859375, -159.75, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyCleric1, 31.695579528809, 23.3232421875, -160.90824890137, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyNecro, 28.343914031982, 22.9306640625, -162.59091186523, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyFighter, 31.629081726074, 24.56640625, -156.77754211426, "Walk", "", 0)
    Osi.CharacterMoveToPosition(E.DArmyCleric2, 29.215038299561, 24.3291015625, -157.20526123047, "Walk", "", 0)
    Osi.SetOnStage(E.DuergarTrigger1, 0)
    Osi.SetOnStage(E.DuergarTrigger2, 0)
end

-- Both duergar triggers lead here. Flag and march go first: GetDistanceTo gives nil for anyone off the level
-- (party in camp etc), and when that errored first the march never went and it kept re-firing
local function StartDuergarMarch(march, trigger, cause, rollName)
    if Osi.GetFlag(Flags.DuergarMarch, Null) == 1 then
        return
    end
    Osi.SetFlag(Flags.DuergarMarch, Null, 0, 1)
    march()
    Log("Duergar march started")
    for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
        local DuergarTag = entity.Uuid.EntityUuid
        if Osi.IsTagged(DuergarTag, Tags.Player) == 1 then
            local distance = Osi.GetDistanceTo(trigger, DuergarTag)
            if distance and distance <= 20 then
                Log("%n rolls Perception for the duergar", DuergarTag)
                Osi.RequestPassiveRoll(DuergarTag, cause, "", "Perception",
                    DCs.Act1VeryHard, 0, rollName)
            end
        end
    end
end

function WLD.DuergarMarch(which, cause)
    if which == 1 then
        StartDuergarMarch(DUERGARARMYMARCH1, E.DuergarTrigger1, cause, "DUERGARROLL1")
    else
        StartDuergarMarch(DUERGARARMYMARCH2, E.DuergarTrigger2, cause, "DUERGARROLL2")
    end
end

-- Either roll shuts off both auras. Spotting them from further along the route gives longer to prepare
function WLD.DuergarRollResult(which, resultType)
    Log("Duergar roll %s: %s", which, resultType == 1 and "heard them" or "missed")
    Osi.RemoveStatus(E.DuergarTrigger1, "MMM_DETECTION_DUERGAR1_AURA", "")
    Osi.RemoveStatus(E.DuergarTrigger2, "MMM_DETECTION_DUERGAR2_AURA", "")
    if resultType == 1 then
        Notify(Osi.GetHostCharacter(), Text.DuergarFootsteps)
        if which == 1 then
            PreparedBoost(24)
        else
            PreparedBoost(30)
        end
    end
end

function WLD.DuergarMarchFight(object)
    if UUID(object) == UUID(E.DArmyNecro) then
        Osi.SetFlag(Flags.DuergarMarch, Null, 0, 1)
    end
end

-- ==================================== 37. Cave-in ====================================

--Cave In Spawner
local function CaveIn()
    if not EncounterOn(37) or not NeverAppeared(E.WeakBeholder) then
        return
    end
    Osi.SetOnStage(E.WeakBeholder, 1)
    Log("Beholder drops in")
    local BeholderHP = Osi.GetMaxHitpoints(E.WeakBeholder)
    Osi.SetHitpoints(E.WeakBeholder, BeholderHP / 2)
end

-- Break the rock, roll to hear it coming, then the beholder drops in
function WLD.CaveInRockBroken(item, character)
    if UUID(item) == UUID(E.CaveInRock) then
        SetEventState("CaveInStarted", true)
        Log("Cave-in rock broken by %n", character)
        Osi.RequestPassiveRoll(character, E.WeakBeholder, "", "Perception",
            DCs.Act1Challenging, 0, "CAVEINROLL")
    end
end

function WLD.CaveInRollResult(resultType)
    Log("Cave-in roll: %s", resultType == 1 and "heard it" or "missed")
    if resultType == 1 then
        Notify(Osi.GetHostCharacter(), Text.CaveIn)
        PreparedBoost(24)
        Ext.Timer.WaitFor(6000, function()
            CaveIn()
        end)
    elseif resultType == 0 then
        Ext.Timer.WaitFor(1000, function()
            CaveIn()
        end)
    end
end

-- ==================================== 39. Bulette nest ====================================

--Hatch all the baby bulettes that aren't out yet
local function BULETTEHATCH()
    if not EncounterOn(39) then
        return
    end
    Osi.SetOnStage(E.BuletteTrigger, 0)
    Log("Bulette nest hatching")
    if NeverAppeared(E.Bulette1) then --Baby Bulette 1
        Ext.Timer.WaitFor(1900, function()
            Osi.SetOnStage(E.Bulette1, 1)
            Osi.ApplyDamage("c1525d16-e04a-4020-aacf-1793ce7bad0a", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette1, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette2) then --Baby Bulette 2
        Ext.Timer.WaitFor(1200, function()
            Osi.SetOnStage(E.Bulette2, 1)
            Osi.ApplyDamage("98ba567a-55a1-41b0-862f-91cba7ef5f12", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette2, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette3) then --Baby Bulette 3
        Ext.Timer.WaitFor(2800, function()
            Osi.SetOnStage(E.Bulette3, 1)
            Osi.ApplyDamage("b9733724-bf9c-4a64-9df1-750fb0bde98e", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette3, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette4) then --Baby Bulette 4
        Ext.Timer.WaitFor(1800, function()
            Osi.SetOnStage(E.Bulette4, 1)
            Osi.ApplyDamage("7e217bec-2586-4b75-85b9-aefc89cf92d1", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette4, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette5) then --Baby Bulette 5
        Ext.Timer.WaitFor(1800, function()
            Osi.SetOnStage(E.Bulette5, 1)
            Osi.ApplyDamage("b772eeae-bb23-4566-8066-d7f5620b8939", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette5, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette6) then --Baby Bulette 6
        Ext.Timer.WaitFor(1500, function()
            Osi.SetOnStage(E.Bulette6, 1)
            Osi.ApplyDamage("7fc7e579-c8df-450f-906b-5eaffb75219d", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette6, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette7) then --Baby Bulette 7
        Ext.Timer.WaitFor(2400, function()
            Osi.SetOnStage(E.Bulette7, 1)
            Osi.ApplyDamage("7c7269ca-a9fd-4651-9881-4a521b864a2f", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette7, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette8) then --Baby Bulette 8
        Ext.Timer.WaitFor(600, function()
            Osi.SetOnStage(E.Bulette8, 1)
            Osi.ApplyDamage("7e46dfca-3438-4394-9b28-bc0ca7c0d4af", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette8, E.MamaBulette)
        end)
    end
    if NeverAppeared(E.Bulette9) then --Baby Bulette 9
        Ext.Timer.WaitFor(2700, function()
            Osi.SetOnStage(E.Bulette9, 1)
            Osi.ApplyDamage("000afafe-7263-43c1-be0c-87e9648305fa", 30, "Bludgeoning", "")
            Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, E.Bulette9, E.MamaBulette)
        end)
    end
end

WLD.BuletteHatch = BULETTEHATCH

-- Mama bulette spits out what she ate
function WLD.ConsumeBulette(target)
    Log("Mama bulette spits out %n's stuff", target)
    Ext.Timer.WaitFor(1500, function()
        local entity = Ext.Entity.Get(target)
        for _, p in pairs(entity.InventoryOwner.PrimaryInventory.InventoryContainer.Items) do
            Osi.Drop(p.Item.Uuid.EntityUuid)
        end
    end)
end

-- ==================================== 40. Mega Mimic ====================================

--Merge the mimics
local function MimicBossFight()
    Log("Harper mimics merging into the Mega Mimic")
    Ext.Timer.WaitFor(3000, function()
        Osi.SetOnStage(E.HarperMimic1, 0)
        Osi.SetOnStage(E.HarperMimic2, 0)
        Osi.SetOnStage(E.HarperMimic3, 0)
        Ext.Timer.WaitFor(100, function()
            Osi.PlayEffectAtPosition("350a65d5-3bc6-9656-87f9-cec27d891882", -687.18841552734, -6.3623046875,
                376.60565185547, 7)
            Osi.SetOnStage(E.MegaMimic, 1)
        end)
    end)
end

-- Mimic boss: once all three Harper mimics are dead they merge
local HarperMimics = { E.HarperMimic1, E.HarperMimic2, E.HarperMimic3 }

local function CheckMimicBoss()
    if not EncounterOn(40) or Osi.IsOnStage(E.MegaMimic) == 1 or Osi.IsDead(E.MegaMimic) == 1 then
        return
    end
    if CountDead(HarperMimics) == #HarperMimics then
        MimicBossFight()
    end
end

-- Each Harper mimic gets pulled to the middle when it dies, the effect grows with each one, then they merge
local function HarperMimicDied(character)
    if not EncounterOn(40) then
        return
    end
    Log("Harper mimic died, %s of 3 down", CountDead(HarperMimics))
    if Osi.IsDead(E.MegaMimic) == 0 then
        if UUID(character) == UUID(E.HarperMimic1) then
            Osi.TeleportToPosition(E.HarperMimic1, -685.5205078125, -6.07421875, 375.92196655273, "MIMIC1DIE", 0, 0, 0, 1, 1)
        elseif UUID(character) == UUID(E.HarperMimic2) then
            Osi.TeleportToPosition(E.HarperMimic2, -688.21392822266, -6.6494140625, 376.70120239258, "MIMIC2DIE", 0, 0, 0, 1, 1)
        elseif UUID(character) == UUID(E.HarperMimic3) then
            Osi.TeleportToPosition(E.HarperMimic3, -687.03607177734, -6.9794921875, 372.26666259766, "MIMIC3DIE", 0, 0, 0, 1, 1)
        end
        Osi.PlayEffectAtPosition("3e398ec8-03ca-ba6d-ceaa-c1cf2cac7c3e", -687.05163574219, -6.490234375, 374.89181518555,
            CountDead(HarperMimics))
    end
    CheckMimicBoss()
end

-- The three Harper mimics merge, and split back up when it dies
function WLD.MimicBossDied(character)
    if InList(HarperMimics, character) then
        HarperMimicDied(character)
    end
    if (UUID(character) == UUID(E.MegaMimic)) then
        Log("Mega Mimic died, splitting back up")
        Ext.Timer.WaitFor(1000, function()
            Osi.SetOnStage(E.HarperMimic1, 1)
            Osi.SetOnStage(E.HarperMimic2, 1)
            Osi.SetOnStage(E.HarperMimic3, 1)
            Osi.SetOnStage(E.MegaMimic, 0)
        end)
    end
end

-- ==================================== 41. Lava elemental ====================================

-- Comes out of the mithral vein when you break it
function WLD.MithralVeinBroken(item)
    if UUID(item) == UUID("S_UND_MithralVein_df5366a7-aa59-4104-9a1f-f744e8883f06") and EncounterOn(41) then
        Osi.SetOnStage(E.LavaElemental, 1)
        Log("Mithral vein broken, lava elemental out")
        Osi.CharacterMoveToPosition(E.LavaElemental, -633.51263427734, 10.690246582031, 258.11077880859, "Run", "", 0)
    end
end

-- ==================================== 43. Grym upgrade ====================================

--Grym Failsafe
local function GrymFailsafe()
    if Osi.IsDead(E.Grym2) == 1 then
        Osi.SetOnStage(E.ForgeGhost1, 0)
        Osi.SetOnStage(E.ForgeGhost2, 0)
        Osi.Die(E.ForgeGhost1, 0, Osi.GetHostCharacter(), 0, 1, 500)
        Osi.Die(E.ForgeGhost2, 0, Osi.GetHostCharacter(), 0, 1, 500)
    end
end

-- 33 and 43. Boss marker tombstones. Interact for message box and destroy to let the boss out
function WLD.BossMarkerUsed(character, item)
    if UUID(item) == UUID(E.GrymBossMarker) then
        Osi.OpenMessageBox(character, "MMM_BOSSMARKER_GRYM")
    end
    if UUID(item) == UUID(E.RedDragonBossMarker) then
        Osi.OpenMessageBox(character, "MMM_BOSSMARKER_JUVENILERED")
    end
end

function WLD.BossMarkerBroken(item)
    if UUID(item) == UUID(E.RedDragonBossMarker) then
        Osi.SetOnStage(E.JuvDragon, 1)
        Log("Dragon tombstone broken, dragon released")
    end
    if UUID(item) == UUID(E.GrymBossMarker) then
        Osi.SetFlag(Flags.Grym, Null, 0, 1)
        Log("Grym tombstone broken")
    end
end

-- With the tombstone broken, the forge spirits come out instead of regular Grym
function WLD.GrymOnStage(object)
    if UUID(object) == UUID(E.Grym) and EncounterOn(43) then
        if Osi.IsDestroyed(E.GrymBossMarker) == 0 then
            return
        elseif Osi.IsDestroyed(E.GrymBossMarker) == 1 then
            Osi.SetFlag(Flags.Grym, Null, 0, 1)
            Osi.SetOnStage(E.Grym, 0)
            Log("Grym upgraded, forge spirits out")
            -- Osi.SetOnStage(Grym2, 1)
            Osi.SetOnStage(E.ForgeGhost1, 1)
            Osi.SetOnStage(E.ForgeGhost2, 1)
        end
    end
end

function WLD.GrymDied(character)
    if UUID(character) == UUID(E.Grym2) then
        Log("Upgraded Grym died")
        Ext.Timer.WaitFor(100, function()
            -- Osi.LeaveCombat(ForgeGhost1)
            -- Osi.LeaveCombat(ForgeGhost2)
            -- Osi.SetOnStage(ForgeGhost1, 0)
            -- Osi.SetOnStage(ForgeGhost2, 0)
            Osi.Die(E.ForgeGhost1, 0, Osi.GetHostCharacter(), 0, 1, 500)
            Osi.Die(E.ForgeGhost2, 0, Osi.GetHostCharacter(), 0, 1, 500)
            Osi.Die(E.Grym, 0, "", 0, 1, 500)
            -- Osi.SetFlag("UND_AdamantineForge_State_GolemPermaDefeated_6e173bc8-a5ba-4052-a480-5222438a35d1", Null, 0, 1)
            -- Osi.ClearFlag("GLO_Lever_State_Blocked_473cad6c-a161-43ca-b1ed-8f9d4cb5ea57",
            --     "S_UND_AdamantineForge_Lever_21e51504-13c0-49c2-93aa-dbc113503297", 0, 0)
        end)
    end
end

-- ==================================== Boss #1. Ol' Gregg ====================================

--Throw shoe full of Bailey's to bait player
local function ThrowShoe()
    Log("Ol' Gregg: shoe thrown")
    local BaileyShoe = Osi.CreateAt("c4fe6d69-b19a-40e6-b01f-f2e7e3fdec9d", -436.75, 28.685546875, -523.25, 0, 1, "")
    Ext.Timer.WaitFor(100, function()
        Log("Shoe spawned: %n", BaileyShoe)
        Osi.ItemDragToPosition(BaileyShoe, -443.29486083984, 27.8359375, -523.27209472656)
        Osi.PlayEffectAtPosition("5fb9e2fa-2b54-26ac-8d10-d9dfa9ef9da0", -443.29486083984, 27.8359375, -523.27209472656,
            2)
        Osi.PlaySound(BaileyShoe, "Spell_Impact_Utility_Jump_L1to3")
    end)
end

-- Ol' Gregg: kill all six raft duergar, 30s later the shoe, 30s after that Gregg
local BoatDuergar = {
    "S_UND_DuergarRaftCaptain_473ae3b0-d8e9-428d-9129-bbffe449b8ec",
    "S_UND_DuergarSquadAlchemist_2243e892-f360-44cf-b2ef-90364059dd22",
    "S_UND_DuergarSquadDefiant_3cec487d-d5cf-42c9-a009-0124cb432341",
    "S_UND_DuergarSquadDilligent_a7338653-4d88-440e-aee6-4d5b3e611a2d",
    "S_UND_DuergarSquadRude_b15669aa-831b-43d7-ac7b-efea2eb09018",
    "S_UND_DuergarSquadRatty_64e38ef0-9779-499c-9f0a-ea013ee81442",
}

local function WentPastGregg()
    if GetEventState("WentPastGregg") then
        return true
    end
    -- Saves from before this was tracked, check the vanilla flag itself
    return Osi.GetFlag(Flags.GreggMoveToCamp, Null) == 1
end

local function OlGreggAppears()
    if WentPastGregg() then
        return
    end
    Notify(Osi.GetHostCharacter(), Text.OlGregg)
    -- TODO: First arg should be an effect, not Gregg, so nothing plays. The shoe's one (5fb9e2fa-...)?
    Osi.PlayEffectAtPosition(E.OlGregg, -443.29486083984, 27.8359375, -523.27209472656, 2)
    Osi.PlaySound(E.OlGregg, "Spell_Impact_Utility_Jump_L1to3")
    Osi.SetOnStage(E.OlGregg, 1)
    Log("Ol' Gregg appears")
end

local function StartGreggEvent()
    if not EncounterOn("Boss1") or running.Gregg or WentPastGregg() then
        return
    end
    if Osi.IsOnStage(E.OlGregg) == 1 or Osi.IsDead(E.OlGregg) == 1 then
        return
    end
    if CountDead(BoatDuergar) < #BoatDuergar then
        return
    end
    running.Gregg = true
    Log("Ol' Gregg: raft duergar all dead, event started")
    -- Shoe already got thrown before the save, just finish it
    if GetEventState("GreggShoeThrown") then
        Ext.Timer.WaitFor(30000, OlGreggAppears)
        return
    end
    Ext.Timer.WaitFor(30000, function()
        if WentPastGregg() then
            return
        end
        Notify(Osi.GetHostCharacter(), Text.GreggShoe)
        ThrowShoe()
        SetEventState("GreggShoeThrown", true)
        Ext.Timer.WaitFor(30000, OlGreggAppears)
    end)
end

-- Kill the six raft duergar
function WLD.GreggDied(character)
    if InList(BoatDuergar, character) then
        StartGreggEvent()
    end
end

-- Walking on to camp means you've missed him
function WLD.GreggFlagSet(flag)
    if UUID(flag) == UUID(Flags.GreggMoveToCamp) then
        SetEventState("WentPastGregg", true)
        Log("Went past Ol' Gregg, event skipped")
    end
end

-- ==================================== Boss #2. Servants of Lolth ====================================

-- A trigger point on each perch, the drow come out of the fireballs
local LolthPerches = {
    { trigger = E.LolthTrigger,  drow = E.LolthDrider },
    { trigger = E.LolthTrigger2, drow = E.LolthCleric },
    { trigger = E.LolthTrigger3, drow = E.LolthRanger },
}

local function ClosestPartyMember(object)
    local target, closest
    for _, row in pairs(Osi.DB_PartyMembers:Get(nil)) do
        local distance = Osi.GetDistanceTo(object, row[1])
        if distance and (not closest or distance < closest) then
            target, closest = row[1], distance
        end
    end
    return target, closest
end

-- Drow turn up and pick a fight. Separate so a load can skip straight to it if the fireballs already went off
local function LolthArrives()
    Log("Servants of Lolth arrive")
    for _, perch in ipairs(LolthPerches) do
        Osi.SetOnStage(perch.trigger, 0)
        Osi.SetOnStage(perch.drow, 1)
    end
    Osi.UseSpell(E.LolthCleric, "Shout_FeatherFall", E.LolthCleric)
    Ext.Timer.WaitFor(1500, function()
        -- The AI won't drop off the ledges if it'd take fall damage and they're too spread out for stock Featherfall AOE to reach
        for _, perch in ipairs(LolthPerches) do
            Osi.ApplyStatus(perch.drow, "FEATHER_FALL", 60, 1, E.LolthCleric)
        end
        local target, distance = ClosestPartyMember(E.LolthDrider)
        if not target then
            return
        end
        Log("Servants of Lolth go for %n, %sm away", target, string.format("%.1f", distance))
        for _, perch in ipairs(LolthPerches) do
            Osi.SetHostileAndEnterCombat(Osi.GetFaction(perch.drow), Osi.GetFaction(target), perch.drow, target)
        end
    end)
end

local function LolthEvent()
    if not EncounterOn("Boss2") or running.Lolth or not NeverAppeared(E.LolthDrider) then
        return
    end
    running.Lolth = true
    SetEventState("LolthCalled", true)
    Log("Servants of Lolth: candle lit")
    -- Fireballs went off before a save, skip to the drow
    if Osi.IsOnStage(E.LolthTrigger) == 0 then
        LolthArrives()
        return
    end
    Notify(Osi.GetHostCharacter(), Text.Lolth)
    Ext.Timer.WaitFor(3000, function()
        Log("Servants of Lolth: fireballs")
        for _, perch in ipairs(LolthPerches) do
            local x, y, z = Osi.GetPosition(perch.trigger)
            Osi.UseSpellAtPosition(perch.trigger, "Projectile_Fireball", x, y, z, 1)
        end
        -- Pulling the triggers off stage straight away cancels the casts
        Ext.Timer.WaitFor(3000, LolthArrives)
    end)
end

-- Light the candle in the shrine
function WLD.CandleLit(object)
    if UUID(object) == UUID(E.LolthCandle) then
        LolthEvent()
    end
end

-- ==================================== Events ====================================

-- Timers don't survive a load, so saving partway through an event leaves it started but never finished.
-- Every event function skips whatever's already done or turned off, so this just kicks off the ones that had started
local function ResumeInterruptedEvents()
    CheckSpiderWave2()
    StartGreggEvent()
    CheckMimicBoss()
    -- Lolth: candle got lit
    if GetEventState("LolthCalled") then
        LolthEvent()
    end
    -- Bulettes: the trigger goes off stage the moment they hatch
    if Osi.IsOnStage(E.BuletteTrigger) == 0 then
        BULETTEHATCH()
    end
    -- Cave-in: rock got broken, skip the roll
    if GetEventState("CaveInStarted") then
        Ext.Timer.WaitFor(1000, CaveIn)
    end
    -- Chicken run: they're only on stage while it's running
    if Osi.IsOnStage(E.Chickenrunner) == 1 then
        ChickenEvent()
    end
    -- Oof: saved while he was still running in
    if Osi.IsOnStage(E.Oof) == 1 and Osi.IsDead(E.Oof) == 0 and Osi.IsInCombat(E.Oof) == 0 and Osi.IsInCombat(E.Zevlor) == 1 then
        OofRunsIn()
    end
end

-- ==================================== Listeners ====================================

function WLD.OnEnteredCombat(object, combat)
    WLD.FlayerAmbushFight(object)            -- 5
    WLD.GoblinAmbushFight(object)            -- 6
    WLD.BugbearChampionFight(object, combat) -- 18
    WLD.GnollBackdoorCancel(object)          -- 31
    WLD.DrowAmbushFight(object)              -- 32
    WLD.DragonJoinsFight(object)             -- 33
    WLD.DuergarMarchFight(object)            -- 36
end

function WLD.OnCombatRoundStarted(combatGuid, round)
    if round == 2 then
        WLD.ZakrugReinforcements() -- 9
        WLD.ItsComplicated()       -- 21
    end
end

function WLD.OnTurnStartedAfter(object)
    WLD.OofTurn(object) -- 9
end

function WLD.OnDied(character)
    WLD.TrajectileDied(character)  -- 3
    WLD.SpiderHordeDied(character) -- 30
    WLD.MimicBossDied(character)   -- 40
    WLD.GrymDied(character)        -- 43
    WLD.GreggDied(character)       -- Boss 1
end

function WLD.OnSaw(character, targetcharacter)
    WLD.GoblinAmbushSpring(character, targetcharacter)   -- 6
    WLD.ChickenRunSpotted(character, targetcharacter)    -- 28
    WLD.GnollBackdoorSpotted(character, targetcharacter) -- 31
    WLD.DrowAmbushSpring(character, targetcharacter)     -- 32
end

local StatusHandlers = {
    MMM_DETECTION_CRASH    = function(object, cause) WLD.GoblinAmbushRoll(object, cause) end,  -- 6
    MMM_DETECTION_DROW1    = function(object, cause) WLD.DrowAmbushRoll(1, object, cause) end, -- 32
    MMM_DETECTION_DROW2    = function(object, cause) WLD.DrowAmbushRoll(2, object, cause) end,
    MMM_DETECTION_DROW3    = function(object, cause) WLD.DrowAmbushRoll(3, object, cause) end,
    MMM_DETECTION_DUERGAR1 = function(_, cause) WLD.DuergarMarch(1, cause) end,                -- 36
    MMM_DETECTION_DUERGAR2 = function(_, cause) WLD.DuergarMarch(2, cause) end,
    MMM_DETECTION_BULETTE  = function() WLD.BuletteHatch() end,                                -- 39
    BURNING                = function(object) WLD.CandleLit(object) end,                       -- Boss 2
}

function WLD.OnStatusApplied(object, status, cause)
    local handler = StatusHandlers[status]
    if handler then
        handler(object, cause)
    end
end

local RollHandlers = {
    AMBUSHROLL   = function(_, resultType) WLD.GoblinAmbushRollResult(resultType) end,  -- 6
    DROWROLL1    = function(_, resultType) WLD.DrowAmbushRollResult(1, resultType) end, -- 32
    DROWROLL2    = function(_, resultType) WLD.DrowAmbushRollResult(2, resultType) end,
    DROWROLL3    = function(_, resultType) WLD.DrowAmbushRollResult(3, resultType) end,
    DUERGARROLL1 = function(_, resultType) WLD.DuergarRollResult(1, resultType) end,    -- 36
    DUERGARROLL2 = function(_, resultType) WLD.DuergarRollResult(2, resultType) end,
    CAVEINROLL   = function(_, resultType) WLD.CaveInRollResult(resultType) end,        -- 37
}

function WLD.OnRollResult(eventName, roller, rollsubject, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end

function WLD.OnOpened(item)
    WLD.VoyeurBarrelOpened(item) -- 21
end

function WLD.OnUseStarted(character, item)
    WLD.BossMarkerUsed(character, item) -- 33, 43
end

function WLD.OnDestroyedBy(item, destroyer)
    WLD.VoyeurBarrelBroken(item)          -- 21
    WLD.BossMarkerBroken(item)            -- 33, 43
    WLD.CaveInRockBroken(item, destroyer) -- 37
    WLD.MithralVeinBroken(item)           -- 41
end

function WLD.OnUsingSpellOnTarget(caster, target, spell)
    if spell == "MMM_Target_CONSUMEBULETTE" then
        WLD.ConsumeBulette(target) -- 39
    end
end

function WLD.OnFlagSet(flag)
    WLD.GreggFlagSet(flag) -- Boss 1
end

function WLD.OnEntityEvent(object, event)
    if event == "DEN_RaidingParty_ZevlorUsedHorn" then
        WLD.GroveGuardians() -- 9
    end
end

function WLD.OnWentOnStage(object, isOnStageNow)
    WLD.GrymOnStage(object) -- 43
end

-- ==================================== Load ====================================

function WLD.Load()
    if Osi.GetFlag(Flags.InitiateAct1, Null) == 0 then
        Osi.SetFlag(Flags.InitiateAct1, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonsters()
        RemoveItems()
    end
    ModifyMonsters()
    if EncounterOn(5) then
        ID1WalkAround()
        ID2WalkAround()
    end
    if EncounterOn(30) then
        SpiderWalkAround()
    end
    UrinatingGoblin()
    -- Patrols are in Common/Patrols.lua
    GrymFailsafe()
    -- MikeTalking()
    ResumeInterruptedEvents()
end

-- ==================================== Return ====================================

return WLD
