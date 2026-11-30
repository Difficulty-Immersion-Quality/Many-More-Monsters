-- ==================================== Helpers ====================================

local Null = "NULL_00000000-0000-0000-0000-000000000000"
local Adam3c = "MMM_THIEFTRIO3C_87dcbb53-0485-4790-855f-5a769f96e747"
local Liam3c = "MMM_THIEFTRIO3C_68f5754e-5b91-4e46-882b-fad46244a787"
local Mike3c = "MMM_THIEFTRIO3C_fdbdbf7b-1d48-4174-a6c0-3fc2101744f8"
local TrioDemonKill = "S_END_PatrolGhoul_1f29a90a-af31-47c8-8216-e45d401a6628"

--Factions
local FAbsoluteUndead = "60749034-59cb-4551-b5ea-07d1edd617a9"
local FOrpheusGish = "ACT2B_INT_Orpheus_ad62a159-c6fb-43ae-a682-63c139905874"
local FNeutral = "cfb709b3-220f-9682-bcfb-6f0d8837462e"
local FPlayer = "Hero_Player1_6545a015-1b3d-66a4-6a0e-6ec62065cdb7"
local FEvil = "Evil_NPC_64321d50-d516-b1b2-cfac-2eb773de1ff6"

--Flags
local Act3TrajectileJail = "MMM_Act3_TrajectileJail_75220041-b369-468a-a488-7fc3919dd231"

local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")
local ApplyStatus_SpeakOverhead = Helpers.SpeakOverhead
local UUID = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead = Helpers.CountDead
local AllDead = Helpers.AllDead
local InList = Helpers.InList
local Log = Helpers.Logger("END")

local END = {}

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
    if Osi.GetFlag(Act3TrajectileJail, Null) == 1 then
        Log("Team Trajectile were freed, putting them out")
        Osi.SetOnStage(Adam3c, 1)
        Osi.SetOnStage(Mike3c, 1)
        Osi.SetOnStage(Liam3c, 1)
        Osi.Die(TrioDemonKill, 0, Liam3c, 0, 1, 500)
        -- Only the ones who haven't joined yet get dialog.
        for _, trio in ipairs({ Adam3c, Liam3c, Mike3c }) do
            if not HasJoined(trio) then
                Osi.SetHasDialog(trio, 1)
            end
        end
    else
        Osi.SetOnStage(Adam3c, 0)
        Osi.SetOnStage(Mike3c, 0)
        Osi.SetOnStage(Liam3c, 0)
    end
end

-- ==================================== 2. Team Trajectile event #6 ====================================
-- They turn up to help, talk to them and they join you.

function END.TrioArrives(object)
    Log("Team Trajectile turn up to help")
    Osi.RemoveStatus(Liam3c, "MMM_DETECTION_THIEFTRIOEND_AURA")
    Osi.OpenMessageBox(object, Osi.ResolveTranslatedString("hdeb59186gf202g4468gac92gf1542bae1d28"))
end

function END.TrioJoins(target, player)
    for _, trio in ipairs({ Adam3c, Liam3c, Mike3c }) do
        if UUID(target) == UUID(trio) and not HasJoined(trio) then
            Osi.AddPartyFollower(trio, player)
            Osi.SetHasDialog(trio, 0)
            SetJoined(trio)
            Log("%s joined the party", trio)
        end
    end
end

-- ==================================== Listeners ====================================

local StatusHandlers = {
    MMM_DETECTION_THIEFTRIOEND = function(object) -- 2
        if Osi.IsTagged(object, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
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

-- Everything to run when the level loads
function END.Load()
    InitiateMonstersBrainlands()
end

-- ==================================== Return ====================================

return END
