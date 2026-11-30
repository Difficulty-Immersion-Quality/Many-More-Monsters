-- ==================================== Helpers ====================================

--CTY_Main_A
--Why did I make so many things oh god
local Null = "NULL_00000000-0000-0000-0000-000000000000"
local Adam3b = "MMM_THIEFTRIO3B_6d0c7554-12aa-4f16-bb96-78dff9ca6709"
local Liam3b = "MMM_THIEFTRIO3B_f420416e-edf0-46fe-98dc-0984574dd1bb"
local Mike3b = "MMM_THIEFTRIO3B_ec5ff08f-47b0-4706-8d20-9c73709bd5c3"
local Adam3j = "MMM_THIEFTRIO3J_0f33779b-7c84-48f1-aa29-0a574463f81a"
local Liam3j = "MMM_THIEFTRIO3J_f9b0c0c8-a916-4a9a-9cf8-63754a60fda7"
local Mike3j = "MMM_THIEFTRIO3J_15820d6d-6637-467d-850b-c13cc00fd654"

--Factions
local FAbsoluteUndead = "60749034-59cb-4551-b5ea-07d1edd617a9"
local FOrpheusGish = "ACT2B_INT_Orpheus_ad62a159-c6fb-43ae-a682-63c139905874"
local FNeutral = "cfb709b3-220f-9682-bcfb-6f0d8837462e"
local FPlayer = "Hero_Player1_6545a015-1b3d-66a4-6a0e-6ec62065cdb7"
local FEvil = "Evil_NPC_64321d50-d516-b1b2-cfac-2eb773de1ff6"

--Item List
local PrisonDoor = "DOOR_Single_Prison_Grating_Iron_A_002_6e75b249-1d4b-43e9-8672-ac854c9fed45"

--Flags
local InitiateAct3B = "MMM_Act3b_Initiate_3cf6df1d-4408-49f8-b991-f85e16f9b0a3"
local Act3AdamFlag = "MMM_Act3_Adam_5c52b843-5241-45bc-b1fb-01c01a36abe9"
local Act3LiamFlag = "MMM_Act3_Liam_a91c83b9-f510-44cc-b851-ac303e8ed86b"
local Act3MikeFlag = "MMM_Act3_Mike_73c1a7d3-f348-43e8-b689-7f17abb1b05a"
local Act3TrajectileBoss = "MMM_Act3_TrajectileBoss_a0236dd5-ef47-4600-b988-d785c4cb056f"
local Act3TrajectileJail = "MMM_Act3_TrajectileJail_75220041-b369-468a-a488-7fc3919dd231"

local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")
local ApplyStatus_SpeakOverhead = Helpers.SpeakOverhead
local UUID = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead = Helpers.CountDead
local AllDead = Helpers.AllDead
local InList = Helpers.InList
local Log = Helpers.Logger("CTY")

local CTY = {}
local running = {}

-- ==================================== Stuff ====================================

--On Load
local function InitiateMonstersCitylands()
end

local function ModifyMonstersCity()
    if Osi.GetFlag(Act3AdamFlag, Null) == 1 and
        Osi.GetFlag(Act3MikeFlag, Null) == 1 and
        Osi.GetFlag(Act3LiamFlag, Null) == 1 and
        Osi.GetFlag(Act3TrajectileBoss, Null) == 0 then
        Osi.SetOnStage(Adam3b, 1)
        Osi.SetOnStage(Mike3b, 1)
        Osi.SetOnStage(Liam3b, 1)
    else
        Osi.SetOnStage(Adam3b, 0)
        Osi.SetOnStage(Mike3b, 0)
        Osi.SetOnStage(Liam3b, 0)
    end
    if Osi.GetFlag(Act3TrajectileBoss, Null) == 1 and
        Osi.GetFlag(Act3TrajectileJail, Null) == 0 then
        Osi.SetOnStage(Adam3j, 1)
        Osi.SetOnStage(Mike3j, 1)
        Osi.SetOnStage(Liam3j, 1)
    else
        Osi.SetOnStage(Adam3j, 0)
        Osi.SetOnStage(Mike3j, 0)
        Osi.SetOnStage(Liam3j, 0)
    end
end

-- ==================================== 1. Team Trajectile event #5 ====================================

-- Team Trajectile Boss intro, once per session so it doesn't replay for every party member walking in.
local function TeamTrajectileBoss()
    if running.BossIntro then
        return
    end
    running.BossIntro = true
    Log("Team Trajectile boss intro")
    ApplyStatus_SpeakOverhead(Mike3b, "MMM_TRAJECTILEBOSSSPEAK")
    Ext.Timer.WaitFor(1500, function()
        ApplyStatus_SpeakOverhead(Liam3b, "MMM_TRAJECTILEBOSSSPEAK2")
        Ext.Timer.WaitFor(1000, function()
            Osi.ApplyStatus(Adam3b, "MMM_TEAMTRAJECTILEBLASTOFF", -1, 1, "")
            Osi.ApplyStatus(Liam3b, "MMM_TEAMTRAJECTILEBLASTOFF", -1, 1, "")
            Osi.ApplyStatus(Mike3b, "MMM_TEAMTRAJECTILEBLASTOFF", -1, 1, "")
        end)
    end)
end

-- The trio bail once any of them starts a turn under 50 HP.
local function TeamTrajectileLoss(character)
    if running.Leaving or Osi.GetFlag(Act3TrajectileBoss, Null) == 1 then
        return
    end
    if UUID(character) ~= UUID(Adam3b) and UUID(character) ~= UUID(Liam3b) and UUID(character) ~= UUID(Mike3b) then
        return
    end
    if Osi.GetHitpoints(character) > 50 then
        return
    end
    running.Leaving = true
    Log("%s under 50 HP, Team Trajectile bail", character)
    ApplyStatus_SpeakOverhead(Mike3b, "MMM_TRAJECTILEBOSSSPEAK3")
    Ext.Timer.WaitFor(3200, function()
        Osi.UseSpellAtPosition(Adam3b, "MMM_Shout_MassDimensionDoor", -1.0690089464188, 24.9501953125, 777.80303955078, 1)
        Osi.UseSpellAtPosition(Liam3b, "MMM_Shout_MassDimensionDoor", -1.0690089464188, 24.9501953125, 777.80303955078, 1)
        Osi.UseSpellAtPosition(Mike3b, "MMM_Shout_MassDimensionDoor", -1.0690089464188, 24.9501953125, 777.80303955078, 1)
        Ext.Timer.WaitFor(1200, function()
            Osi.SetOnStage(Adam3b, 0)
            Osi.SetOnStage(Liam3b, 0)
            Osi.SetOnStage(Mike3b, 0)
            Osi.SetFlag(Act3TrajectileBoss, Null, 0, 1)
            Log("Team Trajectile thrown in the cell")
            Osi.SetOnStage(Adam3j, 1)
            Osi.SetOnStage(Liam3j, 1)
            Osi.SetOnStage(Mike3j, 1)
            Osi.Close(PrisonDoor)
            Osi.Lock(PrisonDoor, "")
        end)
    end)
end

--Prison Break, first time the cell door gets opened.
local function PrisonBreak()
    if Osi.GetFlag(Act3TrajectileJail, Null) == 1 then
        return
    end
    ApplyStatus_SpeakOverhead(Liam3j, "MMM_TRAJECTILEJAILSPEAK2")
    Osi.SetFlag(Act3TrajectileJail, Null, 0, 1)
    Log("Cell door opened, Team Trajectile escape")
    Ext.Timer.WaitFor(500, function()
        Osi.CharacterMoveToPosition(Adam3j, -1256.0815429688, 5.4235373681877, 742.35620117188, "Sprint", "", 0)
        Osi.CharacterMoveToPosition(Liam3j, -1256.0815429688, 5.4235373681877, 742.35620117188, "Sprint", "", 0)
        Ext.Timer.WaitFor(2000, function()
            ApplyStatus_SpeakOverhead(Mike3j, "MMM_TRAJECTILEJAILSPEAK3")
            Osi.CharacterMoveToPosition(Mike3j, -1256.0815429688, 5.4235373681877, 742.35620117188, "Sprint", "", 0)
            Ext.Timer.WaitFor(4000, function()
                Osi.SetOnStage(Adam3j, 0)
                Osi.SetOnStage(Liam3j, 0)
                Osi.SetOnStage(Mike3j, 0)
            end)
        end)
    end)
end

-- Adam calls out from the cell until they're broken out.
local function TrajectileJailTaunt()
    if Osi.GetFlag(Act3TrajectileJail, Null) == 1 then
        return
    end
    ApplyStatus_SpeakOverhead(Adam3j, "MMM_TRAJECTILEJAILSPEAK")
end

-- The boss fight, then they get thrown in a cell you can break them out of.
CTY.TeamTrajectileBoss = TeamTrajectileBoss
CTY.TeamTrajectileLoss = TeamTrajectileLoss
CTY.TrajectileJailTaunt = TrajectileJailTaunt

function CTY.PrisonDoorOpened(item)
    if UUID(item) == UUID(PrisonDoor) then
        PrisonBreak()
    end
end

-- ==================================== Listeners ====================================

function CTY.OnTurnStarted(object)
    CTY.TeamTrajectileLoss(object) -- 1
end

local StatusHandlers = {
    MMM_DETECTION_THIEFTRIOBOSS = function(object) -- 1
        if Osi.IsTagged(object, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
            CTY.TeamTrajectileBoss()
        end
    end,
    MMM_DETECTION_THIEFTRIOJAIL = function(object) -- 1
        if Osi.IsTagged(object, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
            CTY.TrajectileJailTaunt()
        end
    end,
}

function CTY.OnStatusApplied(object, status, cause)
    local handler = StatusHandlers[status]
    if handler then
        handler(object, cause)
    end
end

function CTY.OnOpened(item)
    CTY.PrisonDoorOpened(item) -- 1
end

-- ==================================== Load ====================================

-- Everything to run when the level loads
function CTY.Load()
    if Osi.GetFlag(InitiateAct3B, Null) == 0 then
        Osi.SetFlag(InitiateAct3B, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonstersCitylands()
    end
    ModifyMonstersCity()
end

-- ==================================== Return ====================================

return CTY
