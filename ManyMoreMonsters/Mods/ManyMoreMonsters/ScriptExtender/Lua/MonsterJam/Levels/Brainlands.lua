-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("END")
local Null     = Data.Null
local Factions = Data.Factions
local Flags    = Data.Flags
local Tags     = Data.Tags
local DCs      = Data.DCs

local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead     = Helpers.CountDead
local AllDead       = Helpers.AllDead
local InList        = Helpers.InList
local DisplayName   = Helpers.DisplayName
local Print         = Helpers.Print
local OnLevel       = Helpers.OnLevel("END_Main")
local Log           = Helpers.Logger("END")

local END = {}
local running = {}

-- ==================================== Event state ====================================

Ext.Vars.RegisterModVariable(ModuleUUID, "BrainlandsEvents", { Server = true, Client = false, SyncToClient = false, Persistent = true })

local function HasJoined(character)
    local saved = Ext.Vars.GetModVariables(ModuleUUID).BrainlandsEvents
    return saved and saved[UUID(character)]
end

local function SetJoined(character)
    local vars = Ext.Vars.GetModVariables(ModuleUUID)
    local saved = vars.BrainlandsEvents or {}
    saved[UUID(character)] = true
    vars.BrainlandsEvents = saved
end

-- ==================================== Stuff ====================================

--On Load
local function InitiateMonstersBrainlands()
    if Osi.GetFlag(Flags.Act3TrajectileJail, Null) == 1 then
        Log("Team Trajectile were freed, putting them out")
        Osi.SetOnStage(E.Adam3c, 1)
        Osi.SetOnStage(E.Mike3c, 1)
        Osi.SetOnStage(E.Liam3c, 1)
        Osi.Die(E.TrioDemonKill, 0, E.Liam3c, 0, 1, 500)
        -- Only the ones who haven't joined yet get dialog.
        for _, trio in ipairs({ E.Adam3c, E.Liam3c, E.Mike3c }) do
            if not HasJoined(trio) then
                Osi.SetHasDialog(trio, 1)
            end
        end
    else
        Osi.SetOnStage(E.Adam3c, 0)
        Osi.SetOnStage(E.Mike3c, 0)
        Osi.SetOnStage(E.Liam3c, 0)
    end
end

-- ==================================== 2. Team Trajectile event #6 ====================================
-- They turn up to help, talk to them and they join you.

function END.TrioArrives(object)
    if running.TrioArrived then
        return
    end
    running.TrioArrived = true
    Log("Team Trajectile turn up to help")
    Osi.RemoveStatus(E.Liam3c, "MMM_DETECTION_THIEFTRIOEND_AURA")
    Osi.OpenMessageBox(object, Osi.ResolveTranslatedString("hdeb59186gf202g4468gac92gf1542bae1d28"))
end

function END.TrioJoins(target, player)
    for _, trio in ipairs({ E.Adam3c, E.Liam3c, E.Mike3c }) do
        if UUID(target) == UUID(trio) and not HasJoined(trio) then
            Osi.AddPartyFollower(trio, player)
            Osi.SetHasDialog(trio, 0)
            SetJoined(trio)
            Log("%n joined the party", trio)
        end
    end
end

-- ==================================== Listeners ====================================

local StatusHandlers = {
    MMM_DETECTION_THIEFTRIOEND = function(object) -- 2
        if Osi.IsTagged(object, Tags.Player) == 1 then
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

-- ==================================== Return ====================================

return END
