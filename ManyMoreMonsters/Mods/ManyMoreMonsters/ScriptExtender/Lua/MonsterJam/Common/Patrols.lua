-- ==================================== Patrols ====================================
-- Patrols walk from destination to destination. If one gets stuck for 5 seconds, they skip that destination and head for the next.
-- When a fight starts they stop patrolling/marching/moving, otherwise the engine just teleports they asses to their destination.
-- When they leave combat patrols just resume what they were doing without issue, destinations get saved and they'll continue from where they left off.
-- The game itself tries to continue their movement and it's wonky AF (e.g. rubber banding/teleporitng/walking very fast), so it gets wiped on load via Osi.PurgeOsirisQueue.

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")
local UUID       = Helpers.UUID
local Log        = Helpers.Logger("Patrols")

local Patrols = {}

local WLD = Encounters.Level("WLD")
local CRE = Encounters.Level("CRE")
local BGO = Encounters.Level("BGO")

-- ==================================== Routes ====================================
-- Each destination has one { x, y, z } per member, in the same order as members. They don't continue the patrol until everyone gets to their spot.
-- Speed options: "Stroll", "Walk", "Run" or "Sprint".

-- Template: single dude
-- {
--     members = { WLD.SomeCharacter },
--     speed = "Walk",                                      -- how they move between destinations, unless a destination says otherwise
--     pause = 2000,                                        -- how long they wait at each destination in ms, unless a destination says otherwise
--     destinations = {
--         { 0.0, 0.0, 0.0 },                               -- uses the defaults above
--         { 0.0, 0.0, 0.0, speed = "Run" },                -- runs to this destination
--         { 0.0, 0.0, 0.0, pause = 6000 },                 -- waits 6 seconds once here
--         { 0.0, 0.0, 0.0, speed = "Sprint", pause = 0 },  -- sprints here and moves straight on
--     },
-- },

-- Template: group
-- Same as above, but each destination lists one position per member, in the same order as members.
-- {
--     members = { BGO.Member1, BGO.Member2 },
--     speed = "Walk",
--     pause = 4000,
--     destinations = {
--         -- Destination A
--         {
--             { 0.0, 0.0, 0.0 }, -- where Member1 stands
--             { 0.0, 0.0, 0.0 }, -- where Member2 stands
--         },
--         -- Destination B, they run here and wait 8 seconds
--         {
--             { 0.0, 0.0, 0.0 }, -- where Member1 stands
--             { 0.0, 0.0, 0.0 }, -- where Member2 stands
--             speed = "Run",
--             pause = 8000,
--         },
--     },
-- },

-- Template: wanderer
-- Picks a random destination each time instead of going in order, and a list of pauses picks one at random.
-- {
--     members = { WLD.SomeCharacter },
--     speed = "Walk",
--     pause = { 2000, 4000, 6000 },
--     wander = true,
--     destinations = {
--         { 0.0, 0.0, 0.0 },
--         { 0.0, 0.0, 0.0 },
--         { 0.0, 0.0, 0.0 },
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
            destinations = {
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
            destinations = {
                { 152.68583679199, 61.4921875, -95.309364318848 },
                { 152.83081054688, 60.166015625, -76.960983276367 },
            },
        },
        -- Patrolling Duergar
        {
            members = { WLD.DockDuergar },
            speed = "Walk",
            pause = 2000,
            destinations = {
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
            destinations = {
                { -37.9689, 12.90234, 310.9056 },
                { -45.38582, 16.61328, 321.6407, speed = "Stroll" },
            },
        },
        -- Mind flayer ambush devourers wandering
        {
            members = { WLD.AmbushID1 },
            speed = "Walk",
            pause = { 6000, 4000, 6000, 8000, 10000, 12000 },
            wander = true,
            destinations = {
                { 175.19821166992, 11.845703125, 321.48937988281 },
                { 178.29122924805, 11.8056640625, 326.66683959961 },
                { 183.79467773438, 12.64453125, 324.28033447266 },
                { 171.04406738281, 12.0458984375, 324.17138671875 },
                { 173.46469116211, 12.380859375, 332.41180419922 },
                { 179.89080810547, 11.873046875, 320.41668701172 },
            },
        },
        {
            members = { WLD.AmbushID2 },
            speed = "Walk",
            pause = { 6000, 4000, 6000, 8000, 10000, 12000 },
            wander = true,
            destinations = {
                { 175.19821166992, 11.845703125, 321.48937988281 },
                { 178.29122924805, 11.8056640625, 326.66683959961 },
                { 183.79467773438, 12.64453125, 324.28033447266 },
                { 171.04406738281, 12.0458984375, 324.17138671875 },
                { 173.46469116211, 12.380859375, 332.41180419922 },
                { 179.89080810547, 11.873046875, 320.41668701172 },
            },
        },
        -- Duergar patrol, back and forth through where they start to each end of the route
        {
            members = { WLD.DArmyRanger, WLD.DArmyCleric1, WLD.DArmyNecro, WLD.DArmyFighter, WLD.DArmyCleric2 },
            speed = "Walk",
            pause = 4000,
            destinations = {
                -- Start
                {
                    { 69.11038, 23.570312, -161.34369 },
                    { 70.923256, 24.261719, -164.5007 },
                    { 74.39152, 24.564453, -165.55455 },
                    { 76.466736, 24.47754, -161.34323 },
                    { 66.25, 23.28711, -164.25 },
                },
                -- East end, by the first trigger
                {
                    { 110.90492248535, 35.689453125, -139.38722229004 },
                    { 112.53665924072, 35.4873046875, -142.98348999023 },
                    { 114.25225067139, 35.4716796875, -146.46734619141 },
                    { 115.45721435547, 35.5302734375, -142.65972900391 },
                    { 110.30414581299, 35.236328125, -143.58641052246 },
                },
                -- Start
                {
                    { 69.11038, 23.570312, -161.34369 },
                    { 70.923256, 24.261719, -164.5007 },
                    { 74.39152, 24.564453, -165.55455 },
                    { 76.466736, 24.47754, -161.34323 },
                    { 66.25, 23.28711, -164.25 },
                },
                -- West end, by the second trigger
                {
                    { 34.75, 23.7255859375, -159.75 },
                    { 31.695579528809, 23.3232421875, -160.90824890137 },
                    { 28.343914031982, 22.9306640625, -162.59091186523 },
                    { 31.629081726074, 24.56640625, -156.77754211426 },
                    { 29.215038299561, 24.3291015625, -157.20526123047 },
                },
            },
        },
        -- Defiled temple bait spider wandering
        {
            members = { WLD.DSpider0 },
            speed = "Walk",
            pause = { 1000, 2000, 3000, 4000, 5000, 6000 },
            wander = true,
            destinations = {
                { 438.22686767578, 25.8388671875, 57.966297149658 },
                { 442.64138793945, 26.888671875, 56.68480682373 },
                { 444.71240234375, 26.8505859375, 51.396965026855 },
                { 436.45941162109, 26.681640625, 48.620922088623 },
                { 433.31500244141, 25.83984375, 51.7145652771 },
                { 428.85806274414, 27.0302734375, 52.572315216064 },
                { 430.55804443359, 26.470703125, 57.241092681885 },
            },
        },
    },
    -- Act 1b
    CRE_Main_A = {
        -- Mad Hand sorcerer's hands running about
        {
            members = { CRE.MadHand1 },
            speed = "Sprint",
            pause = 1300,
            wander = true,
            destinations = {
                { -108.28685760498, 69.9150390625, -85.434692382812 },
                { -104.75, 69.861328125, -84.25 },
                { -105.6577911377, 69.974609375, -87.631683349609 },
                { -107.755027771, 70.31640625, -90.004768371582 },
                { -101.25, 70.1123046875, -88.25 },
                { -104.25651550293, 70.04296875, -90.273735046387 },
                { -100.54127502441, 69.9443359375, -92.354736328125 },
                { -106.45620727539, 70.009895324707, -94.76277923584 },
                { -102.72969055176, 69.994140625, -96.102996826172 },
            },
        },
        {
            members = { CRE.MadHand2 },
            speed = "Sprint",
            pause = 1600,
            wander = true,
            destinations = {
                { -108.28685760498, 69.9150390625, -85.434692382812 },
                { -104.75, 69.861328125, -84.25 },
                { -105.6577911377, 69.974609375, -87.631683349609 },
                { -107.755027771, 70.31640625, -90.004768371582 },
                { -101.25, 70.1123046875, -88.25 },
                { -104.25651550293, 70.04296875, -90.273735046387 },
                { -100.54127502441, 69.9443359375, -92.354736328125 },
                { -106.45620727539, 70.009895324707, -94.76277923584 },
                { -102.72969055176, 69.994140625, -96.102996826172 },
            },
        },
        {
            members = { CRE.MadHand3 },
            speed = "Sprint",
            pause = 2100,
            wander = true,
            destinations = {
                { -108.28685760498, 69.9150390625, -85.434692382812 },
                { -104.75, 69.861328125, -84.25 },
                { -105.6577911377, 69.974609375, -87.631683349609 },
                { -107.755027771, 70.31640625, -90.004768371582 },
                { -101.25, 70.1123046875, -88.25 },
                { -104.25651550293, 70.04296875, -90.273735046387 },
                { -100.54127502441, 69.9443359375, -92.354736328125 },
                { -106.45620727539, 70.009895324707, -94.76277923584 },
                { -102.72969055176, 69.994140625, -96.102996826172 },
            },
        },
        {
            members = { CRE.MadHand4 },
            speed = "Sprint",
            pause = 2400,
            wander = true,
            destinations = {
                { -108.28685760498, 69.9150390625, -85.434692382812 },
                { -104.75, 69.861328125, -84.25 },
                { -105.6577911377, 69.974609375, -87.631683349609 },
                { -107.755027771, 70.31640625, -90.004768371582 },
                { -101.25, 70.1123046875, -88.25 },
                { -104.25651550293, 70.04296875, -90.273735046387 },
                { -100.54127502441, 69.9443359375, -92.354736328125 },
                { -106.45620727539, 70.009895324707, -94.76277923584 },
                { -102.72969055176, 69.994140625, -96.102996826172 },
            },
        },
        {
            members = { CRE.MadHand5 },
            speed = "Sprint",
            pause = 2700,
            wander = true,
            destinations = {
                { -108.28685760498, 69.9150390625, -85.434692382812 },
                { -104.75, 69.861328125, -84.25 },
                { -105.6577911377, 69.974609375, -87.631683349609 },
                { -107.755027771, 70.31640625, -90.004768371582 },
                { -101.25, 70.1123046875, -88.25 },
                { -104.25651550293, 70.04296875, -90.273735046387 },
                { -100.54127502441, 69.9443359375, -92.354736328125 },
                { -106.45620727539, 70.009895324707, -94.76277923584 },
                { -102.72969055176, 69.994140625, -96.102996826172 },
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
            destinations = {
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

-- ==================================== Runner ====================================

local patrolTolerance = 2
local patrolStallTimeout = 5000
local patrolProgressMin = 0.5

local activePatrols      = {}
local activeDestinations = {}
local patrolRuns         = {}
local moving             = {} -- Count each dude's queued moves, they can overlap. MMM_MoveDone removes one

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

local function KeepPatrolling(patrol)
    return activePatrols[UUID(patrol.members[1])] == patrol and CanPatrol(patrol)
end

local function StopPatrol(patrol)
    patrolRuns[patrol] = (patrolRuns[patrol] or 0) + 1
end

-- ==================================== Runner - Save Destinations
-- Save the destination each patrol is heading for and update it as they reach their destinations, so they can resume what they were doing after loading.

Ext.Vars.RegisterModVariable(ModuleUUID, "PatrolNext", { Server = true, Client = false, SyncToClient = false, Persistent = true })

local function StoredPatrolDestination(patrol)
    local saved = Ext.Vars.GetModVariables(ModuleUUID).PatrolNext
    local index = saved and saved[UUID(patrol.members[1])]
    if not index or index > #patrol.destinations then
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

-- ==================================== Runner - Scripted moves
-- Everything moves through MoveTo, patrols too, so combat can purge anyone mid-move instead of them teleporting

local function MoveTo(character, x, y, z, speed)
    local uuid   = UUID(character)
    moving[uuid] = (moving[uuid] or 0) + 1
    Osi.CharacterMoveToPosition(character, x, y, z, speed, "MMM_MoveDone", 0)
end

Patrols.MoveTo = MoveTo

-- Sends each dude to their spot, { character, x, y, z }, then runs marchFinished once they're all there
-- marchFinished runs early if anyone in the march gets pulled into combat, or after 15 seconds if anyone's stuck
function Patrols.MarchIn(moves, speed, marchFinished)
    local leader = moves[1][1]
    Log("March starting, led by %n", leader)
    for _, move in ipairs(moves) do
        MoveTo(move[1], move[2], move[3], move[4], speed)
    end
    local checks = 0
    local function WaitForArrival()
        local marching = false
        checks         = checks + 1
        for _, move in ipairs(moves) do
            local character = move[1]
            if Osi.IsDead(character) == 0 and Osi.IsOnStage(character) == 1 then
                if Osi.IsInCombat(character) == 1 then
                    Log("March led by %n cut short, %n got pulled into combat", leader, character)
                    marchFinished()
                    return
                end
                marching = true
                local distance = Osi.GetDistanceToPosition(character, move[2], move[3], move[4])
                if distance and distance > 3 then
                    if checks < 15 then
                        Ext.Timer.WaitFor(1000, WaitForArrival)
                        return
                    end
                    Log("March led by %n gave up waiting, %n stuck %s away", leader, character, distance)
                end
            end
        end
        if marching then
            Log("March led by %n finished", leader)
            marchFinished()
        else
            Log("March led by %n, nobody left standing so nothing happens", leader)
        end
    end
    Ext.Timer.WaitFor(1000, WaitForArrival)
end

-- ==================================== Runner - Core

-- A list of pauses to pick from at random
local function PatrolPause(patrol, destination)
    local pause = destination.pause or patrol.pause
    if type(pause) == "table" then
        return pause[Ext.Math.Random(1, #pause)]
    end
    return pause
end

-- Destinations in order, or anywhere but where they are for wanderers
local function NextPatrolDestination(patrol, index)
    local count = #patrol.destinations
    if patrol.wander and count > 1 then
        local pick = Ext.Math.Random(1, count - 1)
        return pick >= index and pick + 1 or pick
    end
    return index % count + 1
end

local function PatrolLocation(destination, memberIndex)
    if type(destination[1]) == "table" then
        return destination[memberIndex]
    end
    return destination
end

-- Check how far the whole patrol still has to go and if everyone's arrived
local function CheckPatrolProgress(patrol, destination)
    local total = 0
    local arrived = true
    for i, character in ipairs(patrol.members) do
        local pos = PatrolLocation(destination, i)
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
        Log("Patrol %n can't patrol right now, stopping", patrol.members[1])
        return
    end
    local destination = patrol.destinations[index]
    local run = (patrolRuns[patrol] or 0) + 1
    patrolRuns[patrol] = run
    activeDestinations[patrol] = index
    StorePatrolDestination(patrol, index)
    for i, character in ipairs(patrol.members) do
        local pos = PatrolLocation(destination, i)
        MoveTo(character, pos[1], pos[2], pos[3], destination.speed or patrol.speed)
    end
    local stalled = 0
    local lastLeft = nil
    local function WaitForArrival()
        if patrolRuns[patrol] ~= run then
            return
        end
        local left, arrived = CheckPatrolProgress(patrol, destination)
        if left and lastLeft and lastLeft - left >= patrolProgressMin then
            stalled = 0
        else
            stalled = stalled + 1000 -- one more second without getting closer
        end
        lastLeft = left
        -- Arrived, or stuck
        if arrived or stalled >= patrolStallTimeout then
            if not arrived then
                Log("Patrol %n stuck, skipping destination %s", patrol.members[1], index)
            end
            Ext.Timer.WaitFor(PatrolPause(patrol, destination), function()
                if patrolRuns[patrol] ~= run then
                    return
                end
                PatrolDeezNuts(patrol, NextPatrolDestination(patrol, index))
            end)
        else
            Ext.Timer.WaitFor(1000, WaitForArrival)
        end
    end
    Ext.Timer.WaitFor(1000, WaitForArrival)
end

-- ==================================== Runner - Start & Stop

-- Changed: reads the saved destination once instead of twice.
--[[
local function StartPatrol(patrol)
    Log("Patrol starting: %n, heading for destination %s", patrol.members[1], StoredPatrolDestination(patrol))
    PatrolDeezNuts(patrol, StoredPatrolDestination(patrol))
end]]
local function StartPatrol(patrol)
    local index = StoredPatrolDestination(patrol)
    Log("Patrol starting: %n, heading for destination %s", patrol.members[1], index)
    PatrolDeezNuts(patrol, index)
end

-- Yeet all
local function StopAllPatrols()
    activePatrols      = {}
    activeDestinations = {}
    patrolRuns         = {}
    moving             = {}
end

-- For more dynamic patrolling that can react to something in a level file, e.g. a trigger sending them toward the party
function Patrols.GoTo(character, index)
    local patrol = activePatrols[UUID(character)]
    if not patrol or activeDestinations[patrol] == index then
        return
    end
    if not activeDestinations[patrol] then
        StorePatrolDestination(patrol, index)
        return
    end
    Log("Patrol %n sent to destination %s", character, index)
    PatrolDeezNuts(patrol, index)
end

-- Restarts every patrol on the level, e.g. after MCM brings an encounter back
function Patrols.Restart()
    local seen = {}
    for _, patrol in pairs(activePatrols) do
        if not seen[patrol] then
            seen[patrol] = true
            StartPatrol(patrol)
        end
    end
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
-- Registered in Listeners.lua

-- ==================================== Listeners - Level

function Patrols.LevelStarted(level_name)
    -- _P("Patrols", level_name, #(patrolsByLevel[level_name] or {}))
    StopAllPatrols()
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
end

Patrols.LevelUnloading = StopAllPatrols

-- ==================================== Listeners - Combat

-- Has to run before combat starts, otherwise the queued move gets finished with a teleport
function Patrols.EnteredCombat(object)
    local uuid = UUID(object)
    local patrol = activePatrols[uuid]
    if patrol then
        Log("Patrol %n in combat, stopping", object)
        StopPatrol(patrol)
    end
    if moving[uuid] then
        moving[uuid] = nil
        CancelScriptedMove(object)
    end
end

local restartPending = {}

function Patrols.LeftCombat(object)
    local patrol = activePatrols[UUID(object)]
    if patrol and not restartPending[patrol] then
        restartPending[patrol] = true
        Ext.Timer.WaitFor(3000, function()
            restartPending[patrol] = nil
            -- Dying leaves combat too, so skip the restart if they can't patrol anyway
            if activePatrols[UUID(object)] == patrol and CanPatrol(patrol) then
                Log("Patrol %n left combat, heading for destination %s", object, StoredPatrolDestination(patrol))
                StartPatrol(patrol)
            end
        end)
    end
end

-- ==================================== Listeners - Death and stage

function Patrols.Died(character)
    local patrol = activePatrols[UUID(character)]
    if patrol then
        Log("Patrol %n died, stopping", character)
        StopPatrol(patrol)
    end
end

function Patrols.WentOnStage(object, isOnStageNow)
    if isOnStageNow == 0 then
        local patrol = activePatrols[UUID(object)]
        if patrol then
            Log("Patrol %n went off stage, stopping", object)
            StopPatrol(patrol)
        end
    end
end

-- ==================================== Listeners - Scripted moves

function Patrols.MoveDone(object, event)
    if event ~= "MMM_MoveDone" then
        return
    end
    local uuid = UUID(object)
    local left = moving[uuid]
    if not left then
        return
    end
    -- Log("%n arrived, %s move(s) left", object, left - 1)
    moving[uuid] = left > 1 and left - 1 or nil
end

-- ==================================== Return ====================================

return Patrols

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
