-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
-- local Patrols    = Ext.Require("MonsterJam/Common/Patrols.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("BGO")
local Null     = Data.Null
-- local Factions = Data.Factions
local Flags    = Data.Flags
-- local Tags     = Data.Tags
local DCs      = Data.DCs
local Text     = Data.Text

local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
-- local CountDead     = Helpers.CountDead
-- local AllDead       = Helpers.AllDead
-- local InList        = Helpers.InList
-- local Players       = Helpers.Players
local PlayersNear   = Helpers.PlayersNear
-- local DisplayName   = Helpers.DisplayName
-- local Print         = Helpers.Print
local Notify        = Helpers.Notify
-- local MessageBox    = Helpers.MessageBox
local TrioRunsOff   = Helpers.TrioRunsOff
local TrioResume    = Helpers.TrioResume
-- local MoveTo        = Patrols.MoveTo
-- local MarchIn       = Patrols.MarchIn
-- local OnLevel       = Helpers.OnLevel("BGO_Main_A")
local EncounterOn   = Encounters.EncounterOn("BGO")
local Log           = Helpers.Logger("BGO")

local BGO = {}
local running = {}

-- ==================================== Stuff ====================================

local HiddenAtStart = {
    E.HillGiant,                                                            -- 2. Hill giant and the chicken
    E.SeaCreature101, E.SeaCreature102, E.SeaCreature103, E.SeaCreature104, -- 3. Sea creatures on the beach
    E.SeaCreature201, E.SeaCreature202, E.SeaCreature203, E.SeaCreature204, -- 4. Sea creatures at the wreck
}

local SeaCreatures

--On Load
local function InitiateMonstersRivingtonlands()
    -- 3 and 4. Sea creatures on the beach and at the wreck
    for _, ambush in ipairs(SeaCreatures) do
        if Osi.GetFlag(ambush.flag, Null) == 0 then
            Osi.ApplyStatus(ambush.hideout, ambush.aura, -1, 1, ambush.hideout)
        end
    end
    for _, character in ipairs(HiddenAtStart) do
        Osi.SetOnStage(character, 0)
    end
end

-- They get knocked down, get back up and run for it
local Trio = {
    { thief = E.Adam3, flag = Flags.Act3Adam, name = "Adam", bark = "MMM_ADAMRUNAWAY1" },
    { thief = E.Liam3, flag = Flags.Act3Liam, name = "Liam", bark = "MMM_LIAMRUNAWAY1" },
    { thief = E.Mike3, flag = Flags.Act3Mike, name = "Mike", bark = "MMM_MIKERUNAWAY1" },
}

-- Changed: each one now goes by their own flag. Before, one of them running off hid all three on the next load,
-- with the other two's flags never set, so the next act's trio never showed up. One whose flag's set gets left
-- alone: they've either gone already, or a save cut their run-off short and ResumeInterruptedEvents finishes it.
local function ModifyMonstersRivington()
    local trioOut = EncounterOn(1) and
        Osi.GetFlag(Flags.Act2Adam, Null) == 1 and
        Osi.GetFlag(Flags.Act2Mike, Null) == 1 and
        Osi.GetFlag(Flags.Act2Liam, Null) == 1
    for _, member in ipairs(Trio) do
        if not trioOut then
            Osi.SetOnStage(member.thief, 0)
        elseif Osi.GetFlag(member.flag, Null) == 0 then
            Osi.SetOnStage(member.thief, 1)
        end
    end
end

-- ==================================== 1. Team Trajectile event #4 ====================================

function BGO.TrajectileFight(object)
    if UUID(object) == E.Adam3 then
        Log("Team Trajectile fight started")
        SpeakOverhead(E.Adam3, "MMM_ADAMCOMBAT")
    end
end

-- Trio's up top now, ModifyMonstersRivington needs it.
local TrioEscape = { 66.855728149414, 54.294921875, -138.26065063477 }

function BGO.TrajectileDied(character)
    TrioRunsOff(character, Trio, TrioEscape, Log)
end

-- ==================================== 2. Hill giant and the chicken ====================================

local function HillGiantAttack()
    if not EncounterOn(2) or Osi.GetFlag(Flags.Act3HillGiant, Null) == 1 then
        return
    end
    Osi.SetFlag(Flags.Act3HillGiant, Null, 0, 1)
    Log("Dead chicken looted, hill giant attacks")
    Osi.SetOnStage(E.HillGiant, 1)
    Osi.UseSpellAtPosition(E.HillGiant, "Projectile_Jump", 104.91307067871, 55.8115234375, -54.232204437256, 1)
    Ext.Timer.WaitFor(1500, function()
        SpeakOverhead(E.HillGiant, "MMM_HILLGIANTSPEAK")
    end)
end

function BGO.ChickenLooted(lootedCharacter)
    if UUID(lootedCharacter) == E.RivingtonDeadChicken then
        HillGiantAttack()
    end
end

-- ==================================== 3 and 4. Sea creatures on the beach and at the wreck ====================================

-- 3 and 4. Each lot hides under something with a detection aura, then jumps out to their spots
SeaCreatures = {
    {
        encounter = 3,
        flag      = Flags.Act3SeaCreatures1,
        hideout   = E.SeaCreatureMound,
        aura      = "MMM_DETECTION_SAHUAGIN1_AURA",
        roll      = "SeaCreature1Roll",
        where     = "on the beach",
        creatures = { E.SeaCreature101, E.SeaCreature102, E.SeaCreature103, E.SeaCreature104 },
        jumps     = {
            { 65.64143371582, 0.8603515625, 92.970504760742 },
            { 69.11190032959, 1.2705078125, 91.941635131836 },
            { 71.75, 0.369140625, 96.75 },
            { 69.18742, 0.3857422, 95.10631 },
        },
        splash    = { 70.75, 0.052566528320312, 99.75 },
    },
    {
        encounter = 4,
        flag      = Flags.Act3SeaCreatures2,
        hideout   = E.SeaCreatureChest,
        aura      = "MMM_DETECTION_SAHUAGIN2_AURA",
        roll      = "SeaCreature2Roll",
        where     = "at the wreck",
        creatures = { E.SeaCreature201, E.SeaCreature202, E.SeaCreature203, E.SeaCreature204 },
        jumps     = {
            { -91.25, -0.30078125, 102.25 },
            { -86.25, -0.115234375, 97.25 },
            { -90.487930297852, 2.4921875, 107.23223114014 },
            { -94.87745, 2.40625, 105.5744 },
        },
        splash    = { -80.329879760742, -2.1445188522339, 107.9024810791 },
    },
}

local function SeaCreaturesJump(ambush)
    if not EncounterOn(ambush.encounter) or not NeverAppeared(ambush.creatures[1]) then
        return
    end
    Log("Sea creatures %s jump out", ambush.where)
    for _, creature in ipairs(ambush.creatures) do
        Osi.SetOnStage(creature, 1)
    end
    for i, creature in ipairs(ambush.creatures) do
        local spot = ambush.jumps[i]
        Osi.UseSpellAtPosition(creature, "Projectile_Jump", spot[1], spot[2], spot[3], 1)
    end
    Ext.Timer.WaitFor(700, function()
        local splash = ambush.splash
        Osi.PlayEffectAtPosition("7e3869fb-18e6-bf38-378e-eb8807ed1641", splash[1], splash[2], splash[3], 20)
        Ext.Timer.WaitFor(1000, function()
            Osi.Die(ambush.hideout, 0, ambush.hideout, 0, 1, 500)
        end)
    end)
end

-- First time: switch the aura off, anyone close gets a roll to spot them, then they jump out 3s later.
-- Anyone else walking in during those 3s doesn't set them off early
local function SeaCreatureAmbush(ambush)
    local first = ambush.creatures[1]
    if not EncounterOn(ambush.encounter) or running[ambush] or not NeverAppeared(first) then
        return
    end
    running[ambush] = true
    if Osi.GetFlag(ambush.flag, Null) == 1 then
        -- Already triggered before a save, straight to the jump
        SeaCreaturesJump(ambush)
        return
    end
    Osi.SetFlag(ambush.flag, Null, 0, 1)
    Log("Sea creatures %s triggered", ambush.where)
    Osi.RemoveStatus(ambush.hideout, ambush.aura)
    for _, player in ipairs(PlayersNear(first, 30)) do
        Log("%n rolls Perception for the sea creatures %s", player, ambush.where)
        Osi.RequestPassiveRoll(player, first, "", "Perception", DCs.Act3Challenging, 0, ambush.roll)
    end
    Ext.Timer.WaitFor(3000, function()
        SeaCreaturesJump(ambush)
    end)
end

BGO.SeaCreatureAmbush1 = function() SeaCreatureAmbush(SeaCreatures[1]) end
BGO.SeaCreatureAmbush2 = function() SeaCreatureAmbush(SeaCreatures[2]) end

function BGO.SeaCreatureRollResult(roller, resultType)
    Log("Sea creature roll by %n: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        Notify(roller, Text.SeaCreature)
        PreparedBoost(12)
    end
end

-- ==================================== 6. BODE ====================================

-- Read the book and something comes out of it
function BGO.BodeClosed(item, character)
    if UUID(item) == E.BODE and EncounterOn(6) then
        Log("BODE read by %n", character)
        for _, player in ipairs(PlayersNear(character, 10)) do
            Osi.RequestPassiveRoll(player, Null, "", "Arcana", DCs.Act3Challenging, 0, "BODERoll")
        end
        Osi.Die(E.BODE, 0, E.BODE, 0, 1, 500)
        Ext.Timer.WaitFor(3000, function()
            local RaunchySuc = Osi.CreateAtObject(E.SuccubusRoot, character, 0, 1, "", 0) --[[@as GUIDSTRING]]
            Osi.SetCombatGroupID(RaunchySuc, "1ae7a736-97c6-4cac-a8b8-d3636c35555a")
            local RandyInc = Osi.CreateAtObject(E.IncubusRoot, character, 0, 1, "", 0) --[[@as GUIDSTRING]]
            Osi.SetCombatGroupID(RandyInc, "1ae7a736-97c6-4cac-a8b8-d3636c35555a")
            Log("BODE demons are out: %n, %n", RaunchySuc, RandyInc)
        end)
    end
end

function BGO.BodeRollResult(roller, resultType)
    Log("BODE roll by %n: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        Notify(roller, Text.Bode)
        PreparedBoost(12)
    end
end

-- ==================================== 7. Githyanki patrol ====================================

function BGO.PatrolSeen(character, targetcharacter)
    if UUID(character) == E.RivingtonPatrol1 and Osi.IsPlayer(targetcharacter) == 1 then
        Log("Githyanki patrol spotted %n", targetcharacter)
        SpeakOverhead(E.RivingtonPatrol1, "MMM_RIVINGTONPATROLSPEAK")
    end
end

-- ==================================== Events ====================================

-- Failsafes for events getting interrupted by saving/loading.
local function ResumeInterruptedEvents()
    for _, ambush in ipairs(SeaCreatures) do
        if Osi.GetFlag(ambush.flag, Null) == 1 then
            SeaCreatureAmbush(ambush)
        end
    end
    -- Added: Team Trajectile, one got saved halfway through running off.
    TrioResume(Trio, TrioEscape, Log)
end

-- ==================================== Listeners ====================================

--[[
function BGO.OnEnteredCombat(object, combat)
    BGO.TrajectileFight(object) -- 1
end]]
function BGO.OnEnteredCombat(object)
    BGO.TrajectileFight(object) -- 1
end

function BGO.OnDied(character)
    BGO.TrajectileDied(character) -- 1
end

function BGO.OnSaw(character, targetcharacter)
    BGO.PatrolSeen(character, targetcharacter) -- 7
end

---@type table<string, fun(object: string, cause: string)>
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

--[[
function BGO.OnRollResult(eventName, roller, rollsubject, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end]]
function BGO.OnRollResult(eventName, roller, _, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end

--[[
function BGO.OnCharacterLootedCharacter(player, lootedCharacter)
    BGO.ChickenLooted(lootedCharacter) -- 2
end]]
function BGO.OnCharacterLootedCharacter(_, lootedCharacter)
    BGO.ChickenLooted(lootedCharacter) -- 2
end

function BGO.OnGameBookInterfaceClosed(item, character)
    BGO.BodeClosed(item, character) -- 6
end

-- ==================================== Load ====================================

function BGO.Load()
    if Osi.GetFlag(Flags.InitiateAct3, Null) == 0 then
        Osi.SetFlag(Flags.InitiateAct3, Null, 0, 1)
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

-- Added: runs when an MCM setting's saved, so ticking Team Trajectile back on mid-level brings them out straight away.
BGO.OnSettingSaved = ModifyMonstersRivington

-- ==================================== Return ====================================

return BGO
