-- ==================================== Helpers ====================================

local Null = "NULL_00000000-0000-0000-0000-000000000000"

--Factions
local FAbsoluteUndead = "60749034-59cb-4551-b5ea-07d1edd617a9"
local FOrpheusGish = "ACT2B_INT_Orpheus_ad62a159-c6fb-43ae-a682-63c139905874"
local FNeutral = "cfb709b3-220f-9682-bcfb-6f0d8837462e"
local FPlayer = "Hero_Player1_6545a015-1b3d-66a4-6a0e-6ec62065cdb7"
local FEvil = "Evil_NPC_64321d50-d516-b1b2-cfac-2eb773de1ff6"

--Flags
local InitiateAct3 = "MMM_Act3_Initiate_97abff9b-6ae8-4aac-a9f6-efab3d0474fc"
local Act3SeaCreatures1Flag = "MMM_Act3_SeaCreatures1_a01e04a5-2a48-47f8-95a0-25d3571db7bf"
local Act3SeaCreatures2Flag = "MMM_Act3_SeaCreatures2_f93da608-0bba-4eda-87ed-3f468fd4fc14"
local Act3HillGiantFlag = "MMM_Act3_HillGiant_0fcf3ed1-7fae-4c81-b137-3bf9aceeee7e"
local Act2AdamFlag = "MMM_Act2_Adam_f054a046-1bec-45b2-967c-a30cda09db62"
local Act2LiamFlag = "MMM_Act2_Liam_e8712d83-3a05-4948-9934-f2842e5cf360"
local Act2MikeFlag = "MMM_Act2_Mike_67d7b164-a43d-4c44-b64e-a5d449c02e8a"
local Act3AdamFlag = "MMM_Act3_Adam_5c52b843-5241-45bc-b1fb-01c01a36abe9"
local Act3LiamFlag = "MMM_Act3_Liam_a91c83b9-f510-44cc-b851-ac303e8ed86b"
local Act3MikeFlag = "MMM_Act3_Mike_73c1a7d3-f348-43e8-b689-7f17abb1b05a"

local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local E = Encounters.Level("BGO")
local ApplyStatus_SpeakOverhead = Helpers.SpeakOverhead
local UUID = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead = Helpers.CountDead
local AllDead = Helpers.AllDead
local InList = Helpers.InList
local Log = Helpers.Logger("BGO")

local BGO = {}

-- ==================================== Stuff ====================================

--On Load
local function InitiateMonstersRivingtonlands()
    -- 3. Sea creatures on the beach
    if Osi.GetFlag(Act3SeaCreatures1Flag, Null) == 0 then
        Osi.ApplyStatus(E.SeaCreatureMound, "MMM_DETECTION_SAHUAGIN1_AURA", -1, 1, E.SeaCreatureMound)
    end
    -- 4. Sea creatures at the wreck
    if Osi.GetFlag(Act3SeaCreatures2Flag, Null) == 0 then
        Osi.ApplyStatus(E.SeaCreatureChest, "MMM_DETECTION_SAHUAGIN2_AURA", -1, 1, E.SeaCreatureChest)
    end
    Osi.SetOnStage(E.SeaCreature101, 0)
    Osi.SetOnStage(E.SeaCreature102, 0)
    Osi.SetOnStage(E.SeaCreature103, 0)
    Osi.SetOnStage(E.SeaCreature104, 0)
    Osi.SetOnStage(E.SeaCreature201, 0)
    Osi.SetOnStage(E.SeaCreature202, 0)
    Osi.SetOnStage(E.SeaCreature203, 0)
    Osi.SetOnStage(E.SeaCreature204, 0)
    -- 2. Hill giant and the chicken
    Osi.SetOnStage(E.HillGiant, 0)
end

local function ModifyMonstersRivington()
    -- 1. Team Trajectile event #4
    if Osi.GetFlag(Act2AdamFlag, Null) == 1 and
        Osi.GetFlag(Act2MikeFlag, Null) == 1 and
        Osi.GetFlag(Act2LiamFlag, Null) == 1 and
        Osi.GetFlag(Act3AdamFlag, Null) == 0 and
        Osi.GetFlag(Act3MikeFlag, Null) == 0 and
        Osi.GetFlag(Act3LiamFlag, Null) == 0 then
        Osi.SetOnStage(E.Adam3, 1)
        Osi.SetOnStage(E.Mike3, 1)
        Osi.SetOnStage(E.Liam3, 1)
    else
        Osi.SetOnStage(E.Adam3, 0)
        Osi.SetOnStage(E.Mike3, 0)
        Osi.SetOnStage(E.Liam3, 0)
    end
end

-- ==================================== 1. Team Trajectile event #4 ====================================

function BGO.TrajectileFight(object)
    if UUID(object) == UUID(E.Adam3) then
        Log("Team Trajectile fight started")
        ApplyStatus_SpeakOverhead(E.Adam3, "MMM_ADAMCOMBAT")
    end
end

-- They get knocked down, get back up and run for it
function BGO.TrajectileDied(character)
    if UUID(character) == UUID(E.Adam3) then
        Osi.SetFlag(Act3AdamFlag, Null, 0, 1)
        Log("Team Trajectile: Adam goes down and runs for it")
        Osi.SetCanFight(E.Adam3, 0)
        Osi.Resurrect(E.Adam3, "", 0)
        Osi.AddBoosts(E.Adam3, "Invulnerable", "", E.Adam3)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Adam3, 66.855728149414, 54.294921875, -138.26065063477, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Adam3, "MMM_ADAMRUNAWAY1")
            Osi.ApplyStatus(E.Adam3, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Adam3, 66.855728149414, 54.294921875, -138.26065063477, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Adam3, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Adam3, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Liam3) then
        Osi.SetFlag(Act3LiamFlag, Null, 0, 1)
        Log("Team Trajectile: Liam goes down and runs for it")
        Osi.SetCanFight(E.Liam3, 0)
        Osi.Resurrect(E.Liam3, "", 0)
        Osi.AddBoosts(E.Liam3, "Invulnerable", "", E.Liam3)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Liam3, 66.855728149414, 54.294921875, -138.26065063477, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Liam3, "MMM_LIAMRUNAWAY1")
            Osi.ApplyStatus(E.Liam3, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Liam3, 66.855728149414, 54.294921875, -138.26065063477, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Liam3, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Liam3, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Mike3) then
        Osi.SetFlag(Act3MikeFlag, Null, 0, 1)
        Log("Team Trajectile: Mike goes down and runs for it")
        Osi.SetCanFight(E.Mike3, 0)
        Osi.Resurrect(E.Mike3, "", 0)
        Osi.AddBoosts(E.Mike3, "Invulnerable", "", E.Mike3)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Mike3, 66.855728149414, 54.294921875, -138.26065063477, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Mike3, "MMM_MIKERUNAWAY1")
            Osi.ApplyStatus(E.Mike3, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Mike3, 66.855728149414, 54.294921875, -138.26065063477, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Mike3, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Mike3, 0)
                    end)
                end)
            end)
        end)
    end
end

-- ==================================== 2. Hill giant and the chicken ====================================

local function HillGiantAttack()
    if Osi.GetFlag(Act3HillGiantFlag, Null) == 1 then
        return
    end
    Osi.SetFlag(Act3HillGiantFlag, Null, 0, 1)
    Log("Dead chicken looted, hill giant attacks")
    Osi.SetOnStage(E.HillGiant, 1)
    Osi.UseSpellAtPosition(E.HillGiant, "Projectile_Jump", 104.91307067871, 55.8115234375, -54.232204437256, 1)
    Ext.Timer.WaitFor(1500, function()
        ApplyStatus_SpeakOverhead(E.HillGiant, "MMM_HILLGIANTSPEAK")
    end)
end

function BGO.ChickenLooted(lootedCharacter)
    if UUID(lootedCharacter) == UUID(E.RivingtonDeadChicken) then
        HillGiantAttack()
    end
end

-- ==================================== 3. Sea creatures on the beach ====================================

local function SeaCreatureAmbush1()
    -- Already jumped out
    if not NeverAppeared(E.SeaCreature101) then
        return
    end
    -- First time: switch the aura off, anyone close gets a roll to spot them, then come back in 3s to jump out
    if Osi.GetFlag(Act3SeaCreatures1Flag, Null) == 0 then
        Osi.SetFlag(Act3SeaCreatures1Flag, Null, 0, 1)
        Log("Sea creatures on the beach triggered")
        Osi.RemoveStatus(E.SeaCreatureMound, "MMM_DETECTION_SAHUAGIN1_AURA")
        local CWEntity = Ext.Entity.Get(E.SeaCreature101)
        local CWpos = CWEntity.Transform.Transform.Translate
        for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
            Playeruuid = entity.Uuid.EntityUuid
            if Osi.IsTagged(Playeruuid, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
                local CWtarget = entity.Transform.Transform.Translate
                local distance = math.sqrt((CWpos[1] - CWtarget[1]) ^ 2 + (CWpos[2] - CWtarget[2]) ^ 2 +
                    (CWpos[3] - CWtarget[3]) ^ 2)
                if distance <= 30 then
                    Log("%s rolls Perception for the beach sea creatures", Playeruuid)
                    Osi.RequestPassiveRoll(Playeruuid, E.SeaCreature101, "", "Perception",
                        "Act1_Challenging_5e7ff0e9-6c80-459c-a636-3a3e8417a61a", 0, "SeaCreature1Roll")
                end
            end
        end
        Ext.Timer.WaitFor(3000, SeaCreatureAmbush1)
        return
    end
    Log("Sea creatures on the beach jump out")
    Osi.SetOnStage(E.SeaCreature101, 1)
    Osi.SetOnStage(E.SeaCreature102, 1)
    Osi.SetOnStage(E.SeaCreature103, 1)
    Osi.SetOnStage(E.SeaCreature104, 1)
    Osi.UseSpellAtPosition(E.SeaCreature101, "Projectile_Jump", 65.64143371582, 0.8603515625, 92.970504760742, 1)
    Osi.UseSpellAtPosition(E.SeaCreature102, "Projectile_Jump", 69.11190032959, 1.2705078125, 91.941635131836, 1)
    Osi.UseSpellAtPosition(E.SeaCreature103, "Projectile_Jump", 71.75, 0.369140625, 96.75, 1)
    Osi.UseSpellAtPosition(E.SeaCreature104, "Projectile_Jump", 69.18742, 0.3857422, 95.10631, 1)
    Ext.Timer.WaitFor(700, function()
        Osi.PlayEffectAtPosition("7e3869fb-18e6-bf38-378e-eb8807ed1641", 70.75, 0.052566528320312, 99.75, 20)
        Ext.Timer.WaitFor(1000, function()
            Osi.Die(E.SeaCreatureMound, 0, E.SeaCreatureMound, 0, 1, 500)
        end)
    end)
end

-- ==================================== 4. Sea creatures at the wreck ====================================

local function SeaCreatureAmbush2()
    -- Already jumped out
    if not NeverAppeared(E.SeaCreature201) then
        return
    end
    -- First time: switch the aura off, anyone close gets a roll to spot them, then come back in 3s to jump out
    if Osi.GetFlag(Act3SeaCreatures2Flag, Null) == 0 then
        Osi.SetFlag(Act3SeaCreatures2Flag, Null, 0, 1)
        Log("Sea creatures at the wreck triggered")
        Osi.RemoveStatus(E.SeaCreatureChest, "MMM_DETECTION_SAHUAGIN2_AURA")
        local CWEntity = Ext.Entity.Get(E.SeaCreature201)
        local CWpos = CWEntity.Transform.Transform.Translate
        for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
            Playeruuid = entity.Uuid.EntityUuid
            if Osi.IsTagged(Playeruuid, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
                local CWtarget = entity.Transform.Transform.Translate
                local distance = math.sqrt((CWpos[1] - CWtarget[1]) ^ 2 + (CWpos[2] - CWtarget[2]) ^ 2 +
                    (CWpos[3] - CWtarget[3]) ^ 2)
                if distance <= 30 then
                    Log("%s rolls Perception for the wreck sea creatures", Playeruuid)
                    Osi.RequestPassiveRoll(Playeruuid, E.SeaCreature201, "", "Perception",
                        "Act1_Challenging_5e7ff0e9-6c80-459c-a636-3a3e8417a61a", 0, "SeaCreature2Roll")
                end
            end
        end
        Ext.Timer.WaitFor(3000, SeaCreatureAmbush2)
        return
    end
    Log("Sea creatures at the wreck jump out")
    Osi.SetOnStage(E.SeaCreature201, 1)
    Osi.SetOnStage(E.SeaCreature202, 1)
    Osi.SetOnStage(E.SeaCreature203, 1)
    Osi.SetOnStage(E.SeaCreature204, 1)
    Osi.UseSpellAtPosition(E.SeaCreature201, "Projectile_Jump", -91.25, -0.30078125, 102.25, 1)
    Osi.UseSpellAtPosition(E.SeaCreature202, "Projectile_Jump", -86.25, -0.115234375, 97.25, 1)
    Osi.UseSpellAtPosition(E.SeaCreature203, "Projectile_Jump", -90.487930297852, 2.4921875, 107.23223114014, 1)
    Osi.UseSpellAtPosition(E.SeaCreature204, "Projectile_Jump", -94.87745, 2.40625, 105.5744, 1)
    Ext.Timer.WaitFor(700, function()
        Osi.PlayEffectAtPosition("7e3869fb-18e6-bf38-378e-eb8807ed1641", -80.329879760742, -2.1445188522339,
            107.9024810791, 20)
        Ext.Timer.WaitFor(1000, function()
            Osi.Die(E.SeaCreatureChest, 0, E.SeaCreatureChest, 0, 1, 500)
        end)
    end)
end

-- 3 and 4. Sea creatures on the beach and at the wreck
BGO.SeaCreatureAmbush1 = SeaCreatureAmbush1
BGO.SeaCreatureAmbush2 = SeaCreatureAmbush2

function BGO.SeaCreatureRollResult(roller, resultType)
    Log("Sea creature roll by %s: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        -- TODO: Localise?
        Osi.ShowNotification(roller, "You notice something moving in the water.")
        PreparedBoost(12)
    end
end

-- ==================================== 6. BODE ====================================

-- Read the book and something comes out of it
function BGO.BodeClosed(item, character)
    if UUID(item) == UUID(E.BODE) then
        Log("BODE read by %s", character)
        local CWEntity = Ext.Entity.Get(character)
        local CWpos = CWEntity.Transform.Transform.Translate
        for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
            Playeruuid = entity.Uuid.EntityUuid
            if Osi.IsPlayer(Playeruuid) == 1 then
                local CWtarget = entity.Transform.Transform.Translate
                local distance = math.sqrt((CWpos[1] - CWtarget[1]) ^ 2 + (CWpos[2] - CWtarget[2]) ^ 2 +
                    (CWpos[3] - CWtarget[3]) ^ 2)
                if distance <= 10 then
                    Osi.RequestPassiveRoll(Playeruuid, Null, "", "Arcana",
                        "Act1_Challenging_5e7ff0e9-6c80-459c-a636-3a3e8417a61a", 0, "BODERoll")
                end
            end
        end
        Osi.Die(E.BODE, 0, E.BODE, 0, 1, 500)
        Ext.Timer.WaitFor(3000, function()
            RaunchySuc = Osi.CreateAtObject(E.SuccubusRoot, character, 0, 1, "", 0)
            Osi.SetCombatGroupID(RaunchySuc, "1ae7a736-97c6-4cac-a8b8-d3636c35555a")
            RandyInc = Osi.CreateAtObject(E.IncubusRoot, character, 0, 1, "", 0)
            Osi.SetCombatGroupID(RandyInc, "1ae7a736-97c6-4cac-a8b8-d3636c35555a")
            Log("BODE demons are out: %s, %s", RaunchySuc, RandyInc)
        end)
    end
end

function BGO.BodeRollResult(roller, resultType)
    Log("BODE roll by %s: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        -- TODO: Localise?
        Osi.ShowNotification(roller, "You see the book emitting magic.")
        PreparedBoost(12)
    end
end

-- ==================================== 7. Githyanki patrol ====================================

function BGO.PatrolSeen(character, targetcharacter)
    if UUID(character) == UUID(E.RivingtonPatrol1) and Osi.IsTagged(targetcharacter, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
        Log("Githyanki patrol spotted %s", targetcharacter)
        ApplyStatus_SpeakOverhead(E.RivingtonPatrol1, "MMM_RIVINGTONPATROLSPEAK")
    end
end

-- ==================================== Events ====================================

-- Failsafes for events getting interrupted by saving/loading.
local function ResumeInterruptedEvents()
    if Osi.GetFlag(Act3SeaCreatures1Flag, Null) == 1 then
        SeaCreatureAmbush1()
    end
    if Osi.GetFlag(Act3SeaCreatures2Flag, Null) == 1 then
        SeaCreatureAmbush2()
    end
end

-- ==================================== Listeners ====================================

function BGO.OnEnteredCombat(object, combat)
    BGO.TrajectileFight(object) -- 1
end

function BGO.OnDied(character)
    BGO.TrajectileDied(character) -- 1
end

function BGO.OnSaw(character, targetcharacter)
    BGO.PatrolSeen(character, targetcharacter) -- 7
end

local StatusHandlers = {
    MMM_DETECTION_SAHUAGIN1 = function() BGO.SeaCreatureAmbush1() end, -- 3
    MMM_DETECTION_SAHUAGIN2 = function() BGO.SeaCreatureAmbush2() end, -- 4
}

function BGO.OnStatusApplied(object, status, cause)
    local handler = StatusHandlers[status]
    if handler then
        handler(object, cause)
    end
end

local RollHandlers = {
    SeaCreature1Roll = function(roller, resultType) BGO.SeaCreatureRollResult(roller, resultType) end, -- 3
    SeaCreature2Roll = function(roller, resultType) BGO.SeaCreatureRollResult(roller, resultType) end, -- 4
    BODERoll         = function(roller, resultType) BGO.BodeRollResult(roller, resultType) end,        -- 6
}

function BGO.OnRollResult(eventName, roller, rollsubject, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end

function BGO.OnCharacterLootedCharacter(player, lootedCharacter)
    BGO.ChickenLooted(lootedCharacter) -- 2
end

function BGO.OnGameBookInterfaceClosed(item, character)
    BGO.BodeClosed(item, character) -- 6
end

-- ==================================== Load ====================================

function BGO.Load()
    if Osi.GetFlag(InitiateAct3, Null) == 0 then
        Osi.SetFlag(InitiateAct3, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonstersRivingtonlands()
    end
    ModifyMonstersRivington()
    -- Pick up anything a save cut off halfway (3, 4)
    ResumeInterruptedEvents()
    -- Note: Patrols moved to Patrols.lua
    -- -- GithPatrolRoute()
    -- GithPatrolReset()
    -- GithPatrolRouteA()
end

-- ==================================== Return ====================================

return BGO
