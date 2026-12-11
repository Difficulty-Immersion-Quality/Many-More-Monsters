-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Patrols    = Ext.Require("MonsterJam/Common/Patrols.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("WLD")
local Null     = Data.Null
local Factions = Data.Factions
local Flags    = Data.Flags
local Tags     = Data.Tags
local DCs      = Data.DCs
local Text     = Data.Text

-- local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead     = Helpers.CountDead
-- local AllDead       = Helpers.AllDead
local InList        = Helpers.InList
local Players       = Helpers.Players
local PlayersNear   = Helpers.PlayersNear
-- local DisplayName   = Helpers.DisplayName
-- local Print         = Helpers.Print
local Notify        = Helpers.Notify
-- local MessageBox    = Helpers.MessageBox
local TrioRunsOff   = Helpers.TrioRunsOff
local TrioResume    = Helpers.TrioResume
local MoveTo        = Patrols.MoveTo
local MarchIn       = Patrols.MarchIn
-- local OnLevel       = Helpers.OnLevel("WLD_Main_A")
local EncounterOn   = Encounters.EncounterOn("WLD")
local Log           = Helpers.Logger("WLD")

local GetEventState, SetEventState = Helpers.EventState("WildlandsEvents", Log)

local WLD = {}
local running = {}

-- ==================================== Stuff ====================================

local HiddenAtStart = {
    E.Oof,                                                                        -- 9. Oof the clumsy ogre
    E.Bogsnap, E.Slegbezzle,                                                      -- 21. It's Complicated
    E.Chickenrunner, E.Chicken1, E.Chicken2, E.Chicken3, E.Chicken4, E.Chicken5,  -- 28. Chicken run
    E.DSpider11, E.DSpider12, E.DSpider13, E.DSpider14, E.DSpider15, E.DSpider16, -- 30. Defiled temple spiders
    E.DSpider17, E.DSpider18, E.DSpider19, E.DSpider110, E.DSpider111, E.DSpider112,
    E.DSpider21, E.DSpider22, E.DSpider23, E.DSpider24, E.DSpider25, E.DSpider26,
    E.DSpider27, E.DSpider28, E.DSpider29, E.DSpider210, E.DSpider211, E.DSpider212,
    E.JuvDragon,                                                                  -- 33. Juvenile red dragon
    E.WeakBeholder,                                                               -- 37. Cave-in
    E.Bulette1, E.Bulette2, E.Bulette3, E.Bulette4, E.Bulette5,                   -- 39. Bulette nest
    E.Bulette6, E.Bulette7, E.Bulette8, E.Bulette9,
    E.MegaMimic,                                                                  -- 40. Mega Mimic
    E.LavaElemental,                                                              -- 41. Lava elemental
    E.Grym2, E.ForgeGhost1, E.ForgeGhost2,                                        -- 43. Grym upgrade
    E.OlGregg,                                                                    -- Boss #1. Ol' Gregg
    E.LolthRanger, E.LolthCleric, E.LolthDrider,                                  -- Boss #2. Servants of Lolth
}

--Everything to run on first load
local function InitiateMonsters()
    for _, character in ipairs(HiddenAtStart) do
        Osi.SetOnStage(character, 0)
    end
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
end

-- Entities that start with less than max hp, so they shouldn't heal back up out of combat
local NoSelfHealing = { E.LostID, E.AmbushMF, E.AmbushID1, E.AmbushID2, E.BackdoorGnoll1, E.BackdoorGnoll2, E.BackdoorGnoll3, E.WeakBeholder }

--Things to run each time the map loads
local function ModifyMonsters()
    for _, character in ipairs(NoSelfHealing) do
        Osi.PROC_SelfHealing_Disable(character)
    end
    if Osi.IsInCombat(E.AmbushID1) == 0 then
        Osi.AddBoosts(E.AmbushID1, "StatusImmunity(BURNING)", "", E.AmbushID1) -- prevent Intellect Devourers from being damaged in case they walk through fire surface
    end
    if Osi.IsInCombat(E.AmbushID2) == 0 then
        Osi.AddBoosts(E.AmbushID2, "StatusImmunity(BURNING)", "", E.AmbushID2) -- prevent Intellect Devourers from being damaged in case they walk through fire surface
    end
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
        Osi.PlayLoopingAnimation(E.GoblinPee, "CUST_Stretching_01_9af703b0-c02f-4c17-bfee-7e11f1f80d6b", "CUST_Urinating_01_d7b689ac-2183-4c62-a481-eb5db76ac243", "CUST_Stretching_01_9af703b0-c02f-4c17-bfee-7e11f1f80d6b", "", "", "", "")
    end
end

-- Each party member rolls once as they walk into an ambush aura, until someone spots it or it springs
-- TODO: Move to Helpers.lua so Crechelands can use it for Gish'ra
-- TODO: Shouldn't they just be hidden instead of Invisible? (This is based on vanilla stuff and Invisible is used there... but is that good enough?)
local function AmbushRoll(character, ambusher, flag, tag, difficulty, rollName)
    if Osi.IsPlayer(character) == 0 or Osi.GetFlag(flag, Null) == 1 or Osi.IsTagged(character, tag) == 1 then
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
local Trio = {
    { thief = E.Adam1, flag = Flags.Act1Adam, name = "Adam", bark = "MMM_ADAMRUNAWAY1" },
    { thief = E.Liam1, flag = Flags.Act1Liam, name = "Liam", bark = "MMM_LIAMRUNAWAY1" },
    { thief = E.Mike1, flag = Flags.Act1Mike, name = "Mike", bark = "MMM_MIKERUNAWAY1" },
}
local TrioEscape = { 166.20626831055, 4.8772296905518, 265.26229858398 }

function WLD.TrajectileDied(character)
    TrioRunsOff(character, Trio, TrioEscape, Log)
end

-- ==================================== 5. Mind flayer ambush ====================================

-- The patrolling Intellect Devourers lose their fire immunity once the fight starts
function WLD.FlayerAmbushFight(object)
    local uuid = UUID(object)
    if uuid == E.AmbushID1 then
        Osi.RemoveBoosts(E.AmbushID1, "StatusImmunity(BURNING)", 0, "", E.AmbushID1)
        Log("Mind flayer ambush: Intellect Devourer 1 loses fire immunity")
    elseif uuid == E.AmbushID2 then
        Osi.RemoveBoosts(E.AmbushID2, "StatusImmunity(BURNING)", 0, "", E.AmbushID2)
        Log("Mind flayer ambush: Intellect Devourer 2 loses fire immunity")
    end
end

-- ==================================== 6. Goblin scout ambush ====================================

local AmbushGoblins = { E.AmbushGob1, E.AmbushGob2, E.AmbushGob3 }

local function RevealGoblins()
    for _, goblin in ipairs(AmbushGoblins) do
        Osi.RemoveStatus(goblin, "INVISIBLE", "")
    end
end

function WLD.GoblinAmbushFight(object)
    if UUID(object) == E.AmbushGob1 then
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
        RevealGoblins()
        Osi.RemoveStatus(E.AmbushGob3, "MMM_DETECTION_CRASH_AURA", "")
        Osi.SetFlag(Flags.GoblinCrash, Null, 0, 1)
    end
end

-- Not spotted, so whoever sees a player first jumps them
-- Changed: OnSaw hands over bare UUIDs now, so a set lookup does it. InList cut every goblin's UUID on every Saw.
--[[ 
function WLD.GoblinAmbushSpring(character, targetcharacter)
    if InList(AmbushGoblins, character) then
        if ((Osi.HasActiveStatus(character, "INVISIBLE") == 1) and (Osi.IsPlayer(targetcharacter) == 1)) then
           Osi.UseSpell(character, "Projectile_EnsnaringStrike", targetcharacter)
           Log("Goblin ambush sprung on %n", targetcharacter)
           Osi.ApplyStatus(targetcharacter, "SURPRISED", 6, 0, character)
           RevealGoblins()
        end
    end
end]]
local IsAmbushGoblin = { [E.AmbushGob1] = true, [E.AmbushGob2] = true, [E.AmbushGob3] = true }

function WLD.GoblinAmbushSpring(character, targetcharacter)
    if IsAmbushGoblin[character] then
        if ((Osi.HasActiveStatus(character, "INVISIBLE") == 1) and (Osi.IsPlayer(targetcharacter) == 1)) then
            Osi.UseSpell(character, "Projectile_EnsnaringStrike", targetcharacter)
            Log("Goblin ambush sprung on %n", targetcharacter)
            Osi.ApplyStatus(targetcharacter, "SURPRISED", 6, 0, character)
            RevealGoblins()
        end
    end
end

-- ==================================== 9. Oof the clumsy ogre ====================================

local OofMarch = { { E.Oof, 190.48854064941, 23.5986328125, 416.283203125 } }

-- Runs to the edge of the fight out of combat so he isn't teleported, then gets pulled in
local function OofRunsIn()
    Log("Oof running in")
    MarchIn(OofMarch, "Run", function()
        Log("Oof arrived, pulling him into combat")
        Osi.SetHostileAndEnterCombat(Factions.GoblinRaiders, Factions.Zevlor, E.Oof, E.Zevlor)
    end)
end

--Spawn Oof, once, only after Za'krug's horn
local function SpawnOof()
    if not EncounterOn(9) or running.Oof or Osi.GetFlag(Flags.Oof, Null) == 0 or not NeverAppeared(E.Oof) then
        return
    end
    -- Changed: dropped the IsDead check, it's dead code and safe to delete. NeverAppeared just above already bailed if he's dead.
    -- if (Osi.IsDead(E.Oof) == 0) and (Osi.IsInCombat(E.Zevlor) == 1) then
    if Osi.IsInCombat(E.Zevlor) == 1 then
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

local OofClumsiness = {
    { status = "MMM_OOFDISARMED" },
    { status = "MMM_OOFSPLINTER" },
    { status = "MMM_OOFDRUNK" },
    { status = "MMM_OOFBUMBLE", spell = "MMM_Projectile_AlchemistFire_Ogre" },
    { status = "MMM_OOFHAMSTRING" },
    { status = "MMM_OOFSLIPPED" },
}

--Oof clumsy roller
local function ClumsyOof(character)
    local clumsy = OofClumsiness[Ext.Math.Random(1, #OofClumsiness)]
    Log("Oof clumsy roll: %s", clumsy.status)
    Osi.ApplyStatus(character, clumsy.status, 6, 1, character)
    if clumsy.spell then
        Osi.UseSpell(character, clumsy.spell, character)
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

-- Za'krug's horn calls him in
WLD.ZakrugReinforcements = ZakrugReinforcements

function WLD.OofTurn(object)
    if UUID(object) == E.Oof then
        Ext.Timer.WaitFor(100, function()
            ClumsyOof(E.Oof)
        end)
    end
end

-- TODO: Zevlor summoning more units off his horn (DEN_RaidingParty_ZevlorUsedHorn entity event)
-- It's an idea I guess. Could maybe make the Minthara invasion of the grove cooler? 

-- ==================================== 18. Bugbear champion ====================================
-- TODO: Instead of just having Bonesnappah and Aradin and Co. fight while immortal, it should really be handled like vanilla encounters where they stand and wait for the player. Unsure of the implementation that governs that.

-- Invulnerable while it's just him and Aradin's lot, normal once a player joins
local BugbearAudience = { E.Remira, E.Barth, E.Aradin }

-- Boosts don't survive a save, so this goes again on load if they're still at it
local function BugbearInvulnerable()
    Osi.AddBoosts(E.BugbearChallenger, "Invulnerable", "", E.BugbearChallenger)                  --Bugbear
    Osi.AddBoosts(E.BugbearChallenger, "ActionResourceBlock(Movement)", "", E.BugbearChallenger) --Bugbear movement so he doesn't chase Remira
    for _, character in ipairs(BugbearAudience) do
        Osi.AddBoosts(character, "Invulnerable", "", character)
    end
end

-- Only counts as their fight if one of Aradin's lot is actually in it, otherwise he's just a regular bugbear
local function AudienceFighting(combat)
    for _, character in ipairs(BugbearAudience) do
        if Osi.CombatGetGuidFor(character) == combat then
            return true
        end
    end
    return false
end

function WLD.BugbearChampionFight(object, combat)
    if UUID(object) == E.BugbearChallenger then
        local players = Osi.CombatGetInvolvedPlayersCount(combat)
        Log("Bugbear champion fight, %s players involved", players)
        if players == 0 and AudienceFighting(combat) then
            BugbearInvulnerable()
        end
    end
    --Remove bugbear immunities when player arrives
    -- Checks the bugbear's actual fight so it still works after a load
    if ((Osi.IsPlayer(object) == 1) and (Osi.CombatGetGuidFor(E.BugbearChallenger) == combat)) then
        Log("%n joined the bugbear fight, invulnerability off", object)
        Osi.RemoveBoosts(E.BugbearChallenger, "Invulnerable", 0, "", E.BugbearChallenger)                  --Bugbear
        Osi.RemoveBoosts(E.BugbearChallenger, "ActionResourceBlock(Movement)", 0, "", E.BugbearChallenger) --Bugbear movement so he doesn't chase Remira
        for _, character in ipairs(BugbearAudience) do
            Osi.RemoveBoosts(character, "Invulnerable", 0, "", character)
        end
    end
end

-- ==================================== 21. It's Complicated ====================================

-- TODO: Funny dialogue for ex boyfriend and maybe the vanilla characters too?
local BogsnapMarch = { { E.Bogsnap, 32.818363189697, 33.46484375, 468.50390625 } }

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
            MarchIn(BogsnapMarch, "Run", function()
                Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.SexCouple, E.Bogsnap, E.Grukkoh)
            end)
        end)
    end
end

-- Bogsnap turns up on round 2, and the voyeur's hiding in a barrel
WLD.ItsComplicated = ItsComplicated

-- Added the EncounterOn(21) checks on both barrel ones, they started the event even with It's Complicated turned off
function WLD.VoyeurBarrelOpened(item)
    --Destroy voyeur barrel when opening
    if UUID(item) == E.VoyeurBarrel and EncounterOn(21) then
        Osi.ApplyDamage(E.VoyeurBarrel, 20, "Bludgeoning", "")
        Log("Voyeur barrel opened, breaking it")
    end
end

function WLD.VoyeurBarrelBroken(item)
    --Put voyeur on stage
    if UUID(item) == E.VoyeurBarrel and EncounterOn(21) then
        local x, y, z = Osi.GetPosition(E.VoyeurBarrel)
        Osi.AppearAtPosition(E.Slegbezzle, x, y, z, 1, "", "", 0)
        Osi.SetOnStage(E.Slegbezzle, 1)
        Log("Voyeur barrel broken, Slegbezzle's out")
        Osi.SetHostileAndEnterCombat(Factions.SexCouple, Factions.Evil, E.Grukkoh, E.Slegbezzle)
    end
end

-- ==================================== 28. Chicken run ====================================

local Chickens      = { E.Chickenrunner, E.Chicken1, E.Chicken2, E.Chicken3, E.Chicken4, E.Chicken5 }
local ChickenFinish = { -159.52056884766, 24.0712890625, 331.99102783203 }

local function KillChickens()
    for _, chicken in ipairs(Chickens) do
        Osi.ApplyDamage(chicken, 200, "Piercing", "")
    end
    Osi.ApplyDamage(E.Chickenguard, 200, "Piercing", "")
end

--Run chicken event
local function ChickenEvent()
    if not EncounterOn(28) or running.Chicken or Osi.IsDead(E.Chickenrunner) == 1 then
        return
    end
    running.Chicken = true
    Log("Chicken run started")
    for _, chicken in ipairs(Chickens) do
        Osi.SetOnStage(chicken, 1)
    end
    Ext.Timer.WaitFor(1000, function()
        for _, chicken in ipairs(Chickens) do
            Osi.CharacterMoveToPosition(chicken, ChickenFinish[1], ChickenFinish[2], ChickenFinish[3], "Sprint", "", 0)
        end
        Ext.Timer.WaitFor(6000, function()
            Osi.CharacterMoveToPosition(E.Chickenguard, ChickenFinish[1], ChickenFinish[2], ChickenFinish[3], "Sprint", "", 0)
            Ext.Timer.WaitFor(20000, function()
                for _, chicken in ipairs(Chickens) do
                    Osi.SetOnStage(chicken, 0)
                end
                Osi.SetOnStage(E.Chickenguard, 0)
                KillChickens()
            end)
        end)
    end)
end

-- Kill chicken event. If in progress just let it play out, and once the guard's dead it's already been done
local function ChickenKiller()
    if running.Chicken or Osi.IsDead(E.Chickenguard) == 1 then
        return
    end
    Osi.SetOnStage(E.Chickenguard, 0)
    KillChickens()
end

-- Starts when you see the guard, cleared up if you get to the trader first
-- Changed: OnSaw hands over bare UUIDs now, so the target doesn't need cutting here.
-- function WLD.ChickenRunSpotted(character, targetcharacter)
--     local target = UUID(targetcharacter)
function WLD.ChickenRunSpotted(character, target)
    if target ~= E.Chickenguard and target ~= E.FestivitiesTrader or Osi.IsPlayer(character) == 0 then
        return
    end
    --Set off chicken run event when seeing guard
    if target == E.Chickenguard then
        ChickenEvent()
    --Remove chicken run event if gone past it
    else
        ChickenKiller()
    end
end

-- ==================================== 30. Defiled temple spiders ====================================

-- Each wave comes out of three holes, four spiders a hole in wave order
local SpiderHoles = {
    { out = { 436.22869873047, 26.849609375, 45.836368560791 }, to = { 436.36901855469, 25.83984375, 51.633331298828 } },
    { out = { 425.29034423828, 26.849609375, 54.974563598633 }, to = { 430.04388427734, 26.875, 54.684524536133 } },
    { out = { 446.75, 26.849609375, 55.75 },                     to = { 442.81484985352, 26.888671875, 55.478549957275 } },
}
local SpiderSpawnAnim = "SPIDER_Rig_DFLT_UTIL_Spawn_01_93c4751e-baab-8074-9c84-22e0662fd79c"

local SpiderWave1 = { E.DSpider11, E.DSpider12, E.DSpider13, E.DSpider14, E.DSpider15, E.DSpider16, E.DSpider17, E.DSpider18, E.DSpider19, E.DSpider110, E.DSpider111, E.DSpider112 }
local SpiderWave2 = { E.DSpider21, E.DSpider22, E.DSpider23, E.DSpider24, E.DSpider25, E.DSpider26, E.DSpider27, E.DSpider28, E.DSpider29, E.DSpider210, E.DSpider211, E.DSpider212 }

--Summon a spider horde wave
local function SpiderHorde(wave, number)
    Log("Defiled spiders: wave %s", number)
    for i, spider in ipairs(wave) do
        if Osi.IsDead(spider) == 0 then
            local hole = SpiderHoles[math.ceil(i / 4)]
            Osi.AppearAtPosition(spider, hole.out[1], hole.out[2], hole.out[3], 1, SpiderSpawnAnim, "", 0)
            Osi.SetOnStage(spider, 1)
            MoveTo(spider, hole.to[1], hole.to[2], hole.to[3], "Run")
        end
    end
end

-- Spider horde: second wave comes once 7 of the first wave are dead
local function CheckSpiderWave2()
    if not EncounterOn(30) or Osi.IsOnStage(E.DSpider21) == 1 or Osi.IsDead(E.DSpider21) == 1 then
        return
    end
    if CountDead(SpiderWave1) >= 7 then
        SpiderHorde(SpiderWave2, 2)
    end
end

-- Kill the bait and the first wave comes, kill 7 of those and the second comes
function WLD.SpiderHordeDied(character)
    if (UUID(character) == E.DSpider0) then
        SpiderHorde(SpiderWave1, 1)
    end
    if InList(SpiderWave1, character) then
        CheckSpiderWave2()
    end
end

-- ==================================== 31. Gnoll backdoor ====================================

local BackdoorGnolls = { E.BackdoorGnoll1, E.BackdoorGnoll2, E.BackdoorGnoll3 }

-- They walk in and set off the trap, unless you went in the front
function WLD.GnollBackdoorSpotted(character, targetcharacter)
    -- Changed: OnSaw hands over bare UUIDs now, so no cutting here.
    -- if UUID(targetcharacter) == E.BackdoorGnoll3 and
    if targetcharacter == E.BackdoorGnoll3 and
        not running.GnollBackdoor and
        Osi.IsPlayer(character) == 1 and
        Osi.IsDestroyed(E.BackdoorBarricade) == 0 then
        running.GnollBackdoor = true
        MoveTo(E.BackdoorGnoll3, 49.923347473145, 28.5263671875, 563.97900390625, "Walk")
        Log("Gnoll backdoor: they're breaking in")
        Ext.Timer.WaitFor(4000, function()
            Osi.Attack(E.BackdoorGnoll3, E.BackdoorBarricade, 1)
            Osi.ApplyDamage(E.BackdoorBarricade, 25, "Bludgeoning", E.BackdoorGnoll3)
            Ext.Timer.WaitFor(2000, function()
                MoveTo(E.BackdoorGnoll1, 50.958168029785, 30.1865234375, 591.98620605469, "Walk")
                MoveTo(E.BackdoorGnoll2, 49.56689453125, 29.6904296875, 588.1772460937, "Walk")
                MoveTo(E.BackdoorGnoll3, 52.401023864746, 29.3310546875, 587.01403808594, "Walk")
            end)
        end)
    end
end

--If using front of cave turn off backdoor, unless they've already broken in
function WLD.GnollBackdoorCancel(object)
    if UUID(object) == E.Flind and Osi.IsDestroyed(E.BackdoorBarricade) == 0 then
        Log("Gnoll backdoor: front door fight started, backdoor gnolls removed")
        -- Changed: was a SetOnStage loop. If 31 was off they were already hidden and written down, so ticking it back on
        -- brought them back after the front door fight. Remove takes them off stage and crosses them off that list too.
        Encounters.Remove("WLD_31", BackdoorGnolls)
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
    -- Changed: OnSaw hands over bare UUIDs now, so no cutting here.
    -- local uuid = UUID(character)
    for _, drow in ipairs(DrowAssassins) do
        -- if uuid == drow.assassin then
        if character == drow.assassin then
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
    local uuid = UUID(object)
    for _, drow in ipairs(DrowAssassins) do
        if uuid == drow.assassin then
            Osi.SetFlag(drow.flag, Null, 0, 1)
            Log("Drow assassin %n in combat, no more rolls", drow.assassin)
        end
    end
end

-- ==================================== 33. Juvenile red dragon ====================================
-- TODO: If chill with the gith and they all scurry off, the dragon should fly away or some shit.

-- Takes after the gith patrol: neutral while they are, hostile once their fight kicks off
local function DragonFollowsGith()
    if Osi.IsOnStage(E.JuvDragon) == 1 and Osi.IsDead(E.JuvDragon) == 0 then
        Osi.SetFaction(E.JuvDragon, Osi.GetFaction(E.GithCaptain))
        Log("Red dragon sides with the gith")
    end
end

-- Vanilla turns the gith hostile right before their fight starts, so he catches up then
function WLD.DragonGithFight(object)
    if UUID(object) == E.GithCaptain then
        DragonFollowsGith()
    end
end

-- ==================================== 36. Duergar patrol ====================================

-- Each trigger sends the patrol to its own end of the route, see Common/Patrols.lua
local DuergarTriggers = {
    { trigger = E.DuergarTrigger1, roll = "DUERGARROLL1", destination = 2, prepared = 24 }, -- east end
    { trigger = E.DuergarTrigger2, roll = "DUERGARROLL2", destination = 4, prepared = 30 }, -- west end
}

-- Both duergar triggers lead here. Flag and march go first: GetDistanceTo gives nil for anyone off the level
-- (party in camp etc), and when that errored first the march never went and it kept re-firing
function WLD.DuergarMarch(which, cause)
    if Osi.GetFlag(Flags.DuergarMarch, Null) == 1 then
        return
    end
    local march = DuergarTriggers[which]
    Osi.SetFlag(Flags.DuergarMarch, Null, 0, 1)
    Patrols.GoTo(E.DArmyRanger, march.destination)
    Osi.SetOnStage(E.DuergarTrigger1, 0)
    Osi.SetOnStage(E.DuergarTrigger2, 0)
    Log("Duergar march started")
    for _, player in ipairs(PlayersNear(march.trigger, 20)) do
        Log("%n rolls Perception for the duergar", player)
        Osi.RequestPassiveRoll(player, cause, "", "Perception", DCs.Act1VeryHard, 0, march.roll)
    end
end

-- Either roll shuts off both auras. Spotting them from further along the route gives longer to prepare
function WLD.DuergarRollResult(which, roller, resultType)
    Log("Duergar roll %s by %n: %s", which, roller, resultType == 1 and "heard them" or "missed")
    Osi.RemoveStatus(E.DuergarTrigger1, "MMM_DETECTION_DUERGAR1_AURA", "")
    Osi.RemoveStatus(E.DuergarTrigger2, "MMM_DETECTION_DUERGAR2_AURA", "")
    if resultType == 1 then
        -- Whoever heard them gets the message, not just the host
        Notify(roller, Text.DuergarFootsteps)
        PreparedBoost(DuergarTriggers[which].prepared)
    end
end

function WLD.DuergarMarchFight(object)
    if UUID(object) == E.DArmyNecro then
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
    if UUID(item) == E.CaveInRock and EncounterOn(37) then
        SetEventState("CaveInStarted", true)
        Log("Cave-in rock broken by %n", character)
        Osi.RequestPassiveRoll(character, E.WeakBeholder, "", "Perception", DCs.Act1Challenging, 0, "CAVEINROLL")
    end
end

function WLD.CaveInRollResult(roller, resultType)
    Log("Cave-in roll by %n: %s", roller, resultType == 1 and "heard it" or "missed")
    if resultType == 1 then
        -- Whoever heard it gets the message, not just the host
        Notify(roller, Text.CaveIn)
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

-- Each baby breaks out of its own egg, staggered a bit
local BuletteHatchlings = {
    { bulette = E.Bulette1, egg = "c1525d16-e04a-4020-aacf-1793ce7bad0a", delay = 1900 },
    { bulette = E.Bulette2, egg = "98ba567a-55a1-41b0-862f-91cba7ef5f12", delay = 1200 },
    { bulette = E.Bulette3, egg = "b9733724-bf9c-4a64-9df1-750fb0bde98e", delay = 2800 },
    { bulette = E.Bulette4, egg = "7e217bec-2586-4b75-85b9-aefc89cf92d1", delay = 1800 },
    { bulette = E.Bulette5, egg = "b772eeae-bb23-4566-8066-d7f5620b8939", delay = 1800 },
    { bulette = E.Bulette6, egg = "7fc7e579-c8df-450f-906b-5eaffb75219d", delay = 1500 },
    { bulette = E.Bulette7, egg = "7c7269ca-a9fd-4651-9881-4a521b864a2f", delay = 2400 },
    { bulette = E.Bulette8, egg = "7e46dfca-3438-4394-9b28-bc0ca7c0d4af", delay = 600 },
    { bulette = E.Bulette9, egg = "000afafe-7263-43c1-be0c-87e9648305fa", delay = 2700 },
}

--Hatch all the baby bulettes that aren't out yet
local function BuletteHatch()
    if not EncounterOn(39) then
        return
    end
    Osi.SetOnStage(E.BuletteTrigger, 0)
    Log("Bulette nest hatching")
    for _, baby in ipairs(BuletteHatchlings) do
        if NeverAppeared(baby.bulette) then
            Ext.Timer.WaitFor(baby.delay, function()
                Osi.SetOnStage(baby.bulette, 1)
                Osi.ApplyDamage(baby.egg, 30, "Bludgeoning", "")
                Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Bulette, baby.bulette, E.MamaBulette)
            end)
        end
    end
end

WLD.BuletteHatch = BuletteHatch

-- Mama bulette spits out what she ate
function WLD.ConsumeBulette(target)
    Log("Mama bulette spits out %n's stuff", target)
    Ext.Timer.WaitFor(1500, function()
        local entity = Ext.Entity.Get(target)
        if not (entity and entity.InventoryOwner) then
            return
        end
        for _, p in pairs(entity.InventoryOwner.PrimaryInventory.InventoryContainer.Items) do
            Osi.Drop(p.Item.Uuid.EntityUuid)
        end
    end)
end

-- ==================================== 40. Mega Mimic ====================================

local HarperMimics = { E.HarperMimic1, E.HarperMimic2, E.HarperMimic3 }

local HarperMimicSpots = {
    { -685.5205078125, -6.07421875, 375.92196655273, "MIMIC1DIE" },
    { -688.21392822266, -6.6494140625, 376.70120239258, "MIMIC2DIE" },
    { -687.03607177734, -6.9794921875, 372.26666259766, "MIMIC3DIE" },
}

--Merge the mimics
local function MimicBossFight()
    Log("Harper mimics merging into the Mega Mimic")
    Ext.Timer.WaitFor(3000, function()
        for _, mimic in ipairs(HarperMimics) do
            Osi.SetOnStage(mimic, 0)
        end
        Ext.Timer.WaitFor(100, function()
            Osi.PlayEffectAtPosition("350a65d5-3bc6-9656-87f9-cec27d891882", -687.18841552734, -6.3623046875, 376.60565185547, 7)
            Osi.SetOnStage(E.MegaMimic, 1)
        end)
    end)
end

-- Mimic boss: once all three Harper mimics are dead they merge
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
    local dead = CountDead(HarperMimics)
    Log("Harper mimic died, %s of 3 down", dead)
    if Osi.IsDead(E.MegaMimic) == 0 then
        local uuid = UUID(character)
        for i, mimic in ipairs(HarperMimics) do
            if uuid == mimic then
                local spot = HarperMimicSpots[i]
                Osi.TeleportToPosition(mimic, spot[1], spot[2], spot[3], spot[4], 0, 0, 0, 1, 1)
            end
        end
        Osi.PlayEffectAtPosition("3e398ec8-03ca-ba6d-ceaa-c1cf2cac7c3e", -687.05163574219, -6.490234375, 374.89181518555, dead)
    end
    CheckMimicBoss()
end

-- The three Harper mimics merge, and split back up when it dies
function WLD.MimicBossDied(character)
    if InList(HarperMimics, character) then
        HarperMimicDied(character)
    end
    if (UUID(character) == E.MegaMimic) then
        Log("Mega Mimic died, splitting back up")
        Ext.Timer.WaitFor(1000, function()
            for _, mimic in ipairs(HarperMimics) do
                Osi.SetOnStage(mimic, 1)
            end
            Osi.SetOnStage(E.MegaMimic, 0)
        end)
    end
end

-- ==================================== 41. Lava elemental ====================================

-- Comes out of the mithral vein when you break it
function WLD.MithralVeinBroken(item)
    if UUID(item) == E.MithralVein and EncounterOn(41) then
        Osi.SetOnStage(E.LavaElemental, 1)
        Log("Mithral vein broken, lava elemental out")
        MoveTo(E.LavaElemental, -633.51263427734, 10.690246582031, 258.11077880859, "Run")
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
    local uuid = UUID(item)
    if uuid == E.GrymBossMarker then
        Osi.OpenMessageBox(character, "MMM_BOSSMARKER_GRYM")
    elseif uuid == E.RedDragonBossMarker then
        Osi.OpenMessageBox(character, "MMM_BOSSMARKER_JUVENILERED")
    end
end

-- Added the EncounterOn(33) and (43) checks, breaking a tombstone let its boss out even with that boss turned off.
function WLD.BossMarkerBroken(item)
    local uuid = UUID(item)
    if uuid == E.RedDragonBossMarker and EncounterOn(33) then
        Osi.SetOnStage(E.JuvDragon, 1)
        DragonFollowsGith()
        Log("Dragon tombstone broken, dragon released")
    elseif uuid == E.GrymBossMarker and EncounterOn(43) then
        Osi.SetFlag(Flags.Grym, Null, 0, 1)
        Log("Grym tombstone broken")
    end
end

-- With the tombstone broken, the forge spirits come out instead of regular Grym. Only when he goes on, not off
function WLD.GrymOnStage(object, isOnStageNow)
    if isOnStageNow == 1 and UUID(object) == E.Grym and EncounterOn(43) then
        if Osi.IsDestroyed(E.GrymBossMarker) == 0 then
            return
        end
        Osi.SetFlag(Flags.Grym, Null, 0, 1)
        Osi.SetOnStage(E.Grym, 0)
        Log("Grym upgraded, forge spirits out")
        -- Osi.SetOnStage(Grym2, 1)
        Osi.SetOnStage(E.ForgeGhost1, 1)
        Osi.SetOnStage(E.ForgeGhost2, 1)
    end
end

function WLD.GrymDied(character)
    if UUID(character) == E.Grym2 then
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
    local BaileyShoe = Osi.CreateAt("c4fe6d69-b19a-40e6-b01f-f2e7e3fdec9d", -436.75, 28.685546875, -523.25, 0, 1, "") --[[@as GUIDSTRING]]
    Ext.Timer.WaitFor(100, function()
        Log("Shoe spawned: %n", BaileyShoe)
        Osi.ItemDragToPosition(BaileyShoe, -443.29486083984, 27.8359375, -523.27209472656)
        Osi.PlayEffectAtPosition("5fb9e2fa-2b54-26ac-8d10-d9dfa9ef9da0", -443.29486083984, 27.8359375, -523.27209472656, 2)
        Osi.PlaySound(BaileyShoe, "Spell_Impact_Utility_Jump_L1to3")
    end)
end

-- Ol' Gregg: kill all six raft duergar, 30s later the shoe, 30s after that Gregg
local BoatDuergar = { E.RaftCaptain, E.RaftAlchemist, E.RaftDefiant, E.RaftDilligent, E.RaftRude, E.RaftRatty }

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
local GreggMoveToCamp = UUID(Flags.GreggMoveToCamp)

function WLD.GreggFlagSet(flag)
    if UUID(flag) == GreggMoveToCamp then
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

-- TODO: Make this a helper?
local function ClosestPartyMember(object)
    local target, closest
    for _, player in ipairs(Players()) do
        local distance = Osi.GetDistanceTo(object, player)
        if distance and (not closest or distance < closest) then
            target, closest = player, distance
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
        -- Changed: the target's faction is the same for all three, so it's looked up once instead of every loop.
        local targetFaction = Osi.GetFaction(target) --[[@as FACTION]]
        for _, perch in ipairs(LolthPerches) do
            local drowFaction = Osi.GetFaction(perch.drow) --[[@as FACTION]]
            Osi.SetHostileAndEnterCombat(drowFaction, targetFaction, perch.drow, target)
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
    if UUID(object) == E.LolthCandle then
        LolthEvent()
    end
end

-- ==================================== Events ====================================

-- Timers don't survive a load, so saving partway through an event leaves it started but never finished
-- Every event function skips whatever's already done or turned off, so this just kicks off the ones that had started
local function ResumeInterruptedEvents()
    -- Added: Team Trajectile, one got saved halfway through running off. With it turned off they just go off stage,
    -- otherwise Hide writes them down and re-ticking it brings them back stuck.
    if EncounterOn(3) then
        TrioResume(Trio, TrioEscape, Log)
    else
        for _, member in ipairs(Trio) do
            if Osi.GetFlag(member.flag, Null) == 1 then
                Osi.SetOnStage(member.thief, 0)
            end
        end
    end
    if Osi.IsInCombat(E.BugbearChallenger) == 1 then
        local bugbearCombat = Osi.CombatGetGuidFor(E.BugbearChallenger) --[[@as GUIDSTRING]]
        if Osi.CombatGetInvolvedPlayersCount(bugbearCombat) == 0 and AudienceFighting(bugbearCombat) then
            Log("Bugbear champion fight still going, invulnerable again")
            BugbearInvulnerable()
        end
    end
    CheckSpiderWave2()
    StartGreggEvent()
    CheckMimicBoss()
    -- Lolth: candle got lit
    if GetEventState("LolthCalled") then
        LolthEvent()
    end
    -- Bulettes: the trigger goes off stage the moment they hatch
    if Osi.IsOnStage(E.BuletteTrigger) == 0 then
        BuletteHatch()
    end
    -- Cave-in: rock got broken, skip the roll
    if GetEventState("CaveInStarted") then
        Ext.Timer.WaitFor(1000, CaveIn)
    end
    -- Chicken run: they're only on stage while it's running
    if Osi.IsOnStage(E.Chickenrunner) == 1 then
        ChickenEvent()
    end
    -- Oof: saved between the horn and him turning up
    SpawnOof()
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
    WLD.DragonGithFight(object)              -- 33
    WLD.DuergarMarchFight(object)            -- 36
end

--[[
function WLD.OnCombatRoundStarted(combatGuid, round)
    if round == 2 then
        WLD.ZakrugReinforcements() -- 9
        WLD.ItsComplicated()       -- 21
    end
end]]
function WLD.OnCombatRoundStarted(_, round)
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

-- Changed: Saw fires every time anyone sees anyone, so both UUIDs get cut once here instead of in each handler.
-- Osi calls and the logs take bare UUIDs fine.
--[[
function WLD.OnSaw(character, targetcharacter)
    WLD.GoblinAmbushSpring(character, targetcharacter)   -- 6
    WLD.ChickenRunSpotted(character, targetcharacter)    -- 28
    WLD.GnollBackdoorSpotted(character, targetcharacter) -- 31
    WLD.DrowAmbushSpring(character, targetcharacter)     -- 32
end]]
function WLD.OnSaw(character, targetcharacter)
    local seer, seen = UUID(character), UUID(targetcharacter)
    WLD.GoblinAmbushSpring(seer, seen)   -- 6
    WLD.ChickenRunSpotted(seer, seen)    -- 28
    WLD.GnollBackdoorSpotted(seer, seen) -- 31
    WLD.DrowAmbushSpring(seer, seen)     -- 32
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
    DUERGARROLL1 = function(roller, resultType) WLD.DuergarRollResult(1, roller, resultType) end, -- 36
    DUERGARROLL2 = function(roller, resultType) WLD.DuergarRollResult(2, roller, resultType) end,
    CAVEINROLL   = function(roller, resultType) WLD.CaveInRollResult(roller, resultType) end,    -- 37
}

--[[
function WLD.OnRollResult(eventName, roller, rollsubject, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end]]
function WLD.OnRollResult(eventName, roller, _, resultType)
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

--[[
function WLD.OnUsingSpellOnTarget(caster, target, spell)
    if spell == "MMM_Target_CONSUMEBULETTE" then
        WLD.ConsumeBulette(target) -- 39
    end
end]]
function WLD.OnUsingSpellOnTarget(_, target, spell)
    if spell == "MMM_Target_CONSUMEBULETTE" then
        WLD.ConsumeBulette(target) -- 39
    end
end

function WLD.OnFlagSet(flag)
    WLD.GreggFlagSet(flag) -- Boss 1
end

function WLD.OnWentOnStage(object, isOnStageNow)
    WLD.GrymOnStage(object, isOnStageNow) -- 43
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
    UrinatingGoblin()
    -- Patrols and wanderers are in Common/Patrols.lua
    GrymFailsafe()
    -- MikeTalking()
    ResumeInterruptedEvents()
end

-- ==================================== Return ====================================

return WLD
