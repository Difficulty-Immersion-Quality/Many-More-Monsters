-- ==================================== Helpers ====================================

local Null = "NULL_00000000-0000-0000-0000-000000000000"

--Factions
local FNeutralGith = "a51f68a3-e53a-4784-ba02-8d465b781646"
local FHostileGith = "ae4c996b-5040-4c68-b682-0314e0334d35"
local FAbsoluteUndead = "60749034-59cb-4551-b5ea-07d1edd617a9"
local FOrpheusGish = "ACT2B_INT_Orpheus_ad62a159-c6fb-43ae-a682-63c139905874"
local FCrecheCP = "Act1B_CRE_Gith_MainCheckpoint_a51f68a3-e53a-4784-ba02-8d465b781646"
local FNeutral = "cfb709b3-220f-9682-bcfb-6f0d8837462e"

--Flags
local InitiateAct1b = "MMM_Act1b_Initiate_5594262e-ed7c-4a3d-b3aa-a6705c1f73e5"
local GithGondolaFlag = "MMM_Act1B_Gondola_40af7e2b-7d22-41bd-b1f9-2747e1be37fb"
local GishraFlag = "MMM_Act1B_Gishra_73aa2d9f-1be8-43b9-ae8b-3df2437cba4b"
local Act1AdamFlag = "MMM_Act1_Adam_f050757b-cfae-4301-a745-dcb73d4b6de7"
local Act1LiamFlag = "MMM_Act1_Liam_88ad30aa-c051-403b-914b-47b3ddd5da53"
local Act1MikeFlag = "MMM_Act1_Mike_ab0233fc-f112-4778-8dd7-da9cad510a63"
local Act1bAdamFlag = "MMM_Act1b_Adam_f5986888-456d-4b43-acdd-5a964397d1b5"
local Act1bLiamFlag = "MMM_Act1b_Liam_2a947065-d6c4-4497-906b-eefd01403341"
local Act1bMikeFlag = "MMM_Act1b_Mike_e0c88f29-8176-4b2c-ab41-412607a99ed0"

local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local E = Encounters.Level("CRE")
local ApplyStatus_SpeakOverhead = Helpers.SpeakOverhead
local UUID = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead = Helpers.CountDead
local AllDead = Helpers.AllDead
local InList = Helpers.InList
local Log = Helpers.Logger("CRE")

local CRE = {}
local running = {}

-- ==================================== Stuff ====================================

--Everything to run on load
local function InitiateMonstersCreche()
    Osi.SetOnStage(E.SpiritualMonestary1, 0)
    Osi.SetOnStage(E.SpiritualMonestary2, 0)
    Osi.SetOnStage(E.SpiritualMonestary3, 0)
    Osi.SetOnStage(E.SpiritualMonestary4, 0)
    Osi.SetOnStage(E.MadHand6, 0)
    Osi.SetOnStage(E.MadHand7, 0)
    Osi.SetOnStage(E.MadHand8, 0)
end

local function ModifyMonstersCreche()
    if Osi.GetFlag(Act1AdamFlag, Null) == 1 and
        Osi.GetFlag(Act1MikeFlag, Null) == 1 and
        Osi.GetFlag(Act1LiamFlag, Null) == 1 and
        Osi.GetFlag(Act1bAdamFlag, Null) == 0 and
        Osi.GetFlag(Act1bLiamFlag, Null) == 0 and
        Osi.GetFlag(Act1bMikeFlag, Null) == 0 then
        Osi.SetOnStage(E.Adam1b, 1)
        Osi.SetOnStage(E.Mike1b, 1)
        Osi.SetOnStage(E.Liam1b, 1)
    else
        Osi.SetOnStage(E.Adam1b, 0)
        Osi.SetOnStage(E.Mike1b, 0)
        Osi.SetOnStage(E.Liam1b, 0)
    end
end

--if anything needs to be removed
local function RemoveItemsCreche()
    Osi.SetOnStage(E.MountainMine1, 0)
    Osi.SetOnStage(E.MountainMine2, 0)
    Osi.SetOnStage(E.MountainMine3, 0)
    Osi.SetOnStage(E.MountainMine4, 0)
    Osi.SetOnStage(E.MountainMine5, 0)
    Osi.SetOnStage(E.MountainMine6, 0)
end

--If Gith are hostile
local function HostileGith()
    if (Osi.QuestUpdateIsUnlocked(Osi.GetHostCharacter(), "ORI_Avatar_Laezel", "ResolvedPeaceCreche") == 0) then
        Log("Gith are hostile, switching factions")
        Osi.SetFaction(E.GithTroop1, FHostileGith)
        Osi.SetFaction(E.GithTroop2, FHostileGith)
        Osi.SetFaction(E.GithTroop3, FHostileGith)
        Osi.SetFaction(E.GithTroop4, FHostileGith)
        Osi.SetFaction(E.GithTroop5, FHostileGith)
        Osi.SetFaction(E.GithGondola1, FHostileGith)
        Osi.SetFaction(E.GithGondola2, FHostileGith)
        Osi.SetFaction(E.GithGondola3, FHostileGith)
        Osi.SetFaction(E.GithGondola4, FHostileGith)
        Osi.SetFaction(E.GithGondola5, FHostileGith)
        Osi.SetFaction(E.GithCathGuard1, FHostileGith)
        Osi.SetFaction(E.GithCathGuard2, FHostileGith)
        Osi.SetFaction(E.GithCathGuard3, FHostileGith)
        Osi.SetFaction(E.GithCathGuard4, FHostileGith)
        Osi.SetFaction(E.GithCathGuard5, FHostileGith)
    end
end

-- ==================================== 1. Mountain goblins ====================================

--Chicken Event 2
local function MountainChickenSoccer()
    if MountainChickenTracker == 0 and
        Osi.IsDead(E.MountainGob1) == 0 and
        Osi.IsDead(E.MountainChicken) == 0 then
        Ext.Timer.WaitFor(1000, function()
            local ChickenLottery = Ext.Utils.Random(1, 6)
            if ChickenLottery == 1 then
                Osi.CharacterMoveToPosition(E.MountainChicken, -89.75, 67.1611328125, -195.75, "Sprint", "", 0)
                MountainChickenSoccer()
                Ext.Timer.WaitFor(600, function()
                    Osi.PlayAnimation(E.MountainGob4, "CMBT_Melee_RHand_01_Attack_f4ac302b-1569-404f-bd52-1fe443e265df", "")
                end)
            elseif ChickenLottery == 2 then
                Osi.CharacterMoveToPosition(E.MountainChicken, -88.25, 67.1611328125, -196.75, "Sprint", "", 0)
                MountainChickenSoccer()
                Ext.Timer.WaitFor(600, function()
                    Osi.PlayAnimation(E.MountainGob3, "CMBT_Melee_RHand_01_Attack_f4ac302b-1569-404f-bd52-1fe443e265df", "")
                end)
            elseif ChickenLottery == 3 then
                Osi.CharacterMoveToPosition(E.MountainChicken, -90.25, 67.162109375, -198.75, "Sprint", "", 0)
                MountainChickenSoccer()
                Ext.Timer.WaitFor(600, function()
                    Osi.PlayAnimation(E.MountainGob1, "CMBT_Melee_RHand_01_Attack_f4ac302b-1569-404f-bd52-1fe443e265df", "")
                end)
            elseif ChickenLottery == 4 then
                Osi.CharacterMoveToPosition(E.MountainChicken, -91.863105773926, 67.162109375, -199.76995849609, "Sprint",
                    "", 0)
                MountainChickenSoccer()
                Ext.Timer.WaitFor(600, function()
                    Osi.PlayAnimation(E.MountainGob5, "CMBT_Melee_RHand_01_Attack_f4ac302b-1569-404f-bd52-1fe443e265df", "")
                end)
            elseif ChickenLottery == 5 then
                Osi.CharacterMoveToPosition(E.MountainChicken, -92.75, 67.2587890625, -198.75, "Sprint", "", 0)
                MountainChickenSoccer()
                Ext.Timer.WaitFor(600, function()
                    Osi.PlayAnimation(E.MountainGob2, "CMBT_Melee_RHand_01_Attack_f4ac302b-1569-404f-bd52-1fe443e265df", "")
                end)
            elseif ChickenLottery == 6 then
                Osi.CharacterMoveToPosition(E.MountainChicken, -91.75, 67.169921875, -196.75, "Sprint", "", 0)
                MountainChickenSoccer()
            end
        end)
    elseif MountainChickenTracker == 1 then
        return
    end
end

--Chicken Kill Timer
local function ChickenKillTimer()
    if Osi.IsDead(E.MountainGob1) == 0 then
        Ext.Timer.WaitFor(1800000, function()
            if Osi.IsDead(E.MountainGob1) == 0 then
                Osi.ApplyDamage(E.MountainChicken, 40, "Piercing", E.MountainGob1)
            end
        end)
    end
end

-- The chicken bolts once they're in a fight
function CRE.MountainChickenFight(object)
    if UUID(object) == UUID(E.MountainGob1) then
        MountainChickenTracker = MountainChickenTracker + 1;
        Log("Mountain goblins in combat, chicken bolts")
        Osi.CharacterMoveToPosition(E.MountainChicken, -103.09066009521, 67.4404296875, -203.5530090332, "Sprint", "", 0)
        Ext.Timer.WaitFor(3000, function()
            Osi.SetOnStage(E.MountainChicken, 0)
        end)
    end
end

-- ==================================== 2. Three-way battlefield ====================================

--Gith Troops, either trigger starts it
local function MountainArmyMarch()
    if running.MountainMarch then
        return
    end
    running.MountainMarch = true
    Log("Gith troops march on the Death Shepherd")
    Osi.SetOnStage(E.MountainTrigger1, 0)
    Osi.SetOnStage(E.MountainTrigger2, 0)
    Osi.CharacterMoveToPosition(E.GithTroop1, -75.302528381348, 60.90625, -113.02704620361, "Sprint", "", 0)
    Osi.CharacterMoveToPosition(E.GithTroop2, -76.977813720703, 61.296875, -114.75482177734, "Sprint", "", 0)
    Osi.CharacterMoveToPosition(E.GithTroop3, -76.75, 61.6982421875, -111.25, "Sprint", "", 0)
    Osi.CharacterMoveToPosition(E.GithTroop4, -73.935775756836, 60.646484375, -111.71125030518, "Sprint", "", 0)
    Osi.CharacterMoveToPosition(E.GithTroop5, -72.959915161133, 60.1796875, -116.07563781738, "Sprint", "", 0)
    Ext.Timer.WaitFor(2000, function()
        Osi.SetHostileAndEnterCombat(FNeutralGith, FAbsoluteUndead, E.GithTroop1, E.DeathShephard)
        Osi.SetHostileAndEnterCombat(FHostileGith, FAbsoluteUndead, E.GithTroop1, E.DeathShephard)
    end)
end

--Absolute Troops join on round 3 of the Death Shepherd fight
local function AbsoluteMarch()
    if running.AbsoluteMarch or Osi.IsInCombat(E.DeathShephard) == 0 then
        return
    end
    running.AbsoluteMarch = true
    Log("Absolute troops join on round 3")
    Osi.CharacterMoveToPosition(E.AbsoluteTroop1, -91.041519165039, 65.4560546875, -119.41915893555, "Run", "", 0)
    Osi.CharacterMoveToPosition(E.AbsoluteTroop2, -90.889595031738, 65.4453125, -114.77012634277, "Run", "", 0)
    Osi.CharacterMoveToPosition(E.AbsoluteTroop3, -89.532600402832, 65.25390625, -116.68051147461, "Run", "", 0)
    Ext.Timer.WaitFor(3000, function()
        Osi.SetHostileAndEnterCombat(FNeutralGith, FAbsoluteUndead, E.GithTroop1, E.AbsoluteTroop1)
        Osi.SetHostileAndEnterCombat(FHostileGith, FAbsoluteUndead, E.GithTroop1, E.AbsoluteTroop1)
    end)
end

-- Gith march in from either trigger, absolute troops join on round 3
CRE.MountainArmyMarch = MountainArmyMarch
CRE.AbsoluteMarch = AbsoluteMarch

-- ==================================== 3. The darkness encroaches ====================================

function CRE.ShadowKnightDoor()
    Log("Shadow knight comes through the door")
    Osi.CharacterMoveToPosition(E.ShadowSpawnDoor, -142.17744445801, 51.1376953125, -142.08139038086, "Walk", "", 0)
    Osi.SetOnStage(E.MountainTriggerDoor, 0)
end

-- ==================================== 4. Gondola gith ====================================

---Gondola Disembark
-- Started from the ferry flag, and again on load if a save cut it off. Walking to where they already are does nothing
local function GondolaDisembark()
    Ext.Timer.WaitFor(19000, function()
        if Osi.IsInCombat(E.GithGondola1) == 0 then
            Osi.CharacterMoveToPosition(E.GithGondola1, -50.037498474121, 51.1728515625, -79.485023498535, "Walk", "", 0)
            Osi.CharacterMoveToPosition(E.GithGondola2, -51.25, 51.4482421875, -76.25, "Walk", "", 0)
            Osi.CharacterMoveToPosition(E.GithGondola3, -46.783931732178, 51.2421875, -77.92219543457, "Walk", "", 0)
            Osi.CharacterMoveToPosition(E.GithGondola4, -49.690654754639, 51.1728515625, -74.994194030762, "Walk", "", 0)
            Osi.CharacterMoveToPosition(E.GithGondola5, -46.64875793457, 51.216796875, -75.075157165527, "Walk", "", 0)
        elseif Osi.IsInCombat(E.GithGondola1) == 1 then
            return
        end
    end)
end

-- The vanilla flag for the gondola going up
local FerryActiveFlag = "CRE_Exterior_State_FerryActive_6d076322-51c2-461f-bf29-8b44e4dca804"

-- Gondola gith get off once the ferry first goes up, and the host gets a roll to spot them
local function GondolaArrives()
    if Osi.GetFlag(GithGondolaFlag, Null) == 1 then
        return
    end
    Osi.SetFlag(GithGondolaFlag, Null, 0, 1)
    GondolaDisembark()
    Log("Ferry went up, gondola gith getting off")
    Ext.Timer.WaitFor(9000, function()
        Osi.RequestPassiveRoll(Osi.GetHostCharacter(), E.GithGondola1, "SkillCheckRoll", "Perception",
            "Act1_VeryHard_8986db4d-09af-46ee-9781-ac88ec10fa0e", 0, "GondolaRoll")
    end)
end

function CRE.FerryFlagSet(flag)
    if UUID(flag) == UUID(FerryActiveFlag) then
        GondolaArrives()
    end
end

--Gondola Flag Set
function CRE.GondolaFight(object)
    if UUID(object) == UUID(E.GithGondola1) then
        Log("Gondola gith in combat")
        Osi.SetFlag(GithGondolaFlag, Null, 0, 1)
    end
end

function CRE.GondolaRollResult(resultType)
    Log("Gondola roll: %s", resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        -- "There are Gith on that Gondola! Prepare yourselves!""
        Channels.LogToPlayerOverhead:Broadcast(Osi.ResolveTranslatedString("hb8227ba6g2f82g424dga330gb3817681a77a"))
        PreparedBoost(30)
    end
end

-- ==================================== 5. Team Trajectile event #2 ====================================

-- They get knocked down, get back up and run for it
function CRE.TrajectileDied(character)
    if UUID(character) == UUID(E.Adam1b) then
        Osi.SetFlag(Act1bAdamFlag, Null, 0, 1)
        Log("Team Trajectile: Adam goes down and runs for it")
        Osi.SetCanFight(E.Adam1b, 0)
        Osi.Resurrect(E.Adam1b, "", 0)
        Osi.AddBoosts(E.Adam1b, "Invulnerable", "", E.Adam1b)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Adam1b, 92.672912597656, -7.9482421875, -12.47047328949, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Adam1b, "MMM_ADAMRUNAWAY1")
            Osi.ApplyStatus(E.Adam1b, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Adam1b, 92.672912597656, -7.9482421875, -12.47047328949, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Adam1b, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Adam1b, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Liam1b) then
        Osi.SetFlag(Act1bLiamFlag, Null, 0, 1)
        Log("Team Trajectile: Liam goes down and runs for it")
        Osi.SetCanFight(E.Liam1b, 0)
        Osi.Resurrect(E.Liam1b, "", 0)
        Osi.AddBoosts(E.Liam1b, "Invulnerable", "", E.Liam1b)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Liam1b, 92.672912597656, -7.9482421875, -12.47047328949, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Liam1b, "MMM_LIAMRUNAWAY1")
            Osi.ApplyStatus(E.Liam1b, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Liam1b, 92.672912597656, -7.9482421875, -12.47047328949, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Liam1b, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Liam1b, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Mike1b) then
        Osi.SetFlag(Act1bMikeFlag, Null, 0, 1)
        Log("Team Trajectile: Mike goes down and runs for it")
        Osi.SetCanFight(E.Mike1b, 0)
        Osi.Resurrect(E.Mike1b, "", 0)
        Osi.AddBoosts(E.Mike1b, "Invulnerable", "", E.Mike1b)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Mike1b, 92.672912597656, -7.9482421875, -12.47047328949, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Mike1b, "MMM_MIKERUNAWAY1")
            Osi.ApplyStatus(E.Mike1b, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Mike1b, 92.672912597656, -7.9482421875, -12.47047328949, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Mike1b, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Mike1b, 0)
                    end)
                end)
            end)
        end)
    end
end

-- ==================================== 8. Gish'ra in the Creche ====================================
-- TODO: Redo Perception check system - medium priority (only Gish'Ra left)
-- TODO: Do it like the goblins and drow: everyone rolls once as they walk into the aura, until someone spots her
-- TODO: Needs an MMM_Act1B_Gishra tag in the mod's tags to mark who's already rolled
-- TODO: Pass object through from the MMM_DETECTION_GISHRA listener. Roll against CrecheGishra1, not cause, her aura's on the trigger
-- TODO: Set the flag and turn the trigger off in GishraRollResult when someone spots her, not up front
-- TODO: Maybe a GishraFight on EnteredCombat to stop the rolls, and a Saw ambush like the goblins if nobody spots her

local function GishraAmbush()
    if Osi.GetFlag(GishraFlag, Null) == 1 then
        return
    end
    -- Turn it off first so it can't go again even if something below breaks
    Osi.SetOnStage(E.GishCrechTrigger, 0)
    Osi.SetFlag(GishraFlag, Null, 0, 1)
    Log("Gish'ra ambush triggered")
    for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
        local GishraTag = entity.Uuid.EntityUuid
        if Osi.IsTagged(GishraTag, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
            local distance = Osi.GetDistanceTo(E.GishCrechTrigger, GishraTag)
            if distance and distance <= 20 then
                Log("%s rolls Perception for Gish'ra", GishraTag)
                Osi.RequestPassiveRoll(GishraTag, E.CrecheGishra1, "", "Perception",
                    "Act1_VeryHard_8986db4d-09af-46ee-9781-ac88ec10fa0e", 0, "GishraDetectRoll")
            end
        end
    end
end

CRE.GishraAmbush = GishraAmbush

function CRE.GishraRollResult(roller, resultType)
    Log("Gish'ra roll by %s: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        -- "I feel eyes staring at me..."
        Channels.LogToPlayerOverhead:SendToClient(Osi.ResolveTranslatedString("ha66b6be6g4799g4e71g97fag8eb6156541e6"), Osi.GetReservedUserID(roller))
        PreparedBoost(18)
        Osi.RemoveStatus(E.CrecheGishra1, "INVISIBLE", "")
        Osi.RemoveStatus(E.CrecheGishra2, "INVISIBLE", "")
    end
end

-- ==================================== 9. Spiritual weapons ====================================

--Lathander Stealing Summon Spiritweapons
local function LathanderStealing()
    Log("Blood of Lathander stolen, spiritual weapons summoned")
    for i, v in ipairs(Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter")) do
        local charIDstealing = v.Uuid.EntityUuid
        if Osi.IsPlayer(charIDstealing) == 1 then
            -- TODO: Localise?
            Osi.ShowNotification(charIDstealing, "You think you can just steal the Blood of Lathander?")
        end
    end
    Ext.Timer.WaitFor(2000, function()
        Osi.PlayEffectAtPosition("b21ec9bd-5f35-446e-cc8f-5458962c118e", 74, 23.5, 72, 10)
        Osi.SetOnStage(E.SpiritualMonestary1, 1)
        Osi.SetOnStage(E.SpiritualMonestary2, 1)
        Osi.SetOnStage(E.SpiritualMonestary3, 1)
        Osi.SetOnStage(E.SpiritualMonestary4, 1)
    end)
end

-- Try to steal the Blood of Lathander and find out
function CRE.LathanderRoll(rollsubject, resultType, isActiveRoll)
    --Stealing Blood of Lathander thing
    if UUID(rollsubject) == UUID("S_CRE_WeaponsPuzzle_HiddenDoor_5e2d9891-0dfb-4d00-9691-6ed69a50c58a") and
        resultType == 1 and
        isActiveRoll == 1 then
        LathanderStealing()
    end
end

-- They vanish when killed
function CRE.SpiritualWeaponDied(character)
    if UUID(character) == UUID(E.SpiritualMonestary1) then
        Osi.PlayEffect(E.SpiritualMonestary1, "b21ec9bd-5f35-446e-cc8f-5458962c118e", "", 2)
        Osi.SetOnStage(E.SpiritualMonestary1, 0)
    end
    if UUID(character) == UUID(E.SpiritualMonestary2) then
        Osi.PlayEffect(E.SpiritualMonestary2, "b21ec9bd-5f35-446e-cc8f-5458962c118e", "", 2)
        Osi.SetOnStage(E.SpiritualMonestary2, 0)
    end
    if UUID(character) == UUID(E.SpiritualMonestary3) then
        Osi.PlayEffect(E.SpiritualMonestary3, "b21ec9bd-5f35-446e-cc8f-5458962c118e", "", 2)
        Osi.SetOnStage(E.SpiritualMonestary3, 0)
    end
    if UUID(character) == UUID(E.SpiritualMonestary4) then
        Osi.PlayEffect(E.SpiritualMonestary4, "b21ec9bd-5f35-446e-cc8f-5458962c118e", "", 2)
        Osi.SetOnStage(E.SpiritualMonestary4, 0)
    end
end

-- ==================================== 10. Gith prisoners ====================================

-- They join in when the checkpoint fight kicks off
function CRE.PrisonBreakFight(object)
    if UUID(object) == UUID(E.CrecheCheckpoint) then
        Log("Checkpoint fight, gith prisoners break out")
        Osi.SetFaction(E.Prisoner1, FAbsoluteUndead)
        Osi.SetFaction(E.Prisoner2, FAbsoluteUndead)
        Osi.SetFaction(E.Prisoner3, FAbsoluteUndead)
        Osi.SetHostileAndEnterCombat(FAbsoluteUndead, FCrecheCP, E.Prisoner1, E.CrecheCheckpoint)
        Osi.SetHostileAndEnterCombat(FAbsoluteUndead, FCrecheCP, E.Prisoner2, E.CrecheCheckpoint)
        Osi.SetHostileAndEnterCombat(FAbsoluteUndead, FCrecheCP, E.Prisoner3, E.CrecheCheckpoint)
        ApplyStatus_SpeakOverhead(E.Prisoner1, "MMM_CRECHEPRISONBREAK")
    end
end

-- ==================================== 11. Mad Hand sorcerer ====================================

--Mad Hands Running Around
local function MadHand1Running()
    if Osi.IsDead(E.MadHand1) == 0 and Osi.IsInCombat(E.MadHand1) == 0 then
        Ext.Timer.WaitFor(1300, function()
            local MadHand1Roller = Ext.Math.Random(1, 9)
            if MadHand1Roller == 1 then
                Osi.CharacterMoveToPosition(E.MadHand1, -108.28685760498, 69.9150390625, -85.434692382812, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 2 then
                Osi.CharacterMoveToPosition(E.MadHand1, -104.75, 69.861328125, -84.25, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 3 then
                Osi.CharacterMoveToPosition(E.MadHand1, -105.6577911377, 69.974609375, -87.631683349609, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 4 then
                Osi.CharacterMoveToPosition(E.MadHand1, -107.755027771, 70.31640625, -90.004768371582, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 5 then
                Osi.CharacterMoveToPosition(E.MadHand1, -101.25, 70.1123046875, -88.25, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 6 then
                Osi.CharacterMoveToPosition(E.MadHand1, -104.25651550293, 70.04296875, -90.273735046387, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 7 then
                Osi.CharacterMoveToPosition(E.MadHand1, -100.54127502441, 69.9443359375, -92.354736328125, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 8 then
                Osi.CharacterMoveToPosition(E.MadHand1, -106.45620727539, 70.009895324707, -94.76277923584, "Sprint", "", 0)
                MadHand1Running()
            elseif MadHand1Roller == 9 then
                Osi.CharacterMoveToPosition(E.MadHand1, -102.72969055176, 69.994140625, -96.102996826172, "Sprint", "", 0)
                MadHand1Running()
            end
        end)
    end
end
local function MadHand2Running()
    if Osi.IsDead(E.MadHand2) == 0 and Osi.IsInCombat(E.MadHand2) == 0 then
        Ext.Timer.WaitFor(1600, function()
            local MadHand2Roller = Ext.Math.Random(1, 9)
            if MadHand2Roller == 1 then
                Osi.CharacterMoveToPosition(E.MadHand2, -108.28685760498, 69.9150390625, -85.434692382812, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 2 then
                Osi.CharacterMoveToPosition(E.MadHand2, -104.75, 69.861328125, -84.25, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 3 then
                Osi.CharacterMoveToPosition(E.MadHand2, -105.6577911377, 69.974609375, -87.631683349609, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 4 then
                Osi.CharacterMoveToPosition(E.MadHand2, -107.755027771, 70.31640625, -90.004768371582, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 5 then
                Osi.CharacterMoveToPosition(E.MadHand2, -101.25, 70.1123046875, -88.25, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 6 then
                Osi.CharacterMoveToPosition(E.MadHand2, -104.25651550293, 70.04296875, -90.273735046387, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 7 then
                Osi.CharacterMoveToPosition(E.MadHand2, -100.54127502441, 69.9443359375, -92.354736328125, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 8 then
                Osi.CharacterMoveToPosition(E.MadHand2, -106.45620727539, 70.009895324707, -94.76277923584, "Sprint", "", 0)
                MadHand2Running()
            elseif MadHand2Roller == 9 then
                Osi.CharacterMoveToPosition(E.MadHand2, -102.72969055176, 69.994140625, -96.102996826172, "Sprint", "", 0)
                MadHand2Running()
            end
        end)
    end
end
local function MadHand3Running()
    if Osi.IsDead(E.MadHand3) == 0 and Osi.IsInCombat(E.MadHand3) == 0 then
        Ext.Timer.WaitFor(2100, function()
            local MadHand3Roller = Ext.Math.Random(1, 9)
            if MadHand3Roller == 1 then
                Osi.CharacterMoveToPosition(E.MadHand3, -108.28685760498, 69.9150390625, -85.434692382812, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 2 then
                Osi.CharacterMoveToPosition(E.MadHand3, -104.75, 69.861328125, -84.25, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 3 then
                Osi.CharacterMoveToPosition(E.MadHand3, -105.6577911377, 69.974609375, -87.631683349609, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 4 then
                Osi.CharacterMoveToPosition(E.MadHand3, -107.755027771, 70.31640625, -90.004768371582, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 5 then
                Osi.CharacterMoveToPosition(E.MadHand3, -101.25, 70.1123046875, -88.25, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 6 then
                Osi.CharacterMoveToPosition(E.MadHand3, -104.25651550293, 70.04296875, -90.273735046387, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 7 then
                Osi.CharacterMoveToPosition(E.MadHand3, -100.54127502441, 69.9443359375, -92.354736328125, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 8 then
                Osi.CharacterMoveToPosition(E.MadHand3, -106.45620727539, 70.009895324707, -94.76277923584, "Sprint", "", 0)
                MadHand3Running()
            elseif MadHand3Roller == 9 then
                Osi.CharacterMoveToPosition(E.MadHand3, -102.72969055176, 69.994140625, -96.102996826172, "Sprint", "", 0)
                MadHand3Running()
            end
        end)
    end
end
local function MadHand4Running()
    if Osi.IsDead(E.MadHand4) == 0 and Osi.IsInCombat(E.MadHand4) == 0 then
        Ext.Timer.WaitFor(2400, function()
            local MadHand4Roller = Ext.Math.Random(1, 9)
            if MadHand4Roller == 1 then
                Osi.CharacterMoveToPosition(E.MadHand4, -108.28685760498, 69.9150390625, -85.434692382812, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 2 then
                Osi.CharacterMoveToPosition(E.MadHand4, -104.75, 69.861328125, -84.25, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 3 then
                Osi.CharacterMoveToPosition(E.MadHand4, -105.6577911377, 69.974609375, -87.631683349609, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 4 then
                Osi.CharacterMoveToPosition(E.MadHand4, -107.755027771, 70.31640625, -90.004768371582, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 5 then
                Osi.CharacterMoveToPosition(E.MadHand4, -101.25, 70.1123046875, -88.25, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 6 then
                Osi.CharacterMoveToPosition(E.MadHand4, -104.25651550293, 70.04296875, -90.273735046387, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 7 then
                Osi.CharacterMoveToPosition(E.MadHand4, -100.54127502441, 69.9443359375, -92.354736328125, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 8 then
                Osi.CharacterMoveToPosition(E.MadHand4, -106.45620727539, 70.009895324707, -94.76277923584, "Sprint", "", 0)
                MadHand4Running()
            elseif MadHand4Roller == 9 then
                Osi.CharacterMoveToPosition(E.MadHand4, -102.72969055176, 69.994140625, -96.102996826172, "Sprint", "", 0)
                MadHand4Running()
            end
        end)
    end
end
local function MadHand5Running()
    if Osi.IsDead(E.MadHand5) == 0 and Osi.IsInCombat(E.MadHand5) == 0 then
        Ext.Timer.WaitFor(2700, function()
            local MadHand5Roller = Ext.Utils.Random(1, 9)
            if MadHand5Roller == 1 then
                Osi.CharacterMoveToPosition(E.MadHand5, -108.28685760498, 69.9150390625, -85.434692382812, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 2 then
                Osi.CharacterMoveToPosition(E.MadHand5, -104.75, 69.861328125, -84.25, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 3 then
                Osi.CharacterMoveToPosition(E.MadHand5, -105.6577911377, 69.974609375, -87.631683349609, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 4 then
                Osi.CharacterMoveToPosition(E.MadHand5, -107.755027771, 70.31640625, -90.004768371582, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 5 then
                Osi.CharacterMoveToPosition(E.MadHand5, -101.25, 70.1123046875, -88.25, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 6 then
                Osi.CharacterMoveToPosition(E.MadHand5, -104.25651550293, 70.04296875, -90.273735046387, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 7 then
                Osi.CharacterMoveToPosition(E.MadHand5, -100.54127502441, 69.9443359375, -92.354736328125, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 8 then
                Osi.CharacterMoveToPosition(E.MadHand5, -106.45620727539, 70.009895324707, -94.76277923584, "Sprint", "", 0)
                MadHand5Running()
            elseif MadHand5Roller == 9 then
                Osi.CharacterMoveToPosition(E.MadHand5, -102.72969055176, 69.994140625, -96.102996826172, "Sprint", "", 0)
                MadHand5Running()
            end
        end)
    end
end

--Summon more hands
local function MadHandSummon()
    Osi.SetOnStage(E.MadHand6, 1)
    Osi.SetOnStage(E.MadHand7, 1)
    Osi.SetOnStage(E.MadHand8, 1)
end

-- Mad hand puns.
local function MadHandPunRound(round)
    if Osi.IsInCombat(E.MadHandSorc) == 0 then
        return
    end
    if round == 1 then
        MadHandPun1 = 1
    end
    if round == 2 then
        MadHandPun2 = 1
    end
    if round == 3 then
        MadHandPun3 = 1
    end
    if round == 4 then
        MadHandPun4 = 1
    end
    if round == 5 then
        MadHandPun5 = 1
    end
    if round == 6 then
        MadHandPun6 = 1
    end
    if round == 7 then
        MadHandPun7 = 1
    end
end

CRE.MadHandPunRound = MadHandPunRound

-- TODO: Check if silenced and then don't set the pun to 0
-- TODO: When she runs out of puns, clear the 0s but don't allow the extra hands to SetOnStage... or do allow it?
-- TODO: Actually, make a pool and have them used randomly.
function CRE.MadHandTurn(object)
    if UUID(object) == UUID(E.MadHandSorc) then
        Log("Mad Hand's turn, puns queued: %s %s %s %s %s %s %s", MadHandPun1, MadHandPun2, MadHandPun3, MadHandPun4, MadHandPun5, MadHandPun6, MadHandPun7)
        if MadHandPun1 == 1 then
            ApplyStatus_SpeakOverhead(E.MadHandSorc, "MMM_HANDPUN5")
            Ext.Timer.WaitFor(3000, function()
                MadHandPun1 = 0
            end)
        elseif MadHandPun2 == 1 then
            ApplyStatus_SpeakOverhead(E.MadHandSorc, "MMM_20MOREHANDS")
            Ext.Timer.WaitFor(3000, function()
                Osi.SetOnStage(E.MadHand6, 1)
                Osi.SetOnStage(E.MadHand7, 1)
                Osi.SetOnStage(E.MadHand8, 1)
                MadHandPun2 = 0
            end)
        elseif MadHandPun3 == 1 then
            ApplyStatus_SpeakOverhead(E.MadHandSorc, "MMM_HANDPUN1")
            Ext.Timer.WaitFor(3000, function()
                MadHandPun3 = 0
            end)
        elseif MadHandPun4 == 1 then
            ApplyStatus_SpeakOverhead(E.MadHandSorc, "MMM_HANDPUN2")
            Ext.Timer.WaitFor(3000, function()
                MadHandPun4 = 0
            end)
        elseif MadHandPun5 == 1 then
            ApplyStatus_SpeakOverhead(E.MadHandSorc, "MMM_HANDPUN3")
            Ext.Timer.WaitFor(3000, function()
                MadHandPun5 = 0
            end)
        elseif MadHandPun6 == 1 then
            ApplyStatus_SpeakOverhead(E.MadHandSorc, "MMM_HANDPUN4")
            Ext.Timer.WaitFor(3000, function()
                MadHandPun6 = 0
            end)
        elseif MadHandPun7 == 1 then
            ApplyStatus_SpeakOverhead(E.MadHandSorc, "MMM_HANDPUN6")
            Ext.Timer.WaitFor(3000, function()
                MadHandPun7 = 0
            end)
        end
    end
end

-- ==================================== 12. Dawnmaster Vaseid ====================================

--Dawnmaster Check
local function DawnmasterCheck()
    -- print("Checker Turned On")
    --Zevlor
    if Osi.IsDead("S_DEN_TieflingLeader_475200ee-cc3c-4dbe-84b1-1820c02ea26a") == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Zevlor " .. DawnmasterTally)
    end
    --Kagha
    if Osi.IsDead("S_DEN_DruidLeader_95eb2b0b-a522-4ea5-8167-c5f4d1418156") == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Kagha " .. DawnmasterTally)
    end
    --Gale Hand
    if Osi.GetFlag("ORI_DarkUrge_State_HackedGale_a18d0203-6c1e-b758-242a-c01c60b243a6", Osi.GetHostCharacter()) == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Gale " .. DawnmasterTally)
    end
    --Paralyzed Girl
    if Osi.GetFlag("DEN_General_State_PotionTieflingHealed_0dece41d-7a76-193e-1a6b-1efc7e4497ab", "S_DEN_Tiefling_005_e5319db6-ea86-43cc-9fd0-5ec1e0eab492") == 1 then
        DawnmasterTally = DawnmasterTally - 1;
        -- print("Paralyzed Girl " .. DawnmasterTally)
    end
    --Barcus
    if Osi.IsDead("S_FOR_UnfortunateGnome_6e45a00b-bad2-40bb-9403-147b9e92d976") == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Barcus " .. DawnmasterTally)
    end
    --Arabella
    if Osi.IsDead("S_DEN_SnakeKid_02257c1c-bbec-4ae3-9bcb-31c75a0a982f") == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Arabella " .. DawnmasterTally)
    end
    --Alfira
    if Osi.GetFlag("LOW_Elfsong_State_AlfiraPermaDefeated", Osi.GetHostCharacter()) == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Alfira " .. DawnmasterTally)
    end
    --Priestess Gut
    if Osi.IsDead("S_GOB_GoblinPriest_b983c336-9a14-4e9b-adb9-4689e7e0afa9") == 0 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Gut " .. DawnmasterTally)
    end
    --Dror Ragzlin
    if Osi.IsDead("S_GOB_GoblinKing_11337af0-6a57-426b-a820-c4b00923dd54") == 0 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Dror " .. DawnmasterTally)
    end
    --Hag Outcome
    if Osi.GetFlag("LOW_HagSurvivors_Debug_MayrinaDiedInActI_331b726e-28cc-447f-8bec-6f3d9c8fc796", Osi.GetHostCharacter()) == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("HagMayrinaDead " .. DawnmasterTally)
    end
    if Osi.GetFlag("HAG_Hag_State_HagTookMother_38dc6752-5ab3-e108-64ed-fe63971d69fd", Osi.GetHostCharacter()) == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("HagMayrinaTaken " .. DawnmasterTally)
    end
    --Dragon Bridge
    if Osi.QuestUpdateIsUnlocked(Osi.GetHostCharacter(), "ORI_Avatar_Laezel", "ResolvedPeaceCreche") == 1 then
        DawnmasterTally = DawnmasterTally - 1;
        -- print("Gith Peaceful " .. DawnmasterTally)
    end
    --Myconids
    if Osi.IsDead("S_UND_MyconidSovereign_ea0f222f-eaad-4d83-bbcd-cbae51ccf265") == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Myconids " .. DawnmasterTally)
    end
    --Noblestalk
    if Osi.GetFlag("UND_MushroomHunter_Event_AteMushroom_617a7a68-9ce9-26e8-883d-7cb98665540c", Osi.GetHostCharacter()) == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Noblestalk " .. DawnmasterTally)
    end
    --Nere
    if Osi.GetFlag("UND_DuergarCamp_State_SidedDrow_9c15716b-2e73-3bde-7e1c-8580aa4b1850", Osi.GetHostCharacter()) == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Nere " .. DawnmasterTally)
    end
    --Gith egg
    if Osi.GetFlag("CRE_Expeditioner_Event_GiveGithEggTo_c7666c11-1970-430a-b04f-847870341af6", Osi.GetHostCharacter()) == 1 then
        DawnmasterTally = DawnmasterTally + 1;
        -- print("Gith Egg " .. DawnmasterTally)
    end
    --Stole key
    if Osi.IsDead(E.SpiritualMonestary1) == 1 then
        DawnmasterTally = DawnmasterTally + 3;
        -- print("Stole key " .. DawnmasterTally)
    end
    --Tally all
    Ext.Timer.WaitFor(100, function()
        -- print("TOTAL DAWNMASTER SCORE - " .. DawnmasterTally)
        Log("Dawnmaster tally: %s, 4 or more and he fights", DawnmasterTally)
        if DawnmasterTally >= 4 then
            for i, v in ipairs(Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter")) do
                Ext.Timer.WaitFor(100, function()
                    local DawnmasterBad = v.Uuid.EntityUuid
                    if Osi.IsPlayer(DawnmasterBad) == 1 then
                        -- TODO: Localise?
                        Osi.ShowNotification(DawnmasterBad, "You are not worthy to gaze upon the Blood of Lathander")
                        Ext.Timer.WaitFor(2000, function()
                            Osi.SetFaction(E.Dawnmaster, "Evil_NPC_64321d50-d516-b1b2-cfac-2eb773de1ff6")
                            Osi.SetHostileAndEnterCombat("Evil_NPC_64321d50-d516-b1b2-cfac-2eb773de1ff6",
                                "Hero_Player1_6545a015-1b3d-66a4-6a0e-6ec62065cdb7", E.Dawnmaster, Osi.GetHostCharacter())
                        end)
                    end
                end)
            end
        elseif DawnmasterTally <= 3 then
            for i, v in ipairs(Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter")) do
                Ext.Timer.WaitFor(100, function()
                    local DawnmasterGood = v.Uuid.EntityUuid
                    if Osi.IsPlayer(DawnmasterGood) == 1 then
                        -- TODO: Localise?
                        Osi.ShowNotification(DawnmasterGood, "You are worthy of the Blood of Lathander")
                        Ext.Timer.WaitFor(1000, function()
                            Osi.PlayEffect(E.Dawnmaster, "b21ec9bd-5f35-446e-cc8f-5458962c118e", "", 2)
                            Osi.SetOnStage(E.Dawnmaster, 0)
                            Osi.ApplyStatus("MMM_DAWNMASTER_e4c919df-5e52-4a68-ab65-4d550debfcdb",
                                "PEACEFUL_RESOLUTION_XP", -1, 1, Osi.GetHostCharacter())
                        end)
                    end
                end)
            end
        end
    end)
end

--Dawnmaster Execution
local function DawnmasterExecution()
    Log("Dawnmaster strikes, %s Arcana passes", DawnmasterRollResult)
    if DawnmasterRollResult >= 1 then
        DawnmasterSelector = Ext.Math.Random(1, 2)
        if DawnmasterSelector == 1 then
            Osi.ApplyStatus(E.Dawnmaster, "MMM_DAWNMASTERFLAMESTRIKE", 6, 1, E.Dawnmaster)
            local DMEntity = Ext.Entity.Get(E.Dawnmaster)
            local DMpos = DMEntity.Transform.Transform.Translate
            for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
                Playeruuid = entity.Uuid.EntityUuid
                if Osi.IsPlayer(Playeruuid) == 1 then
                    Osi.CreateAtObject("Helper_Invisible_A_4cc75168-a81e-4a5c-85cd-1bab8d7bb641", Playeruuid, 0, 0,
                        "MMM_DAWNMASTER_TARGETINGF", 1)
                    local DMtarget = entity.Transform.Transform.Translate
                    local distance = math.sqrt((DMpos[1] - DMtarget[1]) ^ 2 + (DMpos[2] - DMtarget[2]) ^ 2 +
                        (DMpos[3] - DMtarget[3]) ^ 2)

                    if distance <= 50 then
                        local x, y, z = Osi.GetPosition(Playeruuid)
                        Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object)
                            if UUID(object) == UUID(E.Dawnmaster) and DawnmasterOff <= 1 then
                                Osi.UseSpellAtPosition(E.Dawnmaster, "MMM_Target_FlameStrike_Lathander", x, y, z, 1)
                                DawnmasterOff = DawnmasterOff + 1;
                            end
                        end)
                    end
                end
            end
        elseif DawnmasterSelector == 2 then
            Osi.ApplyStatus(E.Dawnmaster, "MMM_DAWNMASTERSUNBEAM", 6, 1, E.Dawnmaster)
            local DMEntity = Ext.Entity.Get(E.Dawnmaster)
            local DMpos = DMEntity.Transform.Transform.Translate
            for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
                Playeruuid = entity.Uuid.EntityUuid
                if Osi.IsPlayer(Playeruuid) == 1 then
                    Osi.CreateAtObject("Helper_Invisible_A_4cc75168-a81e-4a5c-85cd-1bab8d7bb641", Playeruuid, 0, 0,
                        "MMM_DAWNMASTER_TARGETINGS", 1)
                    local DMtarget = entity.Transform.Transform.Translate
                    local distance = math.sqrt((DMpos[1] - DMtarget[1]) ^ 2 + (DMpos[2] - DMtarget[2]) ^ 2 +
                        (DMpos[3] - DMtarget[3]) ^ 2)
                    if distance <= 50 then
                        local x, y, z = Osi.GetPosition(Playeruuid)
                        Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object)
                            if UUID(object) == UUID(E.Dawnmaster) and DawnmasterOff <= 1 then
                                Osi.UseSpellAtPosition(E.Dawnmaster, "MMM_Zone_Sunbeam_Lathander", x, y, z, 1)
                                DawnmasterOff = DawnmasterOff + 1;
                            end
                        end)
                    end
                end
            end
        end
    elseif DawnmasterRollResult <= 0 then
        Osi.ApplyStatus(E.Dawnmaster, "MMM_DAWNMASTERGENERIC", 6, 1, E.Dawnmaster)
        DawnmasterSelector = Ext.Math.Random(1, 2)
        if DawnmasterSelector == 1 then
            local DMEntity = Ext.Entity.Get(E.Dawnmaster)
            local DMpos = DMEntity.Transform.Transform.Translate
            for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
                Playeruuid = entity.Uuid.EntityUuid
                if Osi.IsPlayer(Playeruuid) == 1 then
                    local DMtarget = entity.Transform.Transform.Translate
                    local distance = math.sqrt((DMpos[1] - DMtarget[1]) ^ 2 + (DMpos[2] - DMtarget[2]) ^ 2 +
                        (DMpos[3] - DMtarget[3]) ^ 2)
                    if distance <= 50 then
                        local x, y, z = Osi.GetPosition(Playeruuid)
                        Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object)
                            if UUID(object) == UUID(E.Dawnmaster) and DawnmasterOff <= 1 then
                                Osi.UseSpellAtPosition(E.Dawnmaster, "MMM_Target_FlameStrike_Lathander", x, y, z, 1)
                                DawnmasterOff = DawnmasterOff + 1;
                            end
                        end)
                    end
                end
            end
        elseif DawnmasterSelector == 2 then
            local DMEntity = Ext.Entity.Get(E.Dawnmaster)
            local DMpos = DMEntity.Transform.Transform.Translate
            for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
                Playeruuid = entity.Uuid.EntityUuid
                if Osi.IsPlayer(Playeruuid) == 1 then
                    local DMtarget = entity.Transform.Transform.Translate
                    local distance = math.sqrt((DMpos[1] - DMtarget[1]) ^ 2 + (DMpos[2] - DMtarget[2]) ^ 2 +
                        (DMpos[3] - DMtarget[3]) ^ 2)
                    if distance <= 50 then
                        local x, y, z = Osi.GetPosition(Playeruuid)
                        Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object)
                            if UUID(object) == UUID(E.Dawnmaster) and DawnmasterOff <= 1 then
                                Osi.UseSpellAtPosition(E.Dawnmaster, "MMM_Zone_Sunbeam_Lathander", x, y, z, 1)
                                DawnmasterOff = DawnmasterOff + 1;
                            end
                        end)
                    end
                end
            end
        end
    end
end

-- Judges you when you walk in, and calls on Lathander at half HP
function CRE.DawnmasterTrigger()
    Log("Walked in on the Dawnmaster, judging")
    DawnmasterCheck()
    -- print("Entered dawnmaster checker")
    Osi.RemoveStatus(E.Dawnmaster, "MMM_DETECTION_DAWNMASTER_AURA", "")
end

function CRE.DawnmasterTurn(object)
    if UUID(object) == UUID(E.Dawnmaster) and Osi.GetHitpoints(E.Dawnmaster) <= 200 and DawnmasterOff == 0 then
        DawnmasterOff = DawnmasterOff + 1;
        Log("Dawnmaster at half HP, calling on Lathander")
        Osi.ApplyStatus(E.Dawnmaster, "MMM_LATHANDERSBLESSING", 12, 1, E.Dawnmaster)
        local DMEntity = Ext.Entity.Get(E.Dawnmaster)
        local DMpos = DMEntity.Transform.Transform.Translate
        for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
            Playeruuid = entity.Uuid.EntityUuid
            if Osi.IsPlayer(Playeruuid) == 1 then
                local DMtarget = entity.Transform.Transform.Translate
                local distance = math.sqrt((DMpos[1] - DMtarget[1]) ^ 2 + (DMpos[2] - DMtarget[2]) ^ 2 +
                    (DMpos[3] - DMtarget[3]) ^ 2)
                if distance <= 30 then
                    Osi.RequestPassiveRoll(Playeruuid, E.Dawnmaster, "", "Arcana",
                        "Act1_Challenging_5e7ff0e9-6c80-459c-a636-3a3e8417a61a", 0, "DawnmasterRoll")
                end
            end
        end
    end
end

function CRE.DawnmasterRollResult(resultType)
    Log("Dawnmaster roll: %s", resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        DawnmasterRollResult = DawnmasterRollResult + 1;
        Ext.Timer.WaitFor(100, function()
            DawnmasterExecution()
        end)
    elseif resultType == 0 then
        Ext.Timer.WaitFor(100, function()
            DawnmasterExecution()
        end)
    end
end

function CRE.DawnmasterTargeting(object, event)
    if event == "MMM_DAWNMASTER_TARGETINGF" then
        Osi.ApplyStatus(object, "MMM_AVOIDFLAMESTRIKE", -1, 1, "NULL_00000000-0000-0000-0000-000000000000")
        Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object2)
            if UUID(object2) == UUID(E.Dawnmaster) then
                Osi.RequestDelete(object)
            end
        end)
    end
    if event == "MMM_DAWNMASTER_TARGETINGS" then
        Osi.ApplyStatus(object, "MMM_AVOIDSUNBEAM", -1, 1, "NULL_00000000-0000-0000-0000-000000000000")
        Ext.Osiris.RegisterListener("TurnStarted", 1, "after", function(object2)
            if UUID(object2) == UUID(E.Dawnmaster) then
                Osi.RequestDelete(object)
            end
        end)
    end
end

function CRE.DawnmasterDied(character)
    if UUID(character) == UUID(E.Dawnmaster) then
        Log("Dawnmaster died")
        Osi.PlayEffect(E.Dawnmaster, "b21ec9bd-5f35-446e-cc8f-5458962c118e", "", 2)
        Osi.SetOnStage(E.Dawnmaster, 0)
    end
end

-- ==================================== Events ====================================

-- Timers don't survive a load, so saving partway through an event leaves it started but never finished
local function ResumeInterruptedEvents()
    -- Mountain gith: the triggers go off the moment they march but the fight only starts 2s later.
    -- Checked here rather than in MountainArmyMarch in case they count as enemies before the march
    if Osi.IsOnStage(E.MountainTrigger1) == 0
        and Osi.IsDead(E.GithTroop1) == 0
        and Osi.IsDead(E.DeathShephard) == 0
        and Osi.IsEnemy(E.GithTroop1, E.DeathShephard) == 0 then
        MountainArmyMarch()
    end
    -- Gondola gith: ferry went up but the save happened before they walked off
    if Osi.GetFlag(FerryActiveFlag, Null) == 1 and Osi.IsDead(E.GithGondola1) == 0 then
        GondolaDisembark()
    end
end

-- Counters, reset every time a save loads
function CRE.ResetCounters()
    DawnmasterTally = 0
    DawnmasterOff = 0
    MountainChickenTracker = 0
    MadHandPun1 = 0
    MadHandPun2 = 0
    MadHandPun3 = 0
    MadHandPun4 = 0
    MadHandPun5 = 0
    MadHandPun6 = 0
    MadHandPun7 = 0
    DawnmasterRollResult = 0
end

-- ==================================== Listeners ====================================

function CRE.OnEnteredCombat(object, combat)
    CRE.MountainChickenFight(object) -- 1
    CRE.GondolaFight(object)         -- 4
    CRE.PrisonBreakFight(object)     -- 10
end

function CRE.OnCombatRoundStarted(combatGuid, round)
    if round == 3 then
        CRE.AbsoluteMarch()    -- 2
    end
    CRE.MadHandPunRound(round) -- 11
end

function CRE.OnTurnStarted(object)
    CRE.MadHandTurn(object)    -- 11
    CRE.DawnmasterTurn(object) -- 12
end

function CRE.OnDied(character)
    CRE.TrajectileDied(character)      -- 5
    CRE.SpiritualWeaponDied(character) -- 9
    CRE.DawnmasterDied(character)      -- 12
end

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
    GondolaRoll      = function(_, resultType) CRE.GondolaRollResult(resultType) end,             -- 4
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

function CRE.OnEntityEvent(object, event)
    CRE.DawnmasterTargeting(object, event) -- 12
end

-- ==================================== Load ====================================

function CRE.Load()
    if Osi.GetFlag(InitiateAct1b, Null) == 0 then
        Osi.SetFlag(InitiateAct1b, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonstersCreche()
        RemoveItemsCreche()
    end
    ModifyMonstersCreche()
    HostileGith()
    MountainChickenSoccer()
    ChickenKillTimer()
    MadHand1Running()
    MadHand2Running()
    MadHand3Running()
    MadHand4Running()
    MadHand5Running()
    -- Pick up anything a save cut off halfway
    ResumeInterruptedEvents()
end

-- ==================================== Return ====================================

return CRE
