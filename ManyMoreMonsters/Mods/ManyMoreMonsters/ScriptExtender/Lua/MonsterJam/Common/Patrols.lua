-- ==================================== Patrols ====================================
-- Patrols walk from point to point. If one gets stuck for 5 seconds, they skip that point and head for the next.
-- When a fight starts they stop patrolling, otherwise the engine just teleports they asses to their destination.
-- When they leave combat they just resume what they were doing without issue.
-- The point they're heading to gets saved and they'll continue from where they left off. 
-- The game itself tries to continue their movement and it's wonky AF (e.g. rubber banding/teleporitng/walking very fast), so it gets wiped on load.

local Helpers    = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")
local UUID       = Helpers.UUID
local Log        = Helpers.Logger("Patrols")

local WLD = Encounters.Level("WLD")
local BGO = Encounters.Level("BGO")

-- ==================================== Routes ====================================
-- Each point has one { x, y, z } per member, in the same order as members. They don't continue the patrol until everyone gets to their spot.
-- Speed options: "Stroll", "Walk", "Run" or "Sprint".

-- Template: single dude
-- {
--     members = { WLD.SomeCharacter },
--     speed = "Walk",                                      -- how they move between points, unless a point says otherwise
--     pause = 2000,                                        -- how long they wait at each point in ms, unless a point says otherwise
--     points = {
--         { 0.0, 0.0, 0.0 },                               -- uses the defaults above
--         { 0.0, 0.0, 0.0, speed = "Run" },                -- runs to this point
--         { 0.0, 0.0, 0.0, pause = 6000 },                 -- waits 6 seconds once here
--         { 0.0, 0.0, 0.0, speed = "Sprint", pause = 0 },  -- sprints here and moves straight on
--     },
-- },

-- Template: group
-- Same as above, but each point lists one position per member, in the same order as members.
-- {
--     members = { BGO.Member1, BGO.Member2 },
--     speed = "Walk",
--     pause = 4000,
--     points = {
--         -- Point A
--         {
--             { 0.0, 0.0, 0.0 }, -- where Member1 stands
--             { 0.0, 0.0, 0.0 }, -- where Member2 stands
--         },
--         -- Point B, they run here and wait 8 seconds
--         {
--             { 0.0, 0.0, 0.0 }, -- where Member1 stands
--             { 0.0, 0.0, 0.0 }, -- where Member2 stands
--             speed = "Run",
--             pause = 8000,
--         },
--     },
-- },

local patrolsByLevel = {
    -- Act 1
    WLD_Main_A = {
        -- Patrolling Minotaur
        {
            members = { WLD.AlphaM },
            speed = "Walk",
            pause = 2000,
            points = {
                { 169.73611450195, 53.6142578125, -183.00788879395 },
                { 156.88412475586, 52.0478515625, -190.68255615234 },
                { 142.38371276855, 48.875, -166.44003295898 },
                { 137.67384338379, 53.431640625, -153.70143127441 },
                { 139.3719329834, 53.9130859375, -138.57759094238 },
                { 151.2942199707, 54.095703125, -146.48077392578 },
                { 162.19300842285, 54.6708984375, -142.8729095459 },
                { 149.72705078125, 59.6328125, -139.61981201172 },
                { 162.19300842285, 54.6708984375, -142.8729095459 },
                { 158.76704406738, 53.5673828125, -157.32588195801 },
                { 163.97476196289, 49.5947265625, -179.0030670166 },
            },
        },
        -- Patrolling Zhent Dog
        {
            members = { WLD.ZhentDog },
            speed = "Walk",
            pause = 3000,
            points = {
                { 152.68583679199, 61.4921875, -95.309364318848 },
                { 152.83081054688, 60.166015625, -76.960983276367 },
            },
        },
        -- Patrolling Duergar
        {
            members = { WLD.DockDuergar },
            speed = "Walk",
            pause = 2000,
            points = {
                { -8.5683917999268, -0.0341796875, -242.24417114258, pause = 5000 },
                { -7.3731317520142, 0.0478515625, -240.70755004883 },
                { -14.048858642578, 0.609375, -233.88357543945 },
                { -18.138095855713, 0.5986328125, -237.73483276367, pause = 6000 },
                { -14.048858642578, 0.609375, -233.88357543945 },
                { -7.3731317520142, 0.0478515625, -240.70755004883 },
            },
        },
        -- Log bear patrol
        {
            members = { WLD.MamaBear },
            speed = "Walk",
            pause = 4000,
            points = {
                { -37.9689, 12.90234, 310.9056 },
                { -45.38582, 16.61328, 321.6407, speed = "Stroll" },
            },
        },
    },
    -- Act 3
    BGO_Main_A = {
        -- Githyanki Patrol
        {
            members = { BGO.RivingtonPatrol1, BGO.RivingtonPatrol2, BGO.RivingtonPatrol3, BGO.RivingtonPatrol4, BGO.RivingtonPatrol5 },
            speed = "Walk",
            pause = 4000,
            points = {
                -- B
                {
                    { 21.68291, 0.721924, 89.51641 },
                    { 21.52556, 0.7275391, 87.5419 },
                    { 19.52003, 0.7198653, 90.01559 },
                    { 18.81232, 0.7412109, 87.89097 },
                    { 20.32758, 0.7255859, 89.09835 },
                },
                -- A
                {
                    { -54.34603, 2.701172, 84.54216 },
                    { -54.15995, 3.185547, 82.58978 },
                    { -55.83921, 2.905273, 82.33079 },
                    { -56.37951, 2.425781, 84.3372 },
                    { -55.19349, 2.820313, 83.36315 },
                },
            },
        },
    },
}

-- Not patrols, but they walk around on scripts and also need cancelling on combat
local cancelOnCombatByLevel = {
    WLD_Main_A = {
        -- Random wanderers
        WLD.AmbushID1,
        WLD.AmbushID2,
        WLD.DSpider0,
        -- Duergar army march
        WLD.DArmyRanger,
        WLD.DArmyCleric1,
        WLD.DArmyNecro,
        WLD.DArmyFighter,
        WLD.DArmyCleric2,
    },
}

-- ==================================== Runner ====================================

local patrolTolerance = 2
local patrolStallTimeout = 5000
local patrolProgressMin = 0.5

local activePatrols      = {}
local activeCancels      = {}
local activeDestinations = {}

-- TODO: This blacklisting needs to be much more robust. Just check for Player?
local function CanPatrol(patrol)
    for _, character in ipairs(patrol.members) do
        if Osi.IsDead(character) ~= 0 or
            Osi.IsOnStage(character) == 0 or
            Osi.IsInCombat(character) ~= 0 or
            Osi.IsTagged(character, Data.Tags.SporeServant) ~= 0 then
            return false
        end
    end
    return true
end

-- Still on this level and nothing's stopping them
local function KeepPatrolling(patrol)
    return activePatrols[UUID(patrol.members[1])] == patrol and CanPatrol(patrol)
end

-- ==================================== Runner - Save Destinations
-- Save the point each patrol is heading for and update it as they reach their destinations, so they can resume what they were doing after loading.

Ext.Vars.RegisterModVariable(ModuleUUID, "PatrolNext", { Server = true, Client = false, SyncToClient = false, Persistent = true })

local function StoredPatrolDestination(patrol)
    local saved = Ext.Vars.GetModVariables(ModuleUUID).PatrolNext
    local index = saved and saved[UUID(patrol.members[1])]
    if not index or index > #patrol.points then
        return 1
    end
    return index
end

local function StorePatrolDestination(patrol, index)
    local vars = Ext.Vars.GetModVariables(ModuleUUID)
    local saved = vars.PatrolNext or {}
    saved[UUID(patrol.members[1])] = index
    vars.PatrolNext = saved
end

-- ==================================== Runner - Core

local function PatrolLocation(point, memberIndex)
    if type(point[1]) == "table" then
        return point[memberIndex]
    end
    return point
end

-- Check how far the whole patrol still has to go and if everyone's arrived
local function CheckPatrolProgress(patrol, point)
    local total = 0
    local arrived = true
    for i, character in ipairs(patrol.members) do
        local pos = PatrolLocation(point, i)
        local dist = Osi.GetDistanceToPosition(character, pos[1], pos[2], pos[3])
        if not dist then
            return nil, false
        end
        total = total + dist
        if dist >= patrolTolerance then
            arrived = false
        end
    end
    return total, arrived
end

local function PatrolDeezNuts(patrol, index)
    if not KeepPatrolling(patrol) then
        return
    end
    local point = patrol.points[index]
    activeDestinations[patrol] = index
    StorePatrolDestination(patrol, index)
    for i, character in ipairs(patrol.members) do
        local pos = PatrolLocation(point, i)
        Osi.CharacterMoveToPosition(character, pos[1], pos[2], pos[3], point.speed or patrol.speed, "", 0)
    end
    local stalled = 0
    local lastLeft = nil
    local function WaitForArrival()
        if activeDestinations[patrol] ~= index or not KeepPatrolling(patrol) then
            return
        end
        local left, arrived = CheckPatrolProgress(patrol, point)
        if left and lastLeft and lastLeft - left >= patrolProgressMin then
            stalled = 0
        else
            stalled = stalled + 1000 -- one more second without getting closer
        end
        lastLeft = left
        -- Arrived, or stuck
        if arrived or stalled >= patrolStallTimeout then
            if not arrived then
                Log("Patrol %n stuck, skipping point %s", patrol.members[1], index)
            end
            Ext.Timer.WaitFor(point.pause or patrol.pause, function()
                if activeDestinations[patrol] ~= index then
                    return
                end
                PatrolDeezNuts(patrol, index % #patrol.points + 1)
            end)
        else
            Ext.Timer.WaitFor(1000, WaitForArrival)
        end
    end
    Ext.Timer.WaitFor(1000, WaitForArrival)
end

-- ==================================== Runner - Start & Stop

local function StartPatrol(patrol)
    Log("Patrol starting: %n, heading for point %s", patrol.members[1], StoredPatrolDestination(patrol))
    PatrolDeezNuts(patrol, StoredPatrolDestination(patrol))
end

-- Yeet all
local function StopAllPatrols()
    activePatrols      = {}
    activeCancels      = {}
    activeDestinations = {}
end

-- ==================================== Runner - Cancel Movement
-- TODO: Investigate this PurgeOsirisQueue shit further.

-- Drops the queued movement to prevent the start of combat from teleporting the character to its destination
local function CancelScriptedMove(character)
    if Logger:IsLogLevelEnabled(Logger.PrintTypes.DEBUG) then
        local entity = Ext.Entity.Get(UUID(character))
        local tasks = entity and entity.ServerCharacter and entity.ServerCharacter.OsirisController.Tasks
        if tasks and #tasks > 0 then
            -- Log("Purging %s task(s) from %n: %s", #tasks, character, Ext.Json.Stringify(tasks, { IterateUserdata = true, AvoidRecursion = true }))
            Log("Purging %s task(s) from %n", #tasks, character)
        end
    end
    Osi.PurgeOsirisQueue(character, 1)
end

-- ==================================== Listeners ====================================

-- ==================================== Listeners - Level

Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function(level_name, is_editor_mode)
    -- _P("Patrols", level_name, #(patrolsByLevel[level_name] or {}))
    StopAllPatrols()
    for _, character in ipairs(cancelOnCombatByLevel[level_name] or {}) do
        activeCancels[UUID(character)] = true
    end
    for _, patrol in ipairs(patrolsByLevel[level_name] or {}) do
        for _, character in ipairs(patrol.members) do
            activePatrols[UUID(character)] = patrol
            -- Clear the movement the save restored to prevent any weird, e.g. rubber banding/teleporitng/walking very fast to destination
            CancelScriptedMove(character)
        end
        -- Give it a sec so they don't do weird
        Ext.Timer.WaitFor(500, function()
            if activePatrols[UUID(patrol.members[1])] ~= patrol then
                return
            end
            StartPatrol(patrol)
        end)
    end
end)

Ext.Osiris.RegisterListener("LevelUnloading", 1, "before", function(level_name)
    StopAllPatrols()
end)

-- ==================================== Listeners - Combat

Ext.Osiris.RegisterListener("EnteredCombat", 2, "before", function(object, combatGuid)
    local id = UUID(object)
    local patrol = activePatrols[id]
    if patrol then
        Log("Patrol %n in combat, stopping", object)
    end
    if patrol or activeCancels[id] then
        CancelScriptedMove(object)
    end
end)

local restartPending = {}

Ext.Osiris.RegisterListener("LeftCombat", 2, "after", function(object, combatGuid)
    local patrol = activePatrols[UUID(object)]
    if patrol and not restartPending[patrol] then
        restartPending[patrol] = true
        Ext.Timer.WaitFor(3000, function()
            restartPending[patrol] = nil
            if activePatrols[UUID(object)] == patrol then
                Log("Patrol %n left combat, heading for point %s", object, StoredPatrolDestination(patrol))
                StartPatrol(patrol)
            end
        end)
    end
end)

-- ==================================== Old versions - 4.4.8.0 and prior ====================================

-- ==================================== From Wildlands.lua

-- -- Log bear patrol
-- local bearPatrolTolerance = 2

-- local function BearPatrolAtB()
--     local dist = Osi.GetDistanceToPosition(MamaBear, -37.9689, 12.90234, 310.9056)
--     if not dist then return false end
--     return dist < bearPatrolTolerance
-- end

-- function BearPatrolRouteA()
--     if ((Osi.IsDead(MamaBear) == 0) and Osi.IsInCombat(MamaBear) == 0 and Osi.IsTagged(MamaBear, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0) then
--         Osi.CharacterMoveToPosition(MamaBear, -37.9689, 12.90234, 310.9056, "Walk", "", 0)
--         local function WaitForB()
--             if BearPatrolAtB() then
--                 Ext.Timer.WaitFor(4000, function()
--                     BearPatrolRouteB()
--                 end)
--             else
--                 Ext.Timer.WaitFor(1000, WaitForB)
--             end
--         end
--         Ext.Timer.WaitFor(1000, WaitForB)
--     end
-- end

-- local function BearPatrolAtA()
--     local dist = Osi.GetDistanceToPosition(MamaBear, -45.38582, 16.61328, 321.6407)
--     if not dist then return false end
--     return dist < bearPatrolTolerance
-- end

-- function BearPatrolRouteB()
--     if ((Osi.IsDead(MamaBear) == 0) and Osi.IsInCombat(MamaBear) == 0 and Osi.IsTagged(MamaBear, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0) then
--         Osi.CharacterMoveToPosition(MamaBear, -45.38582, 16.61328, 321.6407, "Stroll", "", 0)
--         local function WaitForA()
--             if BearPatrolAtA() then
--                 Ext.Timer.WaitFor(4000, function()
--                     BearPatrolRouteA()
--                 end)
--             else
--                 Ext.Timer.WaitFor(1000, WaitForA)
--             end
--         end
--         Ext.Timer.WaitFor(1000, WaitForA)
--     end
-- end

-- --Patrolling Minotaur
-- local function PatrollingMinotaur()
--     if Osi.IsDead(AlphaM) == 0 and
--         Osi.IsInCombat(AlphaM) == 0 and
--         Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--         Osi.CharacterMoveToPosition(AlphaM, 169.73611450195, 53.6142578125, -183.00788879395, "Walk", "", 0)
--         Ext.Timer.WaitFor(8000, function()
--             if Osi.IsDead(AlphaM) == 0 and
--                 Osi.IsInCombat(AlphaM) == 0 and
--                 Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                 Osi.CharacterMoveToPosition(AlphaM, 156.88412475586, 52.0478515625, -190.68255615234, "Walk", "", 0)
--                 Ext.Timer.WaitFor(8000, function()
--                     if Osi.IsDead(AlphaM) == 0 and
--                         Osi.IsInCombat(AlphaM) == 0 and
--                         Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                         Osi.CharacterMoveToPosition(AlphaM, 142.38371276855, 48.875, -166.44003295898, "Walk", "", 0)
--                         Ext.Timer.WaitFor(8000, function()
--                             if Osi.IsDead(AlphaM) == 0 and
--                                 Osi.IsInCombat(AlphaM) == 0 and
--                                 Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                 Osi.CharacterMoveToPosition(AlphaM, 137.67384338379, 53.431640625, -153.70143127441,
--                                     "Walk", "", 0)
--                                 Ext.Timer.WaitFor(8000, function()
--                                     if Osi.IsDead(AlphaM) == 0 and
--                                         Osi.IsInCombat(AlphaM) == 0 and
--                                         Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                         Osi.CharacterMoveToPosition(AlphaM, 139.3719329834, 53.9130859375,
--                                             -138.57759094238, "Walk", "", 0)
--                                         Ext.Timer.WaitFor(8000, function()
--                                             if Osi.IsDead(AlphaM) == 0 and
--                                                 Osi.IsInCombat(AlphaM) == 0 and
--                                                 Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                                 Osi.CharacterMoveToPosition(AlphaM, 151.2942199707, 54.095703125,
--                                                     -146.48077392578, "Walk", "", 0)
--                                                 Ext.Timer.WaitFor(8000, function()
--                                                     if Osi.IsDead(AlphaM) == 0 and
--                                                         Osi.IsInCombat(AlphaM) == 0 and
--                                                         Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                                         Osi.CharacterMoveToPosition(AlphaM, 162.19300842285,
--                                                             54.6708984375, -142.8729095459, "Walk", "", 0)
--                                                         Ext.Timer.WaitFor(8000, function()
--                                                             if Osi.IsDead(AlphaM) == 0 and
--                                                                 Osi.IsInCombat(AlphaM) == 0 and
--                                                                 Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                                                 Osi.CharacterMoveToPosition(AlphaM, 149.72705078125,
--                                                                     59.6328125, -139.61981201172, "Walk", "", 0)
--                                                                 Ext.Timer.WaitFor(8000, function()
--                                                                     if Osi.IsDead(AlphaM) == 0 and
--                                                                         Osi.IsInCombat(AlphaM) == 0 and
--                                                                         Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                                                         Osi.CharacterMoveToPosition(AlphaM,
--                                                                             162.19300842285, 54.6708984375,
--                                                                             -142.8729095459, "Walk", "", 0)
--                                                                         Ext.Timer.WaitFor(8000, function()
--                                                                             if Osi.IsDead(AlphaM) == 0 and
--                                                                                 Osi.IsInCombat(AlphaM) == 0 and
--                                                                                 Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                                                                 Osi.CharacterMoveToPosition(AlphaM,
--                                                                                     158.76704406738, 53.5673828125,
--                                                                                     -157.32588195801, "Walk", "", 0)
--                                                                                 Ext.Timer.WaitFor(8000, function()
--                                                                                     if Osi.IsDead(AlphaM) == 0 and
--                                                                                         Osi.IsInCombat(AlphaM) == 0 and
--                                                                                         Osi.IsTagged(AlphaM, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--                                                                                         Osi.CharacterMoveToPosition(
--                                                                                             AlphaM, 163.97476196289,
--                                                                                             49.5947265625,
--                                                                                             -179.0030670166, "Walk", "",
--                                                                                             0)
--                                                                                         Ext.Timer.WaitFor(8000,
--                                                                                             function()
--                                                                                                 PatrollingMinotaur()
--                                                                                             end)
--                                                                                     end
--                                                                                 end)
--                                                                             end
--                                                                         end)
--                                                                     end
--                                                                 end)
--                                                             end
--                                                         end)
--                                                     end
--                                                 end)
--                                             end
--                                         end)
--                                     end
--                                 end)
--                             end
--                         end)
--                     end
--                 end)
--             end
--         end)
--     end
-- end

-- --Patrolling Zhent Dog
-- local function PatrollingZhentDog()
--     if ((Osi.IsDead(ZhentDog) == 0) and Osi.IsInCombat(ZhentDog) == 0) then
--         Osi.CharacterMoveToPosition(ZhentDog, 152.68583679199, 61.4921875, -95.309364318848, "Walk", "", 0)
--         Ext.Timer.WaitFor(12000, function()
--             Osi.CharacterMoveToPosition(ZhentDog, 152.83081054688, 60.166015625, -76.960983276367, "Walk", "", 0)
--             Ext.Timer.WaitFor(10000, PatrollingZhentDog)
--         end)
--     end
-- end

-- --Patrolling Duergar
-- local function PatrollingDuergar()
--     if ((Osi.IsDead(DockDuergar) == 0) and Osi.IsInCombat(DockDuergar) == 0) then
--         Osi.CharacterMoveToPosition(DockDuergar, -8.5683917999268, -0.0341796875, -242.24417114258, "Walk", "", 0)
--         Ext.Timer.WaitFor(7000, function()
--             Osi.CharacterMoveToPosition(DockDuergar, -7.3731317520142, 0.0478515625, -240.70755004883, "Walk", "", 0)
--             Ext.Timer.WaitFor(2000, function()
--                 Osi.CharacterMoveToPosition(DockDuergar, -14.048858642578, 0.609375, -233.88357543945, "Walk", "", 0)
--                 Ext.Timer.WaitFor(5000, function()
--                     Osi.CharacterMoveToPosition(DockDuergar, -18.138095855713, 0.5986328125, -237.73483276367, "Walk", "",
--                         0)
--                     Ext.Timer.WaitFor(10000, function()
--                         Osi.CharacterMoveToPosition(DockDuergar, -14.048858642578, 0.609375, -233.88357543945, "Walk", "",
--                             0)
--                         Ext.Timer.WaitFor(5000, function()
--                             Osi.CharacterMoveToPosition(DockDuergar, -7.3731317520142, 0.0478515625, -240.70755004883,
--                                 "Walk", "", 0)
--                             Ext.Timer.WaitFor(5000, function()
--                                 PatrollingDuergar()
--                             end)
--                         end)
--                     end)
--                 end)
--             end)
--         end)
--     end
-- end

-- ==================================== From Rivingtonlands.lua

-- --Githyanki Patrol
-- local githPatrols = {
--     RivingtonPatrol1,
--     RivingtonPatrol2,
--     RivingtonPatrol3,
--     RivingtonPatrol4,
--     RivingtonPatrol5
-- }

-- local githPatrolTolerance = 2

-- local function GithPatrolRoute()
--     if Osi.IsInCombat(RivingtonPatrol1) == 0 and
--         Osi.IsDead(RivingtonPatrol1) == 0 and
--         Osi.IsTagged(RivingtonPatrol1, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol2, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol3, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol4, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol5, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--         Osi.CharacterMoveToPosition(RivingtonPatrol1, -18.86573, 0.6279297, 89.22904, "Walk", "", 0)
--         Osi.CharacterMoveToPosition(RivingtonPatrol2, -18.38441, 0.6328125, 87.0415, "Walk", "", 0)
--         Osi.CharacterMoveToPosition(RivingtonPatrol3, -20.90302, 0.6396484, 89.59181, "Walk", "", 0)
--         Osi.CharacterMoveToPosition(RivingtonPatrol4, -20.46298, 0.6933594, 87.24282, "Walk", "", 0)
--         Osi.CharacterMoveToPosition(RivingtonPatrol5, -19.654035, 0.6484375, 88.2762925, "Walk", "", 0)
--         Ext.Timer.WaitFor(10000, function()
--             if Osi.IsInCombat(RivingtonPatrol1) == 0 and Osi.IsDead(RivingtonPatrol1) == 0 then
--                 Osi.CharacterMoveToPosition(RivingtonPatrol1, 21.68291, 0.721924, 89.51641, "Walk", "", 0)
--                 Osi.CharacterMoveToPosition(RivingtonPatrol2, 21.52556, 0.7275391, 87.5419, "Walk", "", 0)
--                 Osi.CharacterMoveToPosition(RivingtonPatrol3, 19.52003, 0.7198653, 90.01559, "Walk", "", 0)
--                 Osi.CharacterMoveToPosition(RivingtonPatrol4, 18.81232, 0.7412109, 87.89097, "Walk", "", 0)
--                 Osi.CharacterMoveToPosition(RivingtonPatrol5, 20.32758, 0.7255859, 89.09835, "Walk", "", 0)
--                 Ext.Timer.WaitFor(10000, function()
--                     if Osi.IsInCombat(RivingtonPatrol1) == 0 and Osi.IsDead(RivingtonPatrol1) == 0 then
--                         Osi.CharacterMoveToPosition(RivingtonPatrol1, -18.86573, 0.6279297, 89.22904, "Walk", "", 0)
--                         Osi.CharacterMoveToPosition(RivingtonPatrol2, -18.38441, 0.6328125, 87.0415, "Walk", "", 0)
--                         Osi.CharacterMoveToPosition(RivingtonPatrol3, -20.90302, 0.6396484, 89.59181, "Walk", "", 0)
--                         Osi.CharacterMoveToPosition(RivingtonPatrol4, -20.46298, 0.6933594, 87.24282, "Walk", "", 0)
--                         Osi.CharacterMoveToPosition(RivingtonPatrol5, -19.654035, 0.6484375, 88.2762925, "Walk", "", 0)
--                         Ext.Timer.WaitFor(10000, function()
--                             if Osi.IsInCombat(RivingtonPatrol1) == 0 and Osi.IsDead(RivingtonPatrol1) == 0 then
--                                 Osi.CharacterMoveToPosition(RivingtonPatrol1, -54.34603, 2.701172, 84.54216, "Walk", "",
--                                     0)
--                                 Osi.CharacterMoveToPosition(RivingtonPatrol2, -54.15995, 3.185547, 82.58978, "Walk", "",
--                                     0)
--                                 Osi.CharacterMoveToPosition(RivingtonPatrol3, -55.83921, 2.905273, 82.33079, "Walk", "",
--                                     0)
--                                 Osi.CharacterMoveToPosition(RivingtonPatrol4, -56.37951, 2.425781, 84.3372, "Walk", "",
--                                     0)
--                                 Osi.CharacterMoveToPosition(RivingtonPatrol5, -55.19349, 2.820313, 83.36315, "Walk",
--                                     "", 0)
--                                 Ext.Timer.WaitFor(10000, function()
--                                     GithPatrolRoute()
--                                 end)
--                             end
--                         end)
--                     end
--                 end)
--             end
--         end)
--     end
-- end

-- local function GithPatrolCanRun()
--     for _, character in ipairs(githPatrols) do
--         if Osi.IsInCombat(character) ~= 0 then
--             return false
--         end
--         if Osi.IsDead(character) ~= 0 then
--             return false
--         end
--         if Osi.IsTagged(character, "e45d5440-4a29-42e1-845d-890ae8e82a63") ~= 0 then
--             return false
--         end
--     end
--     return true
-- end

-- local function GithPatrolAtB()
--     return
--         Osi.GetDistanceToPosition(RivingtonPatrol1, 21.68291, 0.721924, 89.51641) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol2, 21.52556, 0.7275391, 87.5419) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol3, 19.52003, 0.7198653, 90.01559) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol4, 18.81232, 0.7412109, 87.89097) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol5, 20.32758, 0.7255859, 89.09835) < githPatrolTolerance
-- end

-- function GithPatrolRouteA()
--     if not GithPatrolCanRun() then
--         return
--     end
--     Osi.CharacterMoveToPosition(RivingtonPatrol1, 21.68291, 0.721924, 89.51641, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol2, 21.52556, 0.7275391, 87.5419, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol3, 19.52003, 0.7198653, 90.01559, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol4, 18.81232, 0.7412109, 87.89097, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol5, 20.32758, 0.7255859, 89.09835, "Walk", "", 0)
--     local function WaitForB()
--         if not GithPatrolCanRun() then
--             return
--         end
--         if GithPatrolAtB() then
--             Ext.Timer.WaitFor(4000, function()
--                 GithPatrolRouteB()
--             end)
--         else
--             Ext.Timer.WaitFor(1000, WaitForB)
--         end
--     end
--     Ext.Timer.WaitFor(1000, WaitForB)
-- end

-- local function GithPatrolAtA()
--     return
--         Osi.GetDistanceToPosition(RivingtonPatrol1, -54.34603, 2.701172, 84.54216) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol2, -54.15995, 3.185547, 82.58978) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol3, -55.83921, 2.905273, 82.33079) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol4, -56.37951, 2.425781, 84.3372) < githPatrolTolerance and
--         Osi.GetDistanceToPosition(RivingtonPatrol5, -55.19349, 2.820313, 83.36315) < githPatrolTolerance
-- end

-- function GithPatrolRouteB()
--     if not GithPatrolCanRun() then
--         return
--     end
--     Osi.CharacterMoveToPosition(RivingtonPatrol1, -54.34603, 2.701172, 84.54216, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol2, -54.15995, 3.185547, 82.58978, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol3, -55.83921, 2.905273, 82.33079, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol4, -56.37951, 2.425781, 84.3372, "Walk", "", 0)
--     Osi.CharacterMoveToPosition(RivingtonPatrol5, -55.19349, 2.820313, 83.36315, "Walk", "", 0)
--     local function WaitForA()
--         if not GithPatrolCanRun() then
--             return
--         end
--         if GithPatrolAtA() then
--             Ext.Timer.WaitFor(4000, function()
--                 GithPatrolRouteA()
--             end)
--         else
--             Ext.Timer.WaitFor(1000, WaitForA)
--         end
--     end
--     Ext.Timer.WaitFor(1000, WaitForA)
-- end

-- local function GithPatrolReset()
--     if Osi.IsInCombat(RivingtonPatrol1) == 0 and Osi.IsDead(RivingtonPatrol1) == 0 and
--         Osi.IsTagged(RivingtonPatrol1, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol2, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol3, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol4, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 and
--         Osi.IsTagged(RivingtonPatrol5, "e45d5440-4a29-42e1-845d-890ae8e82a63") == 0 then
--         -- Osi.TeleportToPosition(RivingtonPatrol1, 3.5899391174316, 41.337890625, -19.74844741821, "", 0, 0, 0, 1, 1)
--         Osi.TeleportToPosition(RivingtonPatrol1, -54.34603, 2.701172, 84.54216, "", 0, 0, 0, 1, 1)
--         -- Osi.TeleportToPosition(RivingtonPatrol2, 0.98395872116089, 41.4794921875, -18.71282386779, "", 0, 0, 0, 1, 1)
--         Osi.TeleportToPosition(RivingtonPatrol2, -54.15995, 3.185547, 82.58978, "", 0, 0, 0, 1, 1)
--         -- Osi.TeleportToPosition(RivingtonPatrol3, 4.6132888793945, 41.1552734375, -17.80125617981, "", 0, 0, 0, 1, 1)
--         Osi.TeleportToPosition(RivingtonPatrol3, -55.83921, 2.905273, 82.33079, "", 0, 0, 0, 1, 1)
--         -- Osi.TeleportToPosition(RivingtonPatrol4, 2.1579284667969, 41.2333984375, -16.7972240448, "", 0, 0, 0, 1, 1)
--         Osi.TeleportToPosition(RivingtonPatrol4, -56.37951, 2.425781, 84.3372, "", 0, 0, 0, 1, 1)
--         Osi.TeleportToPosition(RivingtonPatrol5, -55.19349, 2.820313, 83.36315, "", 0, 0, 0, 1, 1)
--     end
-- end
