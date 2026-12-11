-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Patrols    = Ext.Require("MonsterJam/Common/Patrols.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("SCL")
local Null     = Data.Null
local Factions = Data.Factions
local Flags    = Data.Flags
-- local Tags     = Data.Tags
local DCs      = Data.DCs
local Text     = Data.Text

local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
-- local CountDead     = Helpers.CountDead
local AllDead       = Helpers.AllDead
-- local InList        = Helpers.InList
local Players       = Helpers.Players
local PlayersNear   = Helpers.PlayersNear
-- local DisplayName   = Helpers.DisplayName
-- local Print         = Helpers.Print
local Notify        = Helpers.Notify
local MessageBox    = Helpers.MessageBox
local TrioRunsOff   = Helpers.TrioRunsOff
local TrioResume    = Helpers.TrioResume
local MoveTo        = Patrols.MoveTo
-- local MarchIn       = Patrols.MarchIn
-- local OnLevel       = Helpers.OnLevel("SCL_Main_A")
local EncounterOn   = Encounters.EncounterOn("SCL")
local Log           = Helpers.Logger("SCL")

local GetEventState, SetEventState = Helpers.EventState("ShadowlandsEvents", Log)

local SCL = {}
local running = {}

-- ==================================== Stuff ====================================

local HiddenAtStart = {
    E.HarperDruid1, E.HarperDruid2, E.HarperDruid3, E.HarperDruid4, E.HarperDruid5, E.HarperDruid6, E.HarperDruid7,        -- 4. Restless druids and Harpers
    E.MeazelAmbush1, E.MeazelAmbush2, E.MeazelAmbush3, E.MeazelAmbush4,                                                    -- 6. Meazel ambush
    E.ChildWraithUndead,                                                                                                   -- 7. A lost child
    E.CrazedSquirrel1, E.CrazedSquirrel2, E.CrazedSquirrel3, E.CrazedSquirrel4, E.CrazedSquirrel5,                         -- 8. Crazed squirrel chest
    E.CrazedSquirrel6, E.CrazedSquirrel7, E.CrazedSquirrel8, E.CrazedSquirrel9, E.CrazedSquirrel10,
    E.CrazedSquirrel11, E.CrazedSquirrel12, E.CrazedSquirrel13, E.CrazedSquirrel14, E.CrazedSquirrel15,
    E.EllieMay,                                                                                                            -- 10. Ellie May's ring
    E.BalthazarZombie1, E.BalthazarZombie2, E.BalthazarZombie3, E.BalthazarZombie4, E.BalthazarZombie5, E.BalthazarEvent1, -- 11. Balthazar event #1
    E.BalthazarEvent2, E.BalthazarSkeletonBoss,                                                                            -- 13. Balthazar event #2
}

--On Load
local function InitiateMonstersShadowlands()
    for _, character in ipairs(HiddenAtStart) do
        Osi.SetOnStage(character, 0)
    end
end

-- They get knocked down, get back up and run for it
local Trio = {
    { thief = E.Adam2, flag = Flags.Act2Adam, name = "Adam", bark = "MMM_ADAMRUNAWAY1" },
    { thief = E.Liam2, flag = Flags.Act2Liam, name = "Liam", bark = "MMM_LIAMRUNAWAY1" },
    { thief = E.Mike2, flag = Flags.Act2Mike, name = "Mike", bark = "MMM_MIKERUNAWAY1" },
}

-- Changed: each one now goes by their own flag. Before, one of them running off hid all three on the next load,
-- with the other two's flags never set, so the next act's trio never showed up. One whose flag's set gets left
-- alone: they've either gone already, or a save cut their run-off short and ResumeInterruptedEvents finishes it.
local function ModifyMonstersShadowlands()
    local trioOut = EncounterOn(14) and
        Osi.GetFlag(Flags.Act1bAdam, Null) == 1 and
        Osi.GetFlag(Flags.Act1bMike, Null) == 1 and
        Osi.GetFlag(Flags.Act1bLiam, Null) == 1
    for _, member in ipairs(Trio) do
        if not trioOut then
            Osi.SetOnStage(member.thief, 0)
        elseif Osi.GetFlag(member.flag, Null) == 0 then
            Osi.SetOnStage(member.thief, 1)
        end
    end
    -- TODO: Restore this pixie for the thief trio? For now they're just arbitrarily immune to the shadowcurse directly in their stat entries.
    -- if trioOut then
    --     Osi.SetOnStage(ThiefPixie, 1)
    --     Osi.ApplyStatus(Adam2, "GLO_PIXIESHIELD", -1, 1, Adam2)
    --     Osi.ApplyStatus(Mike2, "GLO_PIXIESHIELD", -1, 1, Mike2)
    --     Osi.ApplyStatus(Liam2, "GLO_PIXIESHIELD", -1, 1, Liam2)
    -- else
    --     Osi.SetOnStage(ThiefPixie, 0)
    -- end
end

-- Runs fn on each step in order, each one step.delay ms after the one before
local function OneAfterAnother(steps, fn)
    local wait = 0
    for _, step in ipairs(steps) do
        wait = wait + step.delay
        if wait == 0 then
            fn(step)
        else
            Ext.Timer.WaitFor(wait, function()
                fn(step)
            end)
        end
    end
end

local RiseEffect = "3c48f934-629d-0e94-4b6f-66f359cafb03"

-- ==================================== 2. Shadow-cursed on the toilet ====================================

--Toilet Guy Sit Down  --IS THERE A FART EFFECT?
local function ToiletGuyTrigger()
    if EncounterOn(2) and Osi.IsDead(E.ShadowToiletGuy) == 0 then
        Osi.Use(E.ShadowToiletGuy, E.ShadowToiletSeat, -1, 1, "shadowtoiletsitdown")
    end
end

-- Open the door on him and he's not happy about it
function SCL.ToiletDoorUsed(character, item)
    if UUID(item) == E.ShadowToiletDoor and EncounterOn(2) and Osi.IsDead(E.ShadowToiletGuy) == 0 then
        Log("Toilet door opened, he's not happy")
        Ext.Timer.WaitFor(2000, function()
            Osi.SetHostileAndEnterCombat(Factions.ShadowCreature, Factions.Player, E.ShadowToiletGuy, character)
        end)
    end
end

-- ==================================== 4. Restless druids and Harpers ====================================

-- Each druid climbs out of its skeleton, the first three say something
local DruidRising = {
    { delay = 5000, druid = E.HarperDruid1, skeleton = E.HarperDruidSkeleton1, speak = "MMM_SHADOWDRUIDSPEAK1" },
    { delay = 2000, druid = E.HarperDruid6, skeleton = E.HarperDruidSkeleton6, speak = "MMM_SHADOWDRUIDSPEAK2" },
    { delay = 1000, druid = E.HarperDruid4, skeleton = E.HarperDruidSkeleton4, speak = "MMM_SHADOWDRUIDSPEAK3" },
    { delay = 4000, druid = E.HarperDruid3, skeleton = E.HarperDruidSkeleton3 },
    { delay = 500,  druid = E.HarperDruid5, skeleton = E.HarperDruidSkeleton5 },
    { delay = 700,  druid = E.HarperDruid2, skeleton = E.HarperDruidSkeleton2 },
    { delay = 300,  druid = E.HarperDruid7, skeleton = E.HarperDruidSkeleton7 },
}

--Raise Druids
local function RaiseDruids()
    if not EncounterOn(4) or running.Druids or not NeverAppeared(E.HarperDruid7) then
        return
    end
    running.Druids = true
    Log("Restless druids rising")
    Osi.SetOnStage(E.HarperDruidTrigger1, 0)
    OneAfterAnother(DruidRising, function(step)
        Osi.SetOnStage(step.druid, 1)
        Osi.PlayEffect(step.druid, RiseEffect, "", 2)
        Osi.SetOnStage(step.skeleton, 0)
        if step.speak then
            SpeakOverhead(step.druid, step.speak)
        end
    end)
end

SCL.RaiseDruids = RaiseDruids

-- ==================================== 6. Meazel ambush ====================================

local MeazelsRising = {
    { delay = 0,    meazel = E.MeazelAmbush1 },
    { delay = 1500, meazel = E.MeazelAmbush2 },
    { delay = 2000, meazel = E.MeazelAmbush3 },
    { delay = 400,  meazel = E.MeazelAmbush4 },
}

--Meazels Ambush
local function MeazelsAmbush()
    if not EncounterOn(6) or running.Meazels or not NeverAppeared(E.MeazelAmbush4) then
        return
    end
    running.Meazels = true
    Log("Meazel ambush")
    Osi.SetOnStage(E.MeazelAmbushTrigger, 0)
    OneAfterAnother(MeazelsRising, function(step)
        Osi.SetOnStage(step.meazel, 1)
        Osi.PlayEffect(step.meazel, RiseEffect, "", 2)
    end)
end

SCL.MeazelsAmbush = MeazelsAmbush

-- ==================================== 7. A lost child ====================================

--Child Wraith Event
local function ChildWraithEvent()
    if not EncounterOn(7) or running.ChildWraith or not NeverAppeared(E.ChildWraithUndead) then
        return
    end
    running.ChildWraith = true
    Log("Child wraith turning")
    Ext.Timer.WaitFor(1500, function()
        SpeakOverhead(E.ChildWraithKid, "MMM_CHILDWRAITHSPEAK1")
        Ext.Timer.WaitFor(2500, function()
            Osi.PlayEffectAtPosition("55015577-edce-13a7-bfc7-a71f41994b01", 140.89486694336, 55.865234375, 65.303916931152, 1)
            Ext.Timer.WaitFor(900, function()
                Osi.SetOnStage(E.ChildWraithKid, 0)
                Osi.SetOnStage(E.ChildWraithUndead, 1)
                Osi.PlaySound(E.ChildWraithUndead, "0f502371-ffb9-43e1-847b-b9dd6f511b34")
            end)
        end)
    end)
end

-- The kid turns once a party member's spotted, and anyone close gets an Arcana roll to see it coming
local function ChildWraithSpotted()
    if Osi.GetFlag(Flags.Act2ChildWraith, Null) == 1 then
        return
    end
    Osi.SetFlag(Flags.Act2ChildWraith, Null, 0, 1)
    ChildWraithEvent()
    for _, player in ipairs(PlayersNear(E.ChildWraithKid, 30)) do
        Log("%n rolls Arcana for the child wraith", player)
        Osi.RequestPassiveRoll(player, E.ChildWraithKid, "", "Arcana", DCs.Act2Challenging, 0, "ChildWrathRoll")
    end
end

function SCL.ChildWraithSeen(character, targetcharacter)
    if UUID(character) == E.ChildWraithKid and Osi.IsPlayer(targetcharacter) == 1 then
        ChildWraithSpotted()
    end
end

function SCL.ChildWraithRollResult(roller, resultType)
    Log("Child wraith roll by %n: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        Notify(roller, Text.ChildWraith)
        PreparedBoost(12)
    end
end

-- ==================================== 8. Crazed squirrel chest ====================================

-- They pour out of the chest a few at a time
local SquirrelsPouring = {
    { delay = 200, E.CrazedSquirrel1, E.CrazedSquirrel10 },
    { delay = 300, E.CrazedSquirrel6, E.CrazedSquirrel11 },
    { delay = 500, E.CrazedSquirrel8, E.CrazedSquirrel15 },
    { delay = 100, E.CrazedSquirrel4, E.CrazedSquirrel13 },
    { delay = 400, E.CrazedSquirrel5, E.CrazedSquirrel12, E.CrazedSquirrel2 },
    { delay = 700, E.CrazedSquirrel3, E.CrazedSquirrel9, E.CrazedSquirrel7, E.CrazedSquirrel14 },
}

--Crazed Squirrels
local function CrazedSquirrelEvent()
    if not EncounterOn(8) or running.Squirrels or not NeverAppeared(E.CrazedSquirrel14) then
        return
    end
    running.Squirrels = true
    Log("Crazed squirrels")
    OneAfterAnother(SquirrelsPouring, function(step)
        for _, squirrel in ipairs(step) do
            Osi.SetOnStage(squirrel, 1)
        end
    end)
end

-- Opened or broken
function SCL.SquirrelChest(item)
    if UUID(item) == E.SquirrelChest then
        CrazedSquirrelEvent()
    end
end

-- ==================================== 10. Ellie May's ring ====================================

--Ring Event
local function ReturnRingEvent()
    Log("Ring returned, Ellie May appears")
    Osi.RequestDelete(E.RobberWifeRing)
    Osi.PlayLoopEffect(E.EllieMay, "f9cb7d16-55b6-2ee4-8de6-0ca66c63b3c4", "", 1)
    Osi.PlayLoopEffect(E.EllieMay, "ada1f190-ea49-4d38-a89a-3d86ccbafae9", "", 1)
    Osi.SetOnStage(E.EllieMay, 1)
    Ext.Timer.WaitFor(2000, function()
        SpeakOverhead(E.EllieMay, "MMM_ELLIEMAYSPEAK1")
        Ext.Timer.WaitFor(3000, function()
            Osi.SetHasDialog(E.EllieMay, 1)
            for _, player in ipairs(Players()) do
                Ext.Timer.WaitFor(100, function()
                    MessageBox(player, Text.EllieMayBlessing)
                end)
            end
        end)
    end)
end

-- Put it back in her grave and she thanks you
function SCL.RingReturned(object, inventoryHolder)
    if UUID(object) == E.RobberWifeRing and UUID(inventoryHolder) == E.RobberWifeGrave and EncounterOn(10) then
        ReturnRingEvent()
    end
end

function SCL.EllieMayTalk(target, player)
    if UUID(target) == E.EllieMay then
        Log("Talked to Ellie May, blessing given")
        Osi.ApplyStatus(player, "MMM_ELLIEMAYBLESSING", -1, 1)
        Osi.SetOnStage(E.EllieMay, 0)
    end
end

-- ==================================== 11. Balthazar event #1 ====================================

local BalthyZombies = { E.BalthazarZombie1, E.BalthazarZombie2, E.BalthazarZombie3, E.BalthazarZombie4, E.BalthazarZombie5 }
local GraveyardTorches = { E.GraveyardTorch1, E.GraveyardTorch2, E.GraveyardTorch3, E.GraveyardTorch4, E.GraveyardTorch5, E.GraveyardTorch6, E.GraveyardTorch7 }
local ZombieRiseEffect = "0fd4132b-444c-a82d-d844-c4ee70706def"

local ZombiesRising = {
    { delay = 1500, zombie = E.BalthazarZombie1 },
    { delay = 250,  zombie = E.BalthazarZombie2 },
    { delay = 300,  zombie = E.BalthazarZombie3 },
    { delay = 150,  zombie = E.BalthazarZombie4 },
    { delay = 300,  zombie = E.BalthazarZombie5 },
}

--First Balthazar Event
local function BalthazarEventTown()
    if not EncounterOn(11) or running.BalthazarTown or not NeverAppeared(E.BalthazarZombie5) then
        return
    end
    running.BalthazarTown = true
    Log("Balthazar event #1 started")
    Osi.SetOnStage(E.BalthazerTrigger1, 0)
    Ext.Timer.WaitFor(500, function()
        Osi.SetOnStage(E.BalthazarEvent1, 1)
        Osi.PlayEffect(E.BalthazarEvent1, RiseEffect, "", 4)
        Ext.Timer.WaitFor(3000, function()
            SpeakOverhead(E.BalthazarEvent1, "MMM_BALTHAZARSPEAK1")
            Ext.Timer.WaitFor(4000, function()
                Osi.PlayEffectAtPosition("55015577-edce-13a7-bfc7-a71f41994b01", -19.632179260254, 27.7001953125, 217.4959564209, 1)
                Ext.Timer.WaitFor(900, function()
                    Osi.SetOnStage(E.BalthazarEvent1, 0)
                    for _, torch in ipairs(GraveyardTorches) do
                        Osi.RemoveStatus(torch, "BURNING")
                    end
                    OneAfterAnother(ZombiesRising, function(step)
                        Osi.SetOnStage(step.zombie, 1)
                        Osi.PlayEffect(step.zombie, ZombieRiseEffect, "", 4)
                    end)
                end)
            end)
        end)
    end)
end

-- Each zombie mutters on its own timer while it's fighting. 3 in 10 chance of a line each time
local ZombieChatterDelays = { 15000, 14500, 12200, 10300, 8800 }
local ZombieLines = { "MMM_ZOMBIESPEAKTEXT1", "MMM_ZOMBIESPEAKTEXT2", "MMM_ZOMBIESPEAKTEXT3" }

local function ZombieMutters(zombie, delay)
    Ext.Timer.WaitFor(delay, function()
        if Osi.IsDead(zombie) == 1 then
            return
        end
        if Osi.IsInCombat(zombie) == 1 then
            local line = ZombieLines[Ext.Math.Random(1, 10) - 1]
            if line then
                SpeakOverhead(zombie, line)
            end
        end
        ZombieMutters(zombie, delay)
    end)
end

-- Zombies mutter while they're fighting. Once per session, a second fight would stack a second set of loops
local function StartZombieChatter()
    if running.ZombieChatter then
        return
    end
    running.ZombieChatter = true
    Log("Zombie chatter started")
    for i, zombie in ipairs(BalthyZombies) do
        ZombieMutters(zombie, ZombieChatterDelays[i])
    end
end

-- Balthazar puts the graveyard torches out, they come back once all his zombies are dead
local function RelightGraveyardTorches()
    if GetEventState("TorchesRelit") or not AllDead(BalthyZombies) then
        return
    end
    SetEventState("TorchesRelit", true)
    Log("All Balthazar's zombies dead, torches relit")
    for _, torch in ipairs(GraveyardTorches) do
        Osi.ApplyStatus(torch, "BURNING", -1, 1)
    end
end

SCL.BalthazarEventTown = BalthazarEventTown
SCL.RelightGraveyardTorches = RelightGraveyardTorches

-- He's not there to fight, hitting him just loses you your turn
function SCL.BalthazarAttacked(defender, attackerOwner)
    if UUID(defender) == E.BalthazarEvent1 then
        Log("%n attacked Balthazar and loses their turn", attackerOwner)
        -- Was UseSpell with CURSE_SKIP_TURN, but that's a status, not a spell, so nothing happened. CURSE_SKIP_TURN itself
        -- only makes you save every turn, CURSE_SKIPPED_TURN is the one that actually takes your turn.
		  -- Note that CURSE_SKIPPED_TURN runs BreakConcentration(), in case you don't want that.
        Osi.ApplyStatus(attackerOwner, "CURSE_SKIPPED_TURN", 6, 1, E.BalthazarEvent1)
    end
end

function SCL.ZombieChatterFight(object)
    if UUID(object) == E.BalthazarZombie1 then
        StartZombieChatter()
    end
end

-- ==================================== 12. Spider King ====================================

--Spider King Chestburster
local function SpiderKingTransform()
    if not EncounterOn(12) or Osi.GetFlag(Flags.Act2SpiderKing, Null) == 1 then
        return
    end
    Osi.SetFlag(Flags.Act2SpiderKing, Null, 0, 1)
    Log("Spider King turns into the chestburster")
    local x, y, z = Osi.GetPosition(E.SpiderKing)
    if Osi.IsDead(E.SpiderKing) == 0 then
        Osi.Die(E.SpiderKing, 5, Null, 0, 1, 500)
    end
    local burster = Osi.CreateAt(E.SpiderKingChestburster, x, y, z, 0, 1, "")
    Log("Chestburster spawned: %n", burster)
end

-- Plouf calls in more spiders every turn, and turns into the chestburster under 100 HP
local SpiderKingSpawnPoints = {
    { 304.29098510742, 0.0283203125, -705.29028320312 },
    { 311.21820068359, 0.1220703125, -706.70056152344 },
    { 320.95999145508, 1.70703125, -703.29797363281 },
    { 319.86599731445, 0.3916015625, -713.99682617188 },
}

local function SummonTinySpiders(count)
    for i = 1, count do
        local point = SpiderKingSpawnPoints[i]
        local spider = Osi.CreateAt(E.SpiderKingSummon, point[1], point[2], point[3], 0, 1, "")
        Log("Tiny spider spawned: %n", spider)
    end
end

local function SpiderKingTurn()
    if not EncounterOn(12) or Osi.IsDead(E.SpiderKing) == 1 then
        return
    end
    if Osi.IsInCombat(E.SpiderKing) == 1 then
        if Osi.GetFlag(Flags.Act2SpiderKingWave1, Null) == 0 then
            Osi.SetFlag(Flags.Act2SpiderKingWave1, Null, 0, 1)
            Log("Spider King: more spiders")
            SpeakOverhead(E.SpiderKing, "MMM_MORESPIDERS")
            SummonTinySpiders(4)
        elseif Osi.GetFlag(Flags.Act2SpiderKingWave2, Null) == 0 then
            Osi.SetFlag(Flags.Act2SpiderKingWave2, Null, 0, 1)
            Log("Spider King: even more spiders")
            SpeakOverhead(E.SpiderKing, "MMM_EVENMORESPIDERS")
            SummonTinySpiders(4)
        else
            Log("Spider King: two more")
            SummonTinySpiders(2)
        end
    end
    if Osi.GetHitpoints(E.SpiderKing) <= 100 then
        SpiderKingTransform()
    end
end

function SCL.SpiderKingTurnStarted(object)
    if UUID(object) == E.SpiderKing then
        SpiderKingTurn()
    end
end

--Spider King killed outright
function SCL.SpiderKingDied(character)
    if UUID(character) == E.SpiderKing then
        SpiderKingTransform()
    end
end

-- ==================================== 13. Balthazar event #2 ====================================

--Second Balthazar Event
local function BalthazarEventMausoleum()
    if not EncounterOn(13) or running.BalthazarMausoleum or not NeverAppeared(E.BalthazarSkeletonBoss) then
        return
    end
    running.BalthazarMausoleum = true
    Log("Balthazar event #2 started")
    Osi.SetOnStage(E.BalthazerTrigger2, 0)
    Ext.Timer.WaitFor(500, function()
        Osi.SetOnStage(E.BalthazarEvent2, 1)
        Osi.PlayEffect(E.BalthazarEvent2, RiseEffect, "", 4)
        local SkeletonSpawnAura = Osi.PlayLoopEffectAtPosition("05e6b214-4477-644e-5c88-ac9a488bdc1e", -155.55741882324, 31.7490234375, 70.596000671387, 1) --[[@as INTEGER64]]
        Ext.Timer.WaitFor(3000, function()
            SpeakOverhead(E.BalthazarEvent2, "MMM_BALTHAZARSPEAK2")
            Ext.Timer.WaitFor(4000, function()
                Osi.PlayEffectAtPosition("55015577-edce-13a7-bfc7-a71f41994b01", -155.74822998047, 31.6103515625, 64.118644714355, 1)
                Ext.Timer.WaitFor(900, function()
                    Osi.SetOnStage(E.BalthazarEvent2, 0)
                    Ext.Timer.WaitFor(100, function()
                        Osi.SetOnStage(E.BalthazarSkeletonBoss, 1)
                        Osi.PlayEffect(E.BalthazarSkeletonBoss, ZombieRiseEffect, "", 4)
                        MoveTo(E.BalthazarSkeletonBoss, -155.67816162109, 31.529359817505, 62.25838470459, "Walk")
                        Ext.Timer.WaitFor(3000, function()
                            Osi.StopLoopEffect(SkeletonSpawnAura)
                            Osi.SetCanFight(E.BalthazarSkeletonBoss, 1)
                        end)
                    end)
                end)
            end)
        end)
    end)
end

-- When the trigger spots a party member
function SCL.MausoleumSeen(character, targetcharacter)
    if UUID(character) == E.BalthazerTrigger2 and Osi.IsPlayer(targetcharacter) == 1 then
        BalthazarEventMausoleum()
    end
end

-- ==================================== 14. Team Trajectile event #3 ====================================

--Pixie Talking
-- local function PixieTalking()
--     if Osi.IsOnStage(ThiefPixie) == 1 then
--         SpeakOverhead(ThiefPixie, "MMM_THIEFPIXIESPEAK")
--         Ext.Timer.WaitFor(10000, function()
--             PixieTalking()
--         end)
--     elseif Osi.IsOnStage(ThiefPixie) == 0 then
--         return
--     end
-- end

-- Pixie says her bit and poofs
local function ThiefPixieLeaves()
    if running.Pixie or Osi.IsOnStage(E.ThiefPixie) == 0 then
        return
    end
    running.Pixie = true
    Log("Pixie says her bit and poofs")
    SpeakOverhead(E.ThiefPixie, "MMM_THIEFPIXIESPEAK2")
    Ext.Timer.WaitFor(3000, function()
        Osi.PlayEffect(E.ThiefPixie, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
        Ext.Timer.WaitFor(500, function()
            Osi.SetOnStage(E.ThiefPixie, 0)
        end)
    end)
end

SCL.ThiefPixieLeaves = ThiefPixieLeaves

-- Trio's up top now, ModifyMonstersShadowlands needs it.
local TrioEscape = { -279.90866088867, -31.235313415527, -888.38409423828 }

function SCL.TrajectileDied(character)
    TrioRunsOff(character, Trio, TrioEscape, Log)
end

-- ==================================== Events ====================================

local function ResumeInterruptedEvents()
    -- Each trigger goes off stage the moment its event starts
    if Osi.IsOnStage(E.HarperDruidTrigger1) == 0 then
        RaiseDruids()
    end
    if Osi.IsOnStage(E.MeazelAmbushTrigger) == 0 then
        MeazelsAmbush()
    end
    if Osi.IsOnStage(E.BalthazerTrigger1) == 0 then
        BalthazarEventTown()
    end
    if Osi.IsOnStage(E.BalthazerTrigger2) == 0 then
        BalthazarEventMausoleum()
    end
    -- Skeleton boss gets switched on to fight 3s after he appears. If the save landed in that gap he'd stay passive
    if Osi.IsOnStage(E.BalthazarSkeletonBoss) == 1 and Osi.IsDead(E.BalthazarSkeletonBoss) == 0 then
        Osi.SetCanFight(E.BalthazarSkeletonBoss, 1)
    end
    -- Crazed squirrels have no trigger, so squirrel 1 being out counts as started
    if not NeverAppeared(E.CrazedSquirrel1) then
        CrazedSquirrelEvent()
    end
    -- Child wraith: flag's set when the kid spots you
    if Osi.GetFlag(Flags.Act2ChildWraith, Null) == 1 then
        ChildWraithEvent()
    end
    -- Ellie May only gets her dialog 5s after appearing, so if she's out make sure she can be talked to
    if Osi.IsOnStage(E.EllieMay) == 1 then
        Osi.SetHasDialog(E.EllieMay, 1)
    end
    -- Added: Team Trajectile, one got saved halfway through running off.
    TrioResume(Trio, TrioEscape, Log)
end

-- ==================================== Listeners ====================================

--[[
function SCL.OnEnteredCombat(object, combat)
    SCL.ZombieChatterFight(object) -- 11
end]]
function SCL.OnEnteredCombat(object)
    SCL.ZombieChatterFight(object) -- 11
end

function SCL.OnTurnStarted(object)
    SCL.SpiderKingTurnStarted(object) -- 12
end

function SCL.OnAttackedBy(defender, attackerOwner)
    SCL.BalthazarAttacked(defender, attackerOwner) -- 11
end

--[[
function SCL.OnCombatEnded(combatGuid)
    SCL.RelightGraveyardTorches() -- 11
end]]
function SCL.OnCombatEnded()
    SCL.RelightGraveyardTorches() -- 11
end

function SCL.OnDied(character)
    SCL.SpiderKingDied(character) -- 12
    SCL.TrajectileDied(character) -- 14
end

function SCL.OnSaw(character, targetcharacter)
    SCL.ChildWraithSeen(character, targetcharacter) -- 7
    SCL.MausoleumSeen(character, targetcharacter)   -- 13
end

---@type table<string, fun(object: string, cause: string)>
local StatusHandlers = {
    MMM_DETECTION_UNDEADDRUIDS   = function() SCL.RaiseDruids() end,        -- 4
    MMM_DETECTION_MEAZELS        = function() SCL.MeazelsAmbush() end,      -- 6
    MMM_DETECTION_BALTHAZAR      = function() SCL.BalthazarEventTown() end, -- 11
    MMM_DETECTION_THIEFTRIOPIXIE = function(object)                         -- 14
        if Osi.IsPlayer(object) == 1 then
            SCL.ThiefPixieLeaves()
        end
    end,
}

function SCL.OnStatusApplied(object, status, cause)
    local handler = StatusHandlers[status]
    if handler then
        handler(object, cause)
    end
end

local RollHandlers = {
    ChildWrathRoll = function(roller, resultType) SCL.ChildWraithRollResult(roller, resultType) end, -- 7
}

--[[
function SCL.OnRollResult(eventName, roller, rollsubject, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end]]
function SCL.OnRollResult(eventName, roller, _, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end

function SCL.OnUseStarted(character, item)
    SCL.ToiletDoorUsed(character, item) -- 2
    SCL.SquirrelChest(item)             -- 8
end

--[[
function SCL.OnDestroyedBy(item, destroyer)
    SCL.SquirrelChest(item) -- 8
end]]
function SCL.OnDestroyedBy(item)
    SCL.SquirrelChest(item) -- 8
end

function SCL.OnAddedTo(object, inventoryHolder)
    SCL.RingReturned(object, inventoryHolder) -- 10
end

function SCL.OnDialogStartRequested(target, player)
    SCL.EllieMayTalk(target, player) -- 10
end

-- ==================================== Load ====================================

function SCL.Load()
    if Osi.GetFlag(Flags.InitiateAct2, Null) == 0 then
        Osi.SetFlag(Flags.InitiateAct2, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonstersShadowlands()
    end
    ModifyMonstersShadowlands()
    ToiletGuyTrigger()
    -- PixieTalking()
    ResumeInterruptedEvents()
end

-- Added: runs when an MCM setting's saved, so ticking Team Trajectile back on mid-level brings them out straight away.
-- The toilet guy only gets sat down when his own box changes, nobody's checked what Use does if he's already sat there.
function SCL.OnSettingSaved(settingId)
    ModifyMonstersShadowlands()
    if settingId == "SCL_2" then
        ToiletGuyTrigger()
    end
end

-- ==================================== Return ====================================

return SCL
