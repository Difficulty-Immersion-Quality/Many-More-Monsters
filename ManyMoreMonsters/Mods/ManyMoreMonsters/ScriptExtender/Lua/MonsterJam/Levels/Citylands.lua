-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
-- local Patrols    = Ext.Require("MonsterJam/Common/Patrols.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("CTY")
local Null     = Data.Null
-- local Factions = Data.Factions
local Flags    = Data.Flags
-- local Tags     = Data.Tags
-- local DCs      = Data.DCs
-- local Text     = Data.Text

local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
-- local PreparedBoost = Helpers.PreparedBoost
-- local NeverAppeared = Helpers.NeverAppeared
-- local CountDead     = Helpers.CountDead
-- local AllDead       = Helpers.AllDead
local InList        = Helpers.InList
-- local Players       = Helpers.Players
-- local PlayersNear   = Helpers.PlayersNear
-- local DisplayName   = Helpers.DisplayName
-- local Print         = Helpers.Print
-- local Notify        = Helpers.Notify
-- local NotifyAll     = Helpers.NotifyAll
-- local Notification  = Helpers.Notification
-- local MessageBox    = Helpers.MessageBox
-- local TrioRunsOff   = Helpers.TrioRunsOff
-- local MoveTo        = Patrols.MoveTo
-- local MarchIn       = Patrols.MarchIn
-- local OnLevel       = Helpers.OnLevel("CTY_Main_A")
local EncounterOn   = Encounters.EncounterOn("CTY")
local Log           = Helpers.Logger("CTY")

local GetEventState, SetEventState = Helpers.EventState("CitylandsEvents", Log)

local CTY = {}
local running = {}

-- ==================================== Stuff ====================================

local BossTrio = { E.Adam3b, E.Liam3b, E.Mike3b }
local JailTrio = { E.Adam3j, E.Liam3j, E.Mike3j }
local CellSpot = { -1.0690089464188, 24.9501953125, 777.80303955078 }
local TrioPoof = "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2"
local JailExit = { -1256.0815429688, 5.4235373681877, 742.35620117188 }

--On Load
-- local function InitiateMonstersCitylands()
    -- X
-- end

local function ModifyMonstersCity()
    -- Boss trio are out once all three ran off in Rivington, until the boss fight's done
    local bossOut = EncounterOn(1) and
        Osi.GetFlag(Flags.Act3Adam, Null) == 1 and
        Osi.GetFlag(Flags.Act3Mike, Null) == 1 and
        Osi.GetFlag(Flags.Act3Liam, Null) == 1 and
        Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 0
    -- Jail trio are in the cell after the boss fight, until you break them out
    local jailOut = EncounterOn(1) and
        Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 1 and
        Osi.GetFlag(Flags.Act3TrajectileJail, Null) == 0
    for _, trio in ipairs(BossTrio) do
        Osi.SetOnStage(trio, bossOut and 1 or 0)
    end
    for _, trio in ipairs(JailTrio) do
        Osi.SetOnStage(trio, jailOut and 1 or 0)
    end
end

-- ==================================== 1. Team Trajectile events #5 and #6 ====================================

-- Team Trajectile Boss intro, once per save so it doesn't replay for every party member walking in or after a load.
local function TeamTrajectileBoss()
    if GetEventState("BossIntro") then
        return
    end
    SetEventState("BossIntro", true)
    Log("Team Trajectile boss intro")
    SpeakOverhead(E.Mike3b, "MMM_TRAJECTILEBOSSSPEAK")
    Ext.Timer.WaitFor(1500, function()
        SpeakOverhead(E.Liam3b, "MMM_TRAJECTILEBOSSSPEAK2")
        Ext.Timer.WaitFor(1000, function()
            for _, trio in ipairs(BossTrio) do
                Osi.ApplyStatus(trio, "MMM_TEAMTRAJECTILEBLASTOFF", -1, 1, "")
            end
        end)
    end)
end

-- Hidden and swapped for the cell trio
local function ThrownInCell()
    if not GetEventState("BossLeaving") then
        return
    end
    SetEventState("BossLeaving", nil)
    for _, trio in ipairs(BossTrio) do
        Osi.SetOnStage(trio, 0)
    end
    Osi.SetFlag(Flags.Act3TrajectileBoss, Null, 0, 1)
    Log("Team Trajectile thrown in the cell")
    for _, trio in ipairs(JailTrio) do
        Osi.SetOnStage(trio, 1)
    end
    Osi.Close(E.PrisonDoor)
    Osi.Lock(E.PrisonDoor, "")
end

-- Wiggles calls the retreat and casts it
local function TeamTrajectileEscape()
    SpeakOverhead(E.Mike3b, "MMM_TRAJECTILEBOSSSPEAK3")
    Ext.Timer.WaitFor(3200, function()
        Osi.UseSpellAtPosition(E.Mike3b, "MMM_Shout_MassDimensionDoor", CellSpot[1], CellSpot[2], CellSpot[3], 1)
        -- Failsafe if the cast never goes off
        Ext.Timer.WaitFor(10000, ThrownInCell)
    end)
end

-- Time to poof outta here
function CTY.TeamTrajectileCasted(caster, spell)
    if spell ~= "MMM_Shout_MassDimensionDoor" or UUID(caster) ~= E.Mike3b or not GetEventState("BossLeaving") then
        return
    end
    Log("Team Trajectile door cast, poofing out")
    for _, trio in ipairs(BossTrio) do
        if trio ~= E.Mike3b then
            Osi.PlayEffect(trio, TrioPoof, "", 1)
        end
    end
    Ext.Timer.WaitFor(500, ThrownInCell)
end

-- Revive and exit combat
local function TeamTrajectileBail(character)
    SetEventState("BossLeaving", true)
    Log("%n under 50 HP or killed, Team Trajectile bail", character)
    for _, trio in ipairs(BossTrio) do
        if Osi.IsDead(trio) == 1 then
            Osi.Resurrect(trio, "", 0)
        end
        Osi.SetCanFight(trio, 0)
        Osi.AddBoosts(trio, "Invulnerable", "", trio)
    end
end

-- Dip if under 50% HP
local function TeamTrajectileTurn(character)
    if not InList(BossTrio, character) or Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 1 or GetEventState("BossLeaving") then
        return
    end
    if Osi.GetHitpoints(character) > 50 then
        return
    end
    TeamTrajectileBail(character)
    TeamTrajectileEscape()
end

-- Dip if dedge
local function TeamTrajectileDied(character)
    if not InList(BossTrio, character) or Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 1 or GetEventState("BossLeaving") then
        return
    end
    TeamTrajectileBail(character)
    TeamTrajectileEscape()
end

-- Prison Break, first time the cell door gets opened once they're in it.
local function PrisonBreak()
    if not EncounterOn(1) or Osi.GetFlag(Flags.Act3TrajectileBoss, Null) == 0 or Osi.GetFlag(Flags.Act3TrajectileJail, Null) == 1 then
        return
    end
    SpeakOverhead(E.Liam3j, "MMM_TRAJECTILEJAILSPEAK2")
    Osi.SetFlag(Flags.Act3TrajectileJail, Null, 0, 1)
    Log("Cell door opened, Team Trajectile escape")
    Ext.Timer.WaitFor(500, function()
        Osi.CharacterMoveToPosition(E.Adam3j, JailExit[1], JailExit[2], JailExit[3], "Sprint", "", 0)
        Osi.CharacterMoveToPosition(E.Liam3j, JailExit[1], JailExit[2], JailExit[3], "Sprint", "", 0)
        Ext.Timer.WaitFor(2000, function()
            SpeakOverhead(E.Mike3j, "MMM_TRAJECTILEJAILSPEAK3")
            Osi.CharacterMoveToPosition(E.Mike3j, JailExit[1], JailExit[2], JailExit[3], "Sprint", "", 0)
            Ext.Timer.WaitFor(4000, function()
                for _, trio in ipairs(JailTrio) do
                    Osi.SetOnStage(trio, 0)
                end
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
CTY.TeamTrajectileTurn = TeamTrajectileTurn
CTY.TeamTrajectileDied = TeamTrajectileDied
CTY.TrajectileJailTaunt = TrajectileJailTaunt

function CTY.PrisonDoorOpened(item)
    if UUID(item) == E.PrisonDoor then
        PrisonBreak()
    end
end

-- ==================================== Events ====================================

local function ResumeInterruptedEvents()
    -- Team Trajectile saved mid escape
    if GetEventState("BossLeaving") then
        ThrownInCell()
    end
end

-- ==================================== Listeners ====================================

function CTY.OnTurnStarted(object)
    CTY.TeamTrajectileTurn(object) -- 1
end

function CTY.OnDied(character)
    CTY.TeamTrajectileDied(character) -- 1
end

function CTY.OnCastedSpell(caster, spell)
    CTY.TeamTrajectileCasted(caster, spell) -- 1
end

---@type table<string, fun(object: string, cause: string)>
local StatusHandlers = {
    MMM_DETECTION_THIEFTRIOBOSS = function(object) -- 1
        if Osi.IsPlayer(object) == 1 then
            CTY.TeamTrajectileBoss()
        end
    end,
    MMM_DETECTION_THIEFTRIOJAIL = function(object) -- 1
        if Osi.IsPlayer(object) == 1 then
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

function CTY.OnDestroyedBy(item)
    -- Breaking the door counts as opening it
    CTY.PrisonDoorOpened(item) -- 1
end

-- ==================================== Load ====================================

function CTY.Load()
    if Osi.GetFlag(Flags.InitiateAct3B, Null) == 0 then
        Osi.SetFlag(Flags.InitiateAct3B, Null, 0, 1)
        Log("First visit, setting up")
        -- InitiateMonstersCitylands()
    end
    ModifyMonstersCity()
    -- Pick up anything a save cut off halfway
    ResumeInterruptedEvents()
end

-- MCM setting saved mid-level
CTY.OnSettingSaved = ModifyMonstersCity

-- ==================================== Return ====================================

return CTY
