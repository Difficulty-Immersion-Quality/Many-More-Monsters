-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("CTY")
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
local TrioRunsOff   = Helpers.TrioRunsOff
local OnLevel       = Helpers.OnLevel("CTY_Main_A")
local EncounterOn   = Encounters.EncounterOn("CTY")
local Log           = Helpers.Logger("CTY")

local CTY = {}
local running = {}

-- ==================================== Stuff ====================================

--On Load
local function InitiateMonstersCitylands()
end

local function ModifyMonstersCity()
    if EncounterOn(1) and
        Osi.GetFlag(Flags.Act3Adam, Null) == 1 and
        Osi.GetFlag(Flags.Act3Mike, Null) == 1 and
        Osi.GetFlag(Flags.Act3Liam, Null) == 1 and
        Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 0 then
        Osi.SetOnStage(E.Adam3b, 1)
        Osi.SetOnStage(E.Mike3b, 1)
        Osi.SetOnStage(E.Liam3b, 1)
    else
        Osi.SetOnStage(E.Adam3b, 0)
        Osi.SetOnStage(E.Mike3b, 0)
        Osi.SetOnStage(E.Liam3b, 0)
    end
    if EncounterOn(1) and
        Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 1 and
        Osi.GetFlag(Flags.Act3TrajectileJail, Null) == 0 then
        Osi.SetOnStage(E.Adam3j, 1)
        Osi.SetOnStage(E.Mike3j, 1)
        Osi.SetOnStage(E.Liam3j, 1)
    else
        Osi.SetOnStage(E.Adam3j, 0)
        Osi.SetOnStage(E.Mike3j, 0)
        Osi.SetOnStage(E.Liam3j, 0)
    end
end

-- ==================================== 1. Team Trajectile events #5 and #6 ====================================

-- Team Trajectile Boss intro, once per session so it doesn't replay for every party member walking in.
local function TeamTrajectileBoss()
    if running.BossIntro then
        return
    end
    running.BossIntro = true
    Log("Team Trajectile boss intro")
    SpeakOverhead(E.Mike3b, "MMM_TRAJECTILEBOSSSPEAK")
    Ext.Timer.WaitFor(1500, function()
        SpeakOverhead(E.Liam3b, "MMM_TRAJECTILEBOSSSPEAK2")
        Ext.Timer.WaitFor(1000, function()
            Osi.ApplyStatus(E.Adam3b, "MMM_TEAMTRAJECTILEBLASTOFF", -1, 1, "")
            Osi.ApplyStatus(E.Liam3b, "MMM_TEAMTRAJECTILEBLASTOFF", -1, 1, "")
            Osi.ApplyStatus(E.Mike3b, "MMM_TEAMTRAJECTILEBLASTOFF", -1, 1, "")
        end)
    end)
end

-- The trio bail once any of them starts a turn under 50 HP.
local function TeamTrajectileLoss(character)
    if running.Leaving or Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 1 then
        return
    end
    if UUID(character) ~= UUID(E.Adam3b) and UUID(character) ~= UUID(E.Liam3b) and UUID(character) ~= UUID(E.Mike3b) then
        return
    end
    if Osi.GetHitpoints(character) > 50 then
        return
    end
    running.Leaving = true
    Log("%n under 50 HP, Team Trajectile bail", character)
    SpeakOverhead(E.Mike3b, "MMM_TRAJECTILEBOSSSPEAK3")
    Ext.Timer.WaitFor(3200, function()
        Osi.UseSpellAtPosition(E.Adam3b, "MMM_Shout_MassDimensionDoor", -1.0690089464188, 24.9501953125, 777.80303955078, 1)
        Osi.UseSpellAtPosition(E.Liam3b, "MMM_Shout_MassDimensionDoor", -1.0690089464188, 24.9501953125, 777.80303955078, 1)
        Osi.UseSpellAtPosition(E.Mike3b, "MMM_Shout_MassDimensionDoor", -1.0690089464188, 24.9501953125, 777.80303955078, 1)
        Ext.Timer.WaitFor(1200, function()
            Osi.SetOnStage(E.Adam3b, 0)
            Osi.SetOnStage(E.Liam3b, 0)
            Osi.SetOnStage(E.Mike3b, 0)
            Osi.SetFlag(Flags.Act3TrajectileBoss, Null, 0, 1)
            Log("Team Trajectile thrown in the cell")
            Osi.SetOnStage(E.Adam3j, 1)
            Osi.SetOnStage(E.Liam3j, 1)
            Osi.SetOnStage(E.Mike3j, 1)
            Osi.Close(E.PrisonDoor)
            Osi.Lock(E.PrisonDoor, "")
        end)
    end)
end

--Prison Break, first time the cell door gets opened.
local function PrisonBreak()
    if not EncounterOn(1) or Osi.GetFlag(Flags.Act3TrajectileJail, Null) == 1 then
        return
    end
    SpeakOverhead(E.Liam3j, "MMM_TRAJECTILEJAILSPEAK2")
    Osi.SetFlag(Flags.Act3TrajectileJail, Null, 0, 1)
    Log("Cell door opened, Team Trajectile escape")
    Ext.Timer.WaitFor(500, function()
        Osi.CharacterMoveToPosition(E.Adam3j, -1256.0815429688, 5.4235373681877, 742.35620117188, "Sprint", "", 0)
        Osi.CharacterMoveToPosition(E.Liam3j, -1256.0815429688, 5.4235373681877, 742.35620117188, "Sprint", "", 0)
        Ext.Timer.WaitFor(2000, function()
            SpeakOverhead(E.Mike3j, "MMM_TRAJECTILEJAILSPEAK3")
            Osi.CharacterMoveToPosition(E.Mike3j, -1256.0815429688, 5.4235373681877, 742.35620117188, "Sprint", "", 0)
            Ext.Timer.WaitFor(4000, function()
                Osi.SetOnStage(E.Adam3j, 0)
                Osi.SetOnStage(E.Liam3j, 0)
                Osi.SetOnStage(E.Mike3j, 0)
            end)
        end)
    end)
end

-- Adam calls out from the cell until they're broken out.
local function TrajectileJailTaunt()
    if Osi.GetFlag(Flags.Act3TrajectileJail, Null) == 1 then
        return
    end
    SpeakOverhead(E.Adam3j, "MMM_TRAJECTILEJAILSPEAK")
end

-- The boss fight, then they get thrown in a cell you can break them out of.
CTY.TeamTrajectileBoss = TeamTrajectileBoss
CTY.TeamTrajectileLoss = TeamTrajectileLoss
CTY.TrajectileJailTaunt = TrajectileJailTaunt

function CTY.PrisonDoorOpened(item)
    if UUID(item) == UUID(E.PrisonDoor) then
        PrisonBreak()
    end
end

-- ==================================== Listeners ====================================

function CTY.OnTurnStarted(object)
    CTY.TeamTrajectileLoss(object) -- 1
end

local StatusHandlers = {
    MMM_DETECTION_THIEFTRIOBOSS = function(object) -- 1
        if Osi.IsTagged(object, Tags.Player) == 1 then
            CTY.TeamTrajectileBoss()
        end
    end,
    MMM_DETECTION_THIEFTRIOJAIL = function(object) -- 1
        if Osi.IsTagged(object, Tags.Player) == 1 then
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

function CTY.Load()
    if Osi.GetFlag(Flags.InitiateAct3B, Null) == 0 then
        Osi.SetFlag(Flags.InitiateAct3B, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonstersCitylands()
    end
    ModifyMonstersCity()
end

-- ==================================== Return ====================================

return CTY
