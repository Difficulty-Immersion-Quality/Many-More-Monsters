-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local Patrols    = Ext.Require("MonsterJam/Common/Patrols.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local E        = Encounters.Level("CRE")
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
-- local AllDead       = Helpers.AllDead
-- local InList        = Helpers.InList
local Players       = Helpers.Players
local PlayersNear   = Helpers.PlayersNear
-- local DisplayName   = Helpers.DisplayName
-- local Print         = Helpers.Print
local Notify        = Helpers.Notify
-- local MessageBox    = Helpers.MessageBox
local TrioRunsOff   = Helpers.TrioRunsOff
local TrioResume    = Helpers.TrioResume
local MoveTo        = Patrols.MoveTo
local MarchIn       = Patrols.MarchIn
local OnLevel       = Helpers.OnLevel("CRE_Main_A")
local EncounterOn   = Encounters.EncounterOn("CRE")
local Log           = Helpers.Logger("CRE")

local GetEventState, SetEventState = Helpers.EventState("CrechelandsEvents", Log)

local CRE = {}
local running = {}

-- ==================================== Stuff ====================================

local HiddenAtStart = {
    E.SpiritualMonestary1, E.SpiritualMonestary2, E.SpiritualMonestary3, E.SpiritualMonestary4, -- 9. Spiritual weapons
    E.MadHand6, E.MadHand7, E.MadHand8,                                                         -- 11. Mad Hand sorcerer
}

--Everything to run on load
local function InitiateMonstersCreche()
    for _, character in ipairs(HiddenAtStart) do
        Osi.SetOnStage(character, 0)
    end
end

-- They get knocked down, get back up and run for it
local Trio = {
    { thief = E.Adam1b, flag = Flags.Act1bAdam, name = "Adam", bark = "MMM_ADAMRUNAWAY1" },
    { thief = E.Liam1b, flag = Flags.Act1bLiam, name = "Liam", bark = "MMM_LIAMRUNAWAY1" },
    { thief = E.Mike1b, flag = Flags.Act1bMike, name = "Mike", bark = "MMM_MIKERUNAWAY1" },
}

-- Each goes by their own flag. Flagged ones are left alone, they're gone or ResumeInterruptedEvents finishes them off
local function ModifyMonstersCreche()
    local trioOut = EncounterOn(5) and
        Osi.GetFlag(Flags.Act1Adam, Null) == 1 and
        Osi.GetFlag(Flags.Act1Mike, Null) == 1 and
        Osi.GetFlag(Flags.Act1Liam, Null) == 1
    for _, member in ipairs(Trio) do
        if not trioOut then
            Osi.SetOnStage(member.thief, 0)
        elseif Osi.GetFlag(member.flag, Null) == 0 then
            Osi.SetOnStage(member.thief, 1)
        end
    end
end

local MountainMines = { E.MountainMine1, E.MountainMine2, E.MountainMine3, E.MountainMine4, E.MountainMine5, E.MountainMine6 }

--if anything needs to be removed
local function RemoveItemsCreche()
    for _, mine in ipairs(MountainMines) do
        Osi.SetOnStage(mine, 0)
    end
end

-- Everyone the mod adds who sides with the gith
local CrecheGith = {
    E.GithTroop1, E.GithTroop2, E.GithTroop3, E.GithTroop4, E.GithTroop5,
    E.GithGondola1, E.GithGondola2, E.GithGondola3, E.GithGondola4, E.GithGondola5,
    -- E.GithCathGuard1, E.GithCathGuard2, E.GithCathGuard3, E.GithCathGuard4, E.GithCathGuard5,
}

--If Gith are hostile
local function HostileGith()
    local host = Osi.GetHostCharacter() --[[@as CHARACTER]]
    if (Osi.QuestUpdateIsUnlocked(host, "ORI_Avatar_Laezel", "ResolvedPeaceCreche") == 0) then
        Log("Gith are hostile, switching factions")
        for _, gith in ipairs(CrecheGith) do
            Osi.SetFaction(gith, Factions.HostileGith)
        end
    end
end

-- ==================================== 1. Mountain goblins ====================================

local MountainChickenTracker = 0

-- Where the chicken gets booted to next, and which goblin kicks it there
local ChickenKicks = {
    { -89.75, 67.1611328125, -195.75, kicker = E.MountainGob4 },
    { -88.25, 67.1611328125, -196.75, kicker = E.MountainGob3 },
    { -90.25, 67.162109375, -198.75, kicker = E.MountainGob1 },
    { -91.863105773926, 67.162109375, -199.76995849609, kicker = E.MountainGob5 },
    { -92.75, 67.2587890625, -198.75, kicker = E.MountainGob2 },
    { -91.75, 67.169921875, -196.75 }, -- nobody kicks this one
}
local KickAnimation = "CMBT_Melee_RHand_01_Attack_f4ac302b-1569-404f-bd52-1fe443e265df"

-- Chicken Event 2
-- MountainChickenSoccer won't start a second loop while one's going
local function KickChicken()
    if not OnLevel() or
        MountainChickenTracker ~= 0 or
        Osi.IsDead(E.MountainGob1) == 1 or
        Osi.IsDead(E.MountainChicken) == 1 or
        Osi.IsOnStage(E.MountainChicken) == 0 then
        running.ChickenSoccer = nil
        return
    end
    Ext.Timer.WaitFor(1000, function()
        local kick = ChickenKicks[Ext.Math.Random(1, #ChickenKicks)]
        Osi.CharacterMoveToPosition(E.MountainChicken, kick[1], kick[2], kick[3], "Sprint", "", 0)
        KickChicken()
        if kick.kicker then
            Ext.Timer.WaitFor(600, function()
                Osi.PlayAnimation(kick.kicker, KickAnimation, "")
            end)
        end
    end)
end

local function MountainChickenSoccer()
    if running.ChickenSoccer then
        return
    end
    running.ChickenSoccer = true
    KickChicken()
end

--Chicken Kill Timer
local function ChickenKillTimer()
    if running.ChickenKill then
        return
    end
    if Osi.IsDead(E.MountainGob1) == 0 then
        running.ChickenKill = true
        Ext.Timer.WaitFor(1800000, function()
            running.ChickenKill = nil
            if OnLevel() and Osi.IsDead(E.MountainGob1) == 0 then
                Osi.ApplyDamage(E.MountainChicken, 40, "Piercing", E.MountainGob1)
            end
        end)
    end
end

local function ChickenEvents()
    if EncounterOn(1) then
        MountainChickenSoccer()
        ChickenKillTimer()
    end
end

-- The chicken bolts once they're in a fight
function CRE.MountainChickenFight(object)
    if UUID(object) == E.MountainGob1 then
        MountainChickenTracker = MountainChickenTracker + 1;
        Log("Mountain goblins in combat, chicken bolts")
        Osi.CharacterMoveToPosition(E.MountainChicken, -103.09066009521, 67.4404296875, -203.5530090332, "Sprint", "", 0)
        Ext.Timer.WaitFor(3000, function()
            Osi.SetOnStage(E.MountainChicken, 0)
        end)
    end
end

-- ==================================== 2. Three-way battlefield ====================================

local GithTroopsCharge = {
    { E.GithTroop1, -75.302528381348, 60.90625, -113.02704620361 },
    { E.GithTroop2, -76.977813720703, 61.296875, -114.75482177734 },
    { E.GithTroop3, -76.75, 61.6982421875, -111.25 },
    { E.GithTroop4, -73.935775756836, 60.646484375, -111.71125030518 },
    { E.GithTroop5, -72.959915161133, 60.1796875, -116.07563781738 },
}
local AbsoluteTroopsCharge = {
    { E.AbsoluteTroop1, -91.041519165039, 65.4560546875, -119.41915893555 },
    { E.AbsoluteTroop2, -90.889595031738, 65.4453125, -114.77012634277 },
    { E.AbsoluteTroop3, -89.532600402832, 65.25390625, -116.68051147461 },
}

local GithTroops = {}
for _, charge in ipairs(GithTroopsCharge) do
    GithTroops[charge[1]] = true
end

-- Hostile gith would turn on you instead of running up the hill, so no give them chill pill until arrival or attacked
local function GithTroopsCanFight(canFight)
    for gith in pairs(GithTroops) do
        Osi.SetCanJoinCombat(gith, canFight)
    end
end

local function GithTroopsArrive()
    SetEventState("GithArrived", true)
    GithTroopsCanFight(1)
    Ext.Timer.WaitFor(100, function()
        Osi.SetHostileAndEnterCombat(Factions.NeutralGith, Factions.AbsoluteUndead, E.GithTroop1, E.DeathShephard)
        Osi.SetHostileAndEnterCombat(Factions.HostileGith, Factions.AbsoluteUndead, E.GithTroop1, E.DeathShephard)
    end)
end

local function GithTroopsMarch()
    Log("Gith troops march on the Death Shepherd")
    GithTroopsCanFight(0)
    MarchIn(GithTroopsCharge, "Sprint", GithTroopsArrive)
end

-- Hit before they finished marching
function CRE.GithTroopsAttacked(defender)
    if GithTroops[UUID(defender)] and GetEventState("MountainMarch") and not GetEventState("GithArrived") and not GetEventState("GithAttacked") then
        SetEventState("GithAttacked", true)
        Log("Gith troops attacked before they got there, they can fight now")
        GithTroopsCanFight(1)
    end
end

-- Gith Troops not sent twice on load
local function MountainArmyMarch()
    if not EncounterOn(2) or GetEventState("MountainMarch") then
        return
    end
    SetEventState("MountainMarch", true)
    Osi.SetOnStage(E.MountainTrigger1, 0)
    Osi.SetOnStage(E.MountainTrigger2, 0)
    GithTroopsMarch()
end

-- Only relevant entities are checked
local BattlefieldStarters = {
    [E.GithTroop1] = true, [E.GithTroop2] = true, [E.GithTroop3] = true, [E.GithTroop4] = true, [E.GithTroop5] = true,
    [E.DeathShephard] = true, [E.DeathShephard2] = true, [E.MountainGhast] = true,
    [E.MountainGhoul1] = true, [E.MountainGhoul2] = true, [E.MountainGhoul3] = true, [E.MountainGhoul4] = true,
}

function CRE.BattlefieldFight(object, combat)
    if BattlefieldStarters[UUID(object)] and EncounterOn(2) and GetEventState("BattlefieldCombat") ~= combat then
        SetEventState("BattlefieldCombat", combat)
    end
end

-- Absolute dudes start shit with the players present in the combat if the gith are dead
local function AbsoluteTarget(combatGuid)
    for _, charge in ipairs(GithTroopsCharge) do
        if Osi.IsDead(charge[1]) == 0 and Osi.CombatGetGuidFor(charge[1]) == combatGuid then
            return charge[1], true
        end
    end
    for _, player in ipairs(Players()) do
        if Osi.IsDead(player) == 0 and Osi.CombatGetGuidFor(player) == combatGuid then
            return player, false
        end
    end
end

local function AbsoluteJoin(combatGuid)
    local target, isGith = AbsoluteTarget(combatGuid)
    if not target then
        Log("Absolute troops arrived but nobody's left fighting")
        return
    end
    if isGith then
        Osi.SetHostileAndEnterCombat(Factions.NeutralGith, Factions.AbsoluteUndead, target, E.AbsoluteTroop1)
        Osi.SetHostileAndEnterCombat(Factions.HostileGith, Factions.AbsoluteUndead, target, E.AbsoluteTroop1)
    else
        local targetFaction = Osi.GetFaction(target) --[[@as FACTION]]
        Osi.SetHostileAndEnterCombat(Factions.AbsoluteUndead, targetFaction, E.AbsoluteTroop1, target)
    end
    Log("Absolute troops join, going for %n", target)
end

-- Absolute Troops join on round 3 of the three way
local function AbsoluteMarch(combatGuid)
    if not EncounterOn(2) or GetEventState("AbsoluteMarch") or combatGuid ~= GetEventState("BattlefieldCombat") then
        return
    end
    SetEventState("AbsoluteMarch", true)
    Log("Absolute troops join on round 3")
    -- Target's picked on arrival, whoever was fighting on round 3 might be dead by then
    MarchIn(AbsoluteTroopsCharge, "Run", function()
        AbsoluteJoin(combatGuid)
    end)
end

-- Saved while either lot was still marching in
local function BattlefieldResume()
    if not EncounterOn(2) then
        return
    end
    -- Gith troops
    if GetEventState("MountainMarch") and not GetEventState("GithArrived") then
        if GetEventState("GithAttacked") then
            GithTroopsArrive()
        else
            Log("Gith troops got saved mid march, sending them again")
            GithTroopsMarch()
        end
    end
    -- Absolute troops
    local combatGuid = GetEventState("BattlefieldCombat")
    if GetEventState("AbsoluteMarch")
        and combatGuid
        and Osi.IsDead(E.AbsoluteTroop1) == 0
        and Osi.IsInCombat(E.AbsoluteTroop1) == 0
        and AbsoluteTarget(combatGuid) then
        Log("Absolute troops got saved mid march, pulling them in")
        AbsoluteJoin(combatGuid)
    end
end

-- Gith march in from either trigger, absolute troops join on round 3
CRE.MountainArmyMarch = MountainArmyMarch
CRE.AbsoluteMarch = AbsoluteMarch

-- ==================================== 3. The darkness encroaches ====================================

function CRE.ShadowKnightDoor()
    Log("Shadow knight comes through the door")
    MoveTo(E.ShadowSpawnDoor, -142.17744445801, 51.1376953125, -142.08139038086, "Walk")
    Osi.SetOnStage(E.MountainTriggerDoor, 0)
end

-- ==================================== 4. Gondola gith ====================================

local GondolaGithSpots = {
    { E.GithGondola1, -50.037498474121, 51.1728515625, -79.485023498535 },
    { E.GithGondola2, -51.25, 51.4482421875, -76.25 },
    { E.GithGondola3, -46.783931732178, 51.2421875, -77.92219543457 },
    { E.GithGondola4, -49.690654754639, 51.1728515625, -74.994194030762 },
    { E.GithGondola5, -46.64875793457, 51.216796875, -75.075157165527 },
}

local GondolaGith = {}
for _, spot in ipairs(GondolaGithSpots) do
    GondolaGith[spot[1]] = true
end

-- Gith won't start combat unless the player attacks them or the gondola docks
local function GondolaGithCanFight(canFight)
    for gith in pairs(GondolaGith) do
        Osi.SetCanJoinCombat(gith, canFight)
    end
end

-- Vanilla's DBs for where the lift's headed and if it's still going
local function GondolaAtTop()
    return #Osi.DB_CRE_Dungeon_ElevatorPosition:Get(nil, E.GondolaTop, "Up") > 0 and #Osi.DB_CRE_Dungeon_ElevatorMoving:Get(nil) == 0
end

-- Prepared before combat so it's present for initiative rolls
local function GondolaPrepared()
    if not GetEventState("GondolaSpotted") then
        return
    end
    SetEventState("GondolaSpotted", nil)
    Log("Gondola gith were spotted, party's prepared")
    PreparedBoost(12)
end

---Gondola Disembark
local function GondolaDisembark()
    if not GetEventState("GondolaRiding") then
        return
    end
    GondolaPrepared()
    Ext.Timer.WaitFor(100, function()
        SetEventState("GondolaRiding", nil)
        SetEventState("GondolaAttacked", nil)
        GondolaGithCanFight(1)
        if not EncounterOn(4) then
            return
        end
        for gith in pairs(GondolaGith) do
            if Osi.IsInCombat(gith) == 1 then
                Log("Gondola's at the top, gith are already fighting so they stay put")
                return
            end
        end
        Log("Gondola's at the top, gith getting off")
        for _, spot in ipairs(GondolaGithSpots) do
            MoveTo(spot[1], spot[2], spot[3], spot[4], "Walk")
        end
    end)
end

-- Hit on the way up, they fight back from the gondola (in reality combat just starts but waits on the gondola finishing its arrival)
function CRE.GondolaAttacked(defender)
    if GetEventState("GondolaRiding") and not GetEventState("GondolaAttacked") and GondolaGith[UUID(defender)] then
        SetEventState("GondolaAttacked", true)
        Log("Gondola gith attacked on the way up, they can fight now")
        GondolaPrepared()
        Ext.Timer.WaitFor(100, function()
            GondolaGithCanFight(1)
        end)
    end
end

function CRE.GondolaDocked(platform, event)
    if event == "CRE_Dungeon_ElevatorMoved" and UUID(platform) == E.GondolaPlatform and #Osi.DB_CRE_Dungeon_ElevatorPosition:Get(nil, E.GondolaTop, "Up") > 0 then
        GondolaDisembark()
    end
end

-- Gondola gith get off once the ferry first goes up, and everyone near the lever gets a roll to spot them
local function GondolaArrives()
    if not EncounterOn(4) or Osi.GetFlag(Flags.GithGondola, Null) == 1 then
        return
    end
    Osi.SetFlag(Flags.GithGondola, Null, 0, 1)
    SetEventState("GondolaRiding", true)
    GondolaGithCanFight(0)
    Log("Ferry went up, gondola gith riding up")
    for _, player in ipairs(PlayersNear(E.GondolaLever, 30)) do
        Log("%n rolls Perception for the gondola gith", player)
        Osi.RequestPassiveRoll(player, E.GithGondola1, "SkillCheckRoll", "Perception", DCs.Act1VeryHard, 0, "GondolaRoll")
    end
end

local FerryActive = UUID(Flags.FerryActive)

function CRE.FerryFlagSet(flag)
    if UUID(flag) == FerryActive then
        GondolaArrives()
    end
end

--Gondola Flag Set
function CRE.GondolaFight(object)
    if GondolaGith[UUID(object)] then
        Log("Gondola gith in combat")
        Osi.SetFlag(Flags.GithGondola, Null, 0, 1)
        GondolaPrepared()
    end
end

function CRE.GondolaRollResult(roller, resultType)
    Log("Gondola roll by %n: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        local userID = Osi.GetReservedUserID(roller) --[[@as integer]]
        Channels.LogToPlayerOverhead:SendToClient(Ext.Loca.GetTranslatedString(Text.GondolaGith), userID)
        SetEventState("GondolaSpotted", true)
    end
end

-- ==================================== 5. Team Trajectile event #2 ====================================

local TrioEscape = { 92.672912597656, -7.9482421875, -12.47047328949 }

function CRE.TrajectileDied(character)
    TrioRunsOff(character, Trio, TrioEscape, Log)
end

-- ==================================== 8. Gish'ra in the Creche ====================================
-- TODO: Redo Perception check system - medium priority (only Gish'Ra left)
-- TODO: Do it like the goblins and drow: everyone rolls once as they walk into the aura, until someone spots her
-- TODO: Needs an MMM_Act1B_Gishra tag in the mod's tags to mark who's already rolled
-- TODO: Pass object through from the MMM_DETECTION_GISHRA listener. Roll against CrecheGishra1, not cause, her aura's on the trigger
-- TODO: Set the flag and turn the trigger off in GishraRollResult when someone spots her, not up front
-- TODO: Maybe a GishraFight on EnteredCombat to stop the rolls, and a Saw ambush like the goblins if nobody spots her

local Gishras = { E.CrecheGishra1, E.CrecheGishra2 }

local function GishraAmbush()
    if Osi.GetFlag(Flags.Gishra, Null) == 1 then
        return
    end
    -- Turn it off first so it can't go again even if something below breaks
    Osi.SetOnStage(E.GishCrechTrigger, 0)
    Osi.SetFlag(Flags.Gishra, Null, 0, 1)
    Log("Gish'ra ambush triggered")
    for _, player in ipairs(PlayersNear(E.GishCrechTrigger, 20)) do
        Log("%n rolls Perception for Gish'ra", player)
        Osi.RequestPassiveRoll(player, E.CrecheGishra1, "", "Perception", DCs.Act1VeryHard, 0, "GishraDetectRoll")
    end
end

CRE.GishraAmbush = GishraAmbush

function CRE.GishraRollResult(roller, resultType)
    Log("Gish'ra roll by %n: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        local userID = Osi.GetReservedUserID(roller) --[[@as integer]]
        Channels.LogToPlayerOverhead:SendToClient(Ext.Loca.GetTranslatedString(Text.GishraEyes), userID)
        PreparedBoost(12)
        for _, gishra in ipairs(Gishras) do
            Osi.RemoveStatus(gishra, "INVISIBLE", "")
        end
    end
end

-- ==================================== 9. Spiritual weapons ====================================

local SpiritualWeapons = { E.SpiritualMonestary1, E.SpiritualMonestary2, E.SpiritualMonestary3, E.SpiritualMonestary4 }
local LathanderPoof    = "b21ec9bd-5f35-446e-cc8f-5458962c118e"

--Lathander Stealing Summon Spiritweapons
local function LathanderStealing()
    Log("Blood of Lathander stolen, spiritual weapons summoned")
    for _, player in ipairs(Players()) do
        Notify(player, Text.LathanderTheft)
    end
    Ext.Timer.WaitFor(2000, function()
        Osi.PlayEffectAtPosition(LathanderPoof, 74, 23.5, 72, 10)
        for _, weapon in ipairs(SpiritualWeapons) do
            Osi.SetOnStage(weapon, 1)
        end
    end)
end

-- Try to steal the Blood of Lathander and find out
function CRE.LathanderRoll(rollsubject, resultType, isActiveRoll)
    --Stealing Blood of Lathander thing
    if UUID(rollsubject) == E.WeaponsPuzzleDoor and
        resultType == 1 and
        isActiveRoll == 1 and
        EncounterOn(9) and
        NeverAppeared(E.SpiritualMonestary1) then
        LathanderStealing()
    end
end

-- They vanish when killed
function CRE.SpiritualWeaponDied(character)
    local uuid = UUID(character)
    for _, weapon in ipairs(SpiritualWeapons) do
        if uuid == weapon then
            Osi.PlayEffect(weapon, LathanderPoof, "", 2)
            Osi.SetOnStage(weapon, 0)
        end
    end
end

-- ==================================== 10. Gith prisoners ====================================

local GithPrisoners = { E.Prisoner1, E.Prisoner2, E.Prisoner3 }

local CheckpointGith = { E.CrecheCheckpoint, E.CheckpointRaider, E.CheckpointArdent, E.CheckpointWarrior }

-- Only relevant entities are checked
local PrisonBreakers = {
    [E.CrecheCheckpoint] = true, [E.CheckpointRaider] = true, [E.CheckpointArdent] = true, [E.CheckpointWarrior] = true,
    [E.Prisoner1] = true, [E.Prisoner2] = true, [E.Prisoner3] = true,
}

local function PrisonBreakPending()
    return not GetEventState("PrisonBreak") and EncounterOn(10)
end

-- If the gith are chill and the prisoners are attacked the gith will help you kill them
-- TODO: Gith should be unhappy with this, temporary hostile and shit, or at the very least have dead body loot be stealing?
local function GithPrisonBreak()
    -- Any living checkpoint gith will do, so it still counts if the main guard gets nuked before combat
    local gith
    for _, character in ipairs(CheckpointGith) do
        if Osi.IsDead(character) == 0 then
            gith = character
            break
        end
    end
    if not gith then
        return
    end
    SetEventState("PrisonBreak", true)
    Log("Checkpoint fight, gith prisoners break out")
    for _, prisoner in ipairs(GithPrisoners) do
        Osi.SetFaction(prisoner, Factions.AbsoluteUndead)
    end
    Ext.Timer.WaitFor(100, function()
        for _, prisoner in ipairs(GithPrisoners) do
            Osi.SetHostileAndEnterCombat(Factions.AbsoluteUndead, Factions.NeutralGith, prisoner, gith)
        end
    end)
    SpeakOverhead(E.Prisoner1, "MMM_CRECHEPRISONBREAK")
end

function CRE.PrisonBreakFight(object)
    if PrisonBreakers[UUID(object)] and PrisonBreakPending() then
        GithPrisonBreak()
    end
end

-- 10 ticked on while one of them's already fighting
local function PrisonBreakResume()
    if not PrisonBreakPending() then
        return
    end
    for character in pairs(PrisonBreakers) do
        if Osi.IsInCombat(character) == 1 then
            GithPrisonBreak()
            return
        end
    end
end

-- ==================================== 11. Mad Hand sorcerer ====================================

-- One random pun on each of her turns, no repeats till she's said them all. The extra hands line gets its own turn on round 2
local MadHandPunLines = { "MMM_HANDPUN1", "MMM_HANDPUN2", "MMM_HANDPUN3", "MMM_HANDPUN4", "MMM_HANDPUN5", "MMM_HANDPUN6" }
local MadHandPunsLeft = {}

-- The hands running about are in Common/Patrols.lua

local ExtraHands = { E.MadHand6, E.MadHand7, E.MadHand8 }

--Summon more hands
local function MadHandSummon()
    for _, hand in ipairs(ExtraHands) do
        Osi.SetOnStage(hand, 1)
    end
end

-- Mad hand puns
local function MadHandPunRound(combatGuid, round)
    if Osi.CombatGetGuidFor(E.MadHandSorc) ~= combatGuid then
        return
    end
    -- No extra hands if she joins the ongoing three way because it's massive as is
    if round == 1 then
        running.MadHandFromStart = true
    elseif round == 2 and running.MadHandFromStart then
        running.MoreHands = true
    end
end

CRE.MadHandPunRound = MadHandPunRound

function CRE.MadHandTurn(object)
    if UUID(object) ~= E.MadHandSorc then
        return
    end
    if running.MoreHands then
        running.MoreHands = nil
        Log("Mad Hand calls in more hands")
        SpeakOverhead(E.MadHandSorc, "MMM_20MOREHANDS")
        Ext.Timer.WaitFor(3000, MadHandSummon)
        return
    end
    if #MadHandPunsLeft == 0 then
        for i, line in ipairs(MadHandPunLines) do
            MadHandPunsLeft[i] = line
        end
    end
    local line = table.remove(MadHandPunsLeft, Ext.Math.Random(1, #MadHandPunsLeft))
    Log("Mad Hand's turn: %s, %s left", line, #MadHandPunsLeft)
    SpeakOverhead(E.MadHandSorc, line)
end

-- ==================================== 12. Dawnmaster Vaseid ====================================

local DawnmasterTally      = 0
local DawnmasterRollResult = 0

-- Each thing he judges you on and what it adds to the tally
local DawnmasterJudgements = {
    { "Zevlor", 1, function() return Osi.IsDead(E.Zevlor) == 1 end },
    { "Kagha", 1, function() return Osi.IsDead(E.Kagha) == 1 end },
    { "Gale Hand", 1, function() return Osi.GetFlag(Flags.HackedGale, Osi.GetHostCharacter()) == 1 end },
    { "Paralyzed Girl", -1, function() return Osi.GetFlag(Flags.TieflingHealed, E.ParalysedTiefling) == 1 end },
    { "Barcus", 1, function() return Osi.IsDead(E.Barcus) == 1 end },
    { "Arabella", 1, function() return Osi.IsDead(E.Arabella) == 1 end },
    { "Alfira", 1, function() return Osi.GetFlag(Flags.AlfiraDefeated, Osi.GetHostCharacter()) == 1 end },
    { "Priestess Gut", 1, function() return Osi.IsDead(E.PriestessGut) == 0 end },
    { "Dror Ragzlin", 1, function() return Osi.IsDead(E.DrorRagzlin) == 0 end },
    { "Hag, Mayrina died", 1, function() return Osi.GetFlag(Flags.MayrinaDied, Osi.GetHostCharacter()) == 1 end },
    { "Hag, Mayrina taken", 1, function() return Osi.GetFlag(Flags.HagTookMother, Osi.GetHostCharacter()) == 1 end },
    { "Gith peaceful", -1, function()
        local host = Osi.GetHostCharacter() --[[@as CHARACTER]]
        return Osi.QuestUpdateIsUnlocked(host, "ORI_Avatar_Laezel", "ResolvedPeaceCreche") == 1
    end },
    { "Myconids", 1, function() return Osi.IsDead(E.MyconidSovereign) == 1 end },
    { "Noblestalk", 1, function() return Osi.GetFlag(Flags.AteMushroom, Osi.GetHostCharacter()) == 1 end },
    { "Nere", 1, function() return Osi.GetFlag(Flags.SidedDrow, Osi.GetHostCharacter()) == 1 end },
    { "Gith egg", 1, function() return Osi.GetFlag(Flags.GaveGithEgg, Osi.GetHostCharacter()) == 1 end },
    { "Stole key", 3, function() return Osi.IsDead(E.SpiritualMonestary1) == 1 end },
}

--Dawnmaster Check
local function DawnmasterCheck()
    for _, judgement in ipairs(DawnmasterJudgements) do
        if judgement[3]() then
            DawnmasterTally = DawnmasterTally + judgement[2]
            Log("Dawnmaster: %s, tally now %s", judgement[1], DawnmasterTally)
        end
    end
    --Tally all
    Ext.Timer.WaitFor(100, function()
        Log("Dawnmaster tally: %s, 4 or more and he fights", DawnmasterTally)
        local unworthy = DawnmasterTally >= 4
        Ext.Timer.WaitFor(100, function()
            -- Everyone gets told, but the verdict only happens once
            for _, player in ipairs(Players()) do
                Notify(player, unworthy and Text.DawnmasterUnworthy or Text.DawnmasterWorthy)
            end
            if unworthy then
                Ext.Timer.WaitFor(2000, function()
                    Osi.SetFaction(E.Dawnmaster, Factions.Evil)
                    Osi.SetHostileAndEnterCombat(Factions.Evil, Factions.Player, E.Dawnmaster, Osi.GetHostCharacter())
                end)
            else
                Ext.Timer.WaitFor(1000, function()
                    Osi.PlayEffect(E.Dawnmaster, LathanderPoof, "", 2)
                    Osi.SetOnStage(E.Dawnmaster, 0)
                    Osi.ApplyStatus(E.Dawnmaster, "PEACEFUL_RESOLUTION_XP", -1, 1, Osi.GetHostCharacter())
                end)
            end
        end)
    end)
end

-- His two big calls on Lathander. Pass the Arcana roll and you get a warning status and a marker on where it'll land
local DawnmasterStrikes = {
    { spell = "MMM_Target_FlameStrike_Lathander", warning = "MMM_DAWNMASTERFLAMESTRIKE", marker = "MMM_DAWNMASTER_TARGETINGF" },
    { spell = "MMM_Zone_Sunbeam_Lathander",       warning = "MMM_DAWNMASTERSUNBEAM",     marker = "MMM_DAWNMASTER_TARGETINGS" },
}
local TargetingHelper = "Helper_Invisible_A_4cc75168-a81e-4a5c-85cd-1bab8d7bb641"

--Dawnmaster Execution
local function DawnmasterExecution()
    local strike
    Log("Dawnmaster strikes, %s Arcana passes", DawnmasterRollResult)
    local warned = DawnmasterRollResult >= 1
    local pick = DawnmasterStrikes[Ext.Math.Random(1, #DawnmasterStrikes)]
    Osi.ApplyStatus(E.Dawnmaster, warned and pick.warning or "MMM_DAWNMASTERGENERIC", -1, 1, E.Dawnmaster)
    if warned then
        for _, player in ipairs(Players()) do
            if Osi.IsDead(player) == 0 then
                Osi.CreateAtObject(TargetingHelper, player, 0, 0, pick.marker, 1)
            end
        end
    end
    -- Aims at the first living party member within 50m
    for _, player in ipairs(PlayersNear(E.Dawnmaster, 50)) do
        if Osi.IsDead(player) == 0 then
            local x, y, z = Osi.GetPosition(player)
            strike = { spell = pick.spell, x = x, y = y, z = z }
            break
        end
    end
    SetEventState("DawnmasterStrike", strike)
end

-- Judges you when you walk in, and calls on Lathander at half HP
function CRE.DawnmasterTrigger()
    if running.DawnmasterJudged then
        return
    end
    running.DawnmasterJudged = true
    Log("Walked in on the Dawnmaster, judging")
    DawnmasterCheck()
    -- print("Entered dawnmaster checker")
    Osi.RemoveStatus(E.Dawnmaster, "MMM_DETECTION_DAWNMASTER_AURA", "")
end

function CRE.DawnmasterTurn(object)
    if UUID(object) ~= E.Dawnmaster then
        return
    end
    local hp, called = Osi.GetHitpoints(E.Dawnmaster), GetEventState("DawnmasterCalled")
    Log("Dawnmaster's turn: %s HP, called on Lathander: %s", hp, called or false)
    if hp <= 200 and not called then
        local rollers = {}
        for _, player in ipairs(PlayersNear(E.Dawnmaster, 30)) do
            if Osi.IsDead(player) == 0 then
                rollers[#rollers + 1] = player
            end
        end
        -- Nobody within 30m means nobody rolls, and the strike only gets set up from a roll.
        -- So don't save it as called yet, he tries again next turn.
        if #rollers == 0 then
            Log("No one in range to roll. Trying again next turn")
            return
        end
        SetEventState("DawnmasterCalled", true)
        Log("Dawnmaster at half HP, calling on Lathander")
        Osi.ApplyStatus(E.Dawnmaster, "MMM_LATHANDERSBLESSING", 12, 1, E.Dawnmaster)
        for _, player in ipairs(rollers) do
            Osi.RequestPassiveRoll(player, E.Dawnmaster, "", "Arcana", DCs.Act1Challenging, 0, "DawnmasterRoll")
        end
    end
end

function CRE.DawnmasterRollResult(resultType)
    Log("Dawnmaster roll: %s", resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        DawnmasterRollResult = DawnmasterRollResult + 1;
    end
    -- Everyone in range rolls, but he only strikes once
    if running.DawnmasterStrike then
        return
    end
    running.DawnmasterStrike = true
    Ext.Timer.WaitFor(100, DawnmasterExecution)
end

local function DeleteDawnmasterHelpers()
    local helpers = GetEventState("DawnmasterHelpers")
    if not helpers then
        return
    end
    Log("Dawnmaster: deleting %s targeting helper(s)", #helpers)
    for _, helper in ipairs(helpers) do
        Osi.RequestDelete(helper)
    end
    SetEventState("DawnmasterHelpers", nil)
end

function CRE.DawnmasterStrike(object)
    if UUID(object) ~= E.Dawnmaster then
        return
    end
    local strike = GetEventState("DawnmasterStrike")
    if strike then
        Log("Dawnmaster casts %s", strike.spell)
        Osi.UseSpellAtPosition(E.Dawnmaster, strike.spell, strike.x, strike.y, strike.z, 1)
        SetEventState("DawnmasterStrike", nil)
    end
    DeleteDawnmasterHelpers()
end

local function AddDawnmasterHelper(object)
    local helpers = GetEventState("DawnmasterHelpers") or {}
    table.insert(helpers, object)
    SetEventState("DawnmasterHelpers", helpers)
end

function CRE.DawnmasterTargeting(object, event)
    if event == "MMM_DAWNMASTER_TARGETINGF" then
        Log("Flame Strike targeting helper placed: %n", object)
        Osi.ApplyStatus(object, "MMM_AVOIDFLAMESTRIKE", -1, 1, Null)
        AddDawnmasterHelper(object)
    end
    if event == "MMM_DAWNMASTER_TARGETINGS" then
        Log("Sunbeam targeting helper placed: %n", object)
        Osi.ApplyStatus(object, "MMM_AVOIDSUNBEAM", -1, 1, Null)
        AddDawnmasterHelper(object)
    end
end

function CRE.DawnmasterDied(character)
    if UUID(character) == E.Dawnmaster then
        Log("Dawnmaster died")
        Osi.PlayEffect(E.Dawnmaster, LathanderPoof, "", 2)
        Osi.SetOnStage(E.Dawnmaster, 0)
        SetEventState("DawnmasterStrike", nil)
        DeleteDawnmasterHelpers()
    end
end

-- ==================================== Events ====================================

local function ResumeInterruptedEvents()
    -- Gith and Absolute troops: held back or saved while they were marching in
    BattlefieldResume()
    -- Gondola gith: saved after it got to the top but before they got off
    if GetEventState("GondolaRiding") and GondolaAtTop() then
        GondolaDisembark()
    elseif GetEventState("GondolaRiding") then
        -- Saved mid-ride, check for if they were attacked by players
        GondolaGithCanFight(GetEventState("GondolaAttacked") and 1 or 0)
    end
    -- Team Trajectile: saved mid run-off
    TrioResume(Trio, TrioEscape, Log)
    PrisonBreakResume()
end


-- ==================================== Listeners ====================================

function CRE.OnEnteredCombat(object, combat)
    CRE.MountainChickenFight(object)      -- 1
    CRE.BattlefieldFight(object, combat)  -- 2
    CRE.GondolaFight(object)              -- 4
    CRE.PrisonBreakFight(object)          -- 10
end

function CRE.OnAttackedBy(defender)
    CRE.GithTroopsAttacked(defender) -- 2
    CRE.GondolaAttacked(defender)    -- 4
end

function CRE.OnCombatRoundStarted(combatGuid, round)
    if round == 3 then
        CRE.AbsoluteMarch(combatGuid) -- 2
    end
    CRE.MadHandPunRound(combatGuid, round) -- 11
end

function CRE.OnTurnStarted(object)
    CRE.MadHandTurn(object)    -- 11
    CRE.DawnmasterTurn(object) -- 12
end

function CRE.OnTurnStartedAfter(object)
    CRE.DawnmasterStrike(object) -- 12
end

function CRE.OnDied(character)
    CRE.TrajectileDied(character)      -- 5
    CRE.SpiritualWeaponDied(character) -- 9
    CRE.DawnmasterDied(character)      -- 12
end

---@type table<string, fun(object: string, cause: string)>
local StatusHandlers = {
    MMM_DETECTION_MOUNTAINBATTLEFIELD  = function() CRE.MountainArmyMarch() end, -- 2
    MMM_DETECTION_MOUNTAINBATTLEFIELD2 = function() CRE.MountainArmyMarch() end,
    MMM_DETECTION_MOUNTAINSHADOWCURSED = function() CRE.ShadowKnightDoor() end,  -- 3
    MMM_DETECTION_GISHRA               = function() CRE.GishraAmbush() end,      -- 8
    MMM_DETECTION_DAWNMASTER           = function() CRE.DawnmasterTrigger() end, -- 12
}

function CRE.OnStatusApplied(object, status, cause)
    local handler = StatusHandlers[status]
    if handler then
        handler(object, cause)
    end
end

local RollHandlers = {
    GondolaRoll      = function(roller, resultType) CRE.GondolaRollResult(roller, resultType) end, -- 4
    GishraDetectRoll = function(roller, resultType) CRE.GishraRollResult(roller, resultType) end, -- 8
    DawnmasterRoll   = function(_, resultType) CRE.DawnmasterRollResult(resultType) end,          -- 12
}

function CRE.OnRollResult(eventName, roller, rollsubject, resultType, isActiveRoll)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end

    -- Vanilla roll on the hidden door, so it's matched on what was rolled against rather than the name
    CRE.LathanderRoll(rollsubject, resultType, isActiveRoll) -- 9
end

function CRE.OnFlagSet(flag)
    CRE.FerryFlagSet(flag) -- 4
end

function CRE.OnPlatformMovementFinished(platform, event)
    CRE.GondolaDocked(platform, event) -- 4
end

function CRE.OnEntityEvent(object, event)
    CRE.DawnmasterTargeting(object, event) -- 12
end

-- ==================================== Load ====================================

function CRE.Load()
    if Osi.GetFlag(Flags.InitiateAct1b, Null) == 0 then
        Osi.SetFlag(Flags.InitiateAct1b, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonstersCreche()
        RemoveItemsCreche()
    end
    ModifyMonstersCreche()
    HostileGith()
    ChickenEvents()
    -- Pick up anything a save cut off halfway
    ResumeInterruptedEvents()
end

-- MCM setting saved mid-level
function CRE.OnSettingSaved(settingId)
    ModifyMonstersCreche()
    ChickenEvents()
    if settingId == "CRE_10" then
        PrisonBreakResume()
    end
end

-- ==================================== Return ====================================

return CRE
