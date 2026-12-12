-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
-- local Patrols    = Ext.Require("MonsterJam/Common/Patrols.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("END")
local Null     = Data.Null
-- local Factions = Data.Factions
local Flags    = Data.Flags
-- local Tags     = Data.Tags
-- local DCs      = Data.DCs
local Text     = Data.Text

-- local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
-- local PreparedBoost = Helpers.PreparedBoost
-- local NeverAppeared = Helpers.NeverAppeared
-- local CountDead     = Helpers.CountDead
-- local AllDead       = Helpers.AllDead
-- local InList        = Helpers.InList
-- local Players       = Helpers.Players
-- local PlayersNear   = Helpers.PlayersNear
-- local DisplayName   = Helpers.DisplayName
-- local Print         = Helpers.Print
-- local Notify        = Helpers.Notify
local MessageBox    = Helpers.MessageBox
-- local TrioRunsOff   = Helpers.TrioRunsOff
-- local MoveTo        = Patrols.MoveTo
-- local MarchIn       = Patrols.MarchIn
-- local OnLevel       = Helpers.OnLevel("END_Main")
local EncounterOn   = Encounters.EncounterOn("END")
local Log           = Helpers.Logger("END")

local GetEventState, SetEventState = Helpers.EventState("BrainlandsEvents", Log)

local END = {}
local running = {}

-- ==================================== Stuff ====================================

local Trio = { E.Adam3c, E.Liam3c, E.Mike3c }

--On Load
local function InitiateMonstersBrainlands()
    if EncounterOn(2) and Osi.GetFlag(Flags.Act3TrajectileJail, Null) == 1 then
        Log("Team Trajectile were freed, putting them out")
        for _, trio in ipairs(Trio) do
            Osi.SetOnStage(trio, 1)
        end
        if Osi.IsDead(E.TrioDemonKill) == 0 then
            Osi.Die(E.TrioDemonKill, 0, E.Liam3c, 0, 1, 500)
        end
        -- Only the ones who haven't joined yet get dialog.
        for _, trio in ipairs(Trio) do
            if not GetEventState(trio) then
                Osi.SetHasDialog(trio, 1)
            end
        end
    else
        for _, trio in ipairs(Trio) do
            Osi.SetOnStage(trio, 0)
        end
    end
end

-- ==================================== 2. Team Trajectile event #7 ====================================
-- They turn up to help, talk to them and they join you.

function END.TrioArrives(object)
    if running.TrioArrived then
        return
    end
    running.TrioArrived = true
    Log("Team Trajectile turn up to help")
    Osi.RemoveStatus(E.Liam3c, "MMM_DETECTION_THIEFTRIOEND_AURA")
    MessageBox(object, Text.TrajectileArrives)
end

function END.TrioJoins(target, player)
    local uuid = UUID(target)
    for _, trio in ipairs(Trio) do
        if uuid == trio and not GetEventState(trio) then
            Osi.AddPartyFollower(trio, player)
            Osi.SetHasDialog(trio, 0)
            SetEventState(trio, true)
            Log("%n joined the party", trio)
        end
    end
end

-- ==================================== Listeners ====================================

---@type table<string, fun(object: string, cause: string)>
local StatusHandlers = {
    MMM_DETECTION_THIEFTRIOEND = function(object) -- 2
        if Osi.IsPlayer(object) == 1 then
            END.TrioArrives(object)
        end
    end,
}

function END.OnStatusApplied(object, status, cause)
    local handler = StatusHandlers[status]
    if handler then
        handler(object, cause)
    end
end

function END.OnDialogStartRequested(target, player)
    END.TrioJoins(target, player) -- 2
end

-- ==================================== Load ====================================

function END.Load()
    InitiateMonstersBrainlands()
end

-- Added: runs when an MCM setting's saved, so ticking Team Trajectile back on mid-level brings them out straight away.
END.OnSettingSaved = InitiateMonstersBrainlands

-- ==================================== Return ====================================

return END
