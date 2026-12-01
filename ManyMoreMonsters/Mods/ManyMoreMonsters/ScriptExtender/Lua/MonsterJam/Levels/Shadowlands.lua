-- ==================================== Helpers ====================================

local Null = "NULL_00000000-0000-0000-0000-000000000000"

--Factions
local FAbsoluteUndead = "60749034-59cb-4551-b5ea-07d1edd617a9"
local FOrpheusGish = "ACT2B_INT_Orpheus_ad62a159-c6fb-43ae-a682-63c139905874"
local FNeutral = "cfb709b3-220f-9682-bcfb-6f0d8837462e"
local FPlayer = "Hero_Player1_6545a015-1b3d-66a4-6a0e-6ec62065cdb7"
local FEvil = "Evil_NPC_64321d50-d516-b1b2-cfac-2eb773de1ff6"
local FShadowCreature = "ACT2_HAV_ShadowCreatures_b0b8d20c-89f8-4433-bd62-5cbcbae2e9bc"
local FSpiderKing = ""

--Flags
local InitiateAct2 = "MMM_Act2_Initiate_1c54ccd3-c291-4303-a8f8-c8a16be80de2"
local Act2SpiderKingFlag = "MMM_Act2_SpiderKing_1513a2ba-e842-470c-9313-bc8b9c803585"
local Act2SpiderKingWave1Flag = "MMM_Act2_SpiderKing_0cdd3ca4-e974-4c1e-a195-a0ad555112cb"
local Act2SpiderKingWave2Flag = "MMM_Act2_SpiderKing_3be9f0cc-2a4d-4566-adf3-492f264d65aa"
local Act2ChildWraithFlag = "MMM_Act2_Child_b58184c2-5ac4-457a-ab5b-dd415fdea886"
local Act1bAdamFlag = "MMM_Act1b_Adam_f5986888-456d-4b43-acdd-5a964397d1b5"
local Act1bLiamFlag = "MMM_Act1b_Liam_2a947065-d6c4-4497-906b-eefd01403341"
local Act1bMikeFlag = "MMM_Act1b_Mike_e0c88f29-8176-4b2c-ab41-412607a99ed0"
local Act2AdamFlag = "MMM_Act2_Adam_f054a046-1bec-45b2-967c-a30cda09db62"
local Act2LiamFlag = "MMM_Act2_Liam_e8712d83-3a05-4948-9934-f2842e5cf360"
local Act2MikeFlag = "MMM_Act2_Mike_67d7b164-a43d-4c44-b64e-a5d449c02e8a"

local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")
local Encounters = Ext.Require("MonsterJam/Common/Encounters.lua")
local E = Encounters.Level("SCL")
local ApplyStatus_SpeakOverhead = Helpers.SpeakOverhead
local UUID = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead = Helpers.CountDead
local AllDead = Helpers.AllDead
local InList = Helpers.InList
local Log = Helpers.Logger("SCL")

local SCL = {}
local running = {}

-- ==================================== Stuff ====================================

--On Load
local function InitiateMonstersShadowlands()
    Osi.SetOnStage(E.HarperDruid1, 0)
    Osi.SetOnStage(E.HarperDruid2, 0)
    Osi.SetOnStage(E.HarperDruid3, 0)
    Osi.SetOnStage(E.HarperDruid4, 0)
    Osi.SetOnStage(E.HarperDruid5, 0)
    Osi.SetOnStage(E.HarperDruid6, 0)
    Osi.SetOnStage(E.HarperDruid7, 0)
    Osi.SetOnStage(E.MeazelAmbush1, 0)
    Osi.SetOnStage(E.MeazelAmbush2, 0)
    Osi.SetOnStage(E.MeazelAmbush3, 0)
    Osi.SetOnStage(E.MeazelAmbush4, 0)
    Osi.SetOnStage(E.BalthazarEvent1, 0)
    Osi.SetOnStage(E.BalthazarZombie1, 0)
    Osi.SetOnStage(E.BalthazarZombie2, 0)
    Osi.SetOnStage(E.BalthazarZombie3, 0)
    Osi.SetOnStage(E.BalthazarZombie4, 0)
    Osi.SetOnStage(E.BalthazarZombie5, 0)
    Osi.SetOnStage(E.CrazedSquirrel1, 0)
    Osi.SetOnStage(E.CrazedSquirrel2, 0)
    Osi.SetOnStage(E.CrazedSquirrel3, 0)
    Osi.SetOnStage(E.CrazedSquirrel4, 0)
    Osi.SetOnStage(E.CrazedSquirrel5, 0)
    Osi.SetOnStage(E.CrazedSquirrel6, 0)
    Osi.SetOnStage(E.CrazedSquirrel7, 0)
    Osi.SetOnStage(E.CrazedSquirrel8, 0)
    Osi.SetOnStage(E.CrazedSquirrel9, 0)
    Osi.SetOnStage(E.CrazedSquirrel10, 0)
    Osi.SetOnStage(E.CrazedSquirrel11, 0)
    Osi.SetOnStage(E.CrazedSquirrel12, 0)
    Osi.SetOnStage(E.CrazedSquirrel13, 0)
    Osi.SetOnStage(E.CrazedSquirrel14, 0)
    Osi.SetOnStage(E.CrazedSquirrel15, 0)
    Osi.SetOnStage(E.ChildWraithUndead, 0)
    Osi.SetOnStage(E.EllieMay, 0)
    Osi.SetOnStage(E.BalthazarEvent2, 0)
    Osi.SetOnStage(E.BalthazarSkeletonBoss, 0)
end

local function ModifyMonstersShadowlands()
    if Osi.GetFlag(Act1bAdamFlag, Null) == 1 and
        Osi.GetFlag(Act1bMikeFlag, Null) == 1 and
        Osi.GetFlag(Act1bLiamFlag, Null) == 1 and
        Osi.GetFlag(Act2AdamFlag, Null) == 0 and
        Osi.GetFlag(Act2MikeFlag, Null) == 0 and
        Osi.GetFlag(Act2LiamFlag, Null) == 0 then
        Osi.SetOnStage(E.Adam2, 1)
        Osi.SetOnStage(E.Mike2, 1)
        Osi.SetOnStage(E.Liam2, 1)
        -- TODO: Restore this pixie for the thief trio? For now they're just arbitrarily immune to the shadowcurse directly in their stat entries.
        -- Osi.SetOnStage(ThiefPixie, 1)
        -- Osi.ApplyStatus(Adam2, "GLO_PIXIESHIELD", -1, 1, Adam2)
        -- Osi.ApplyStatus(Mike2, "GLO_PIXIESHIELD", -1, 1, Mike2)
        -- Osi.ApplyStatus(Liam2, "GLO_PIXIESHIELD", -1, 1, Liam2)
    else
        Osi.SetOnStage(E.Adam2, 0)
        Osi.SetOnStage(E.Mike2, 0)
        Osi.SetOnStage(E.Liam2, 0)
        -- Osi.SetOnStage(ThiefPixie, 0)
    end
end

-- ==================================== 2. Shadow-cursed on the toilet ====================================

--Toilet Guy Sit Down  --IS THERE A FART EFFECT?
local function ToiletGuyTrigger()
    if Osi.IsDead(E.ShadowToiletGuy) == 0 then
        Osi.Use(E.ShadowToiletGuy, E.ShadowToiletSeat, -1, 1, "shadowtoiletsitdown")
    end
end

-- Open the door on him and he's not happy about it
function SCL.ToiletDoorUsed(character, item)
    if UUID(item) == UUID(E.ShadowToiletDoor) then
        Log("Toilet door opened, he's not happy")
        Ext.Timer.WaitFor(2000, function()
            Osi.SetHostileAndEnterCombat(FShadowCreature, FPlayer, E.ShadowToiletGuy, character)
        end)
    end
end

-- ==================================== 4. Restless druids and Harpers ====================================

--Raise Druids
local function RaiseDruids()
    -- Already rising, or the last one's already up
    if running.Druids or not NeverAppeared(E.HarperDruid7) then
        return
    end
    running.Druids = true
    Log("Restless druids rising")
    Osi.SetOnStage(E.HarperDruidTrigger1, 0)
    Ext.Timer.WaitFor(5000, function()
        Osi.SetOnStage(E.HarperDruid1, 1)
        Osi.PlayEffect(E.HarperDruid1, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
        Osi.SetOnStage(E.HarperDruidSkeleton1, 0)
        ApplyStatus_SpeakOverhead(E.HarperDruid1, "MMM_SHADOWDRUIDSPEAK1")
        Ext.Timer.WaitFor(2000, function()
            Osi.SetOnStage(E.HarperDruid6, 1)
            Osi.PlayEffect(E.HarperDruid6, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
            Osi.SetOnStage(E.HarperDruidSkeleton6, 0)
            ApplyStatus_SpeakOverhead(E.HarperDruid6, "MMM_SHADOWDRUIDSPEAK2")
            Ext.Timer.WaitFor(1000, function()
                Osi.SetOnStage(E.HarperDruid4, 1)
                Osi.PlayEffect(E.HarperDruid4, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
                Osi.SetOnStage(E.HarperDruidSkeleton4, 0)
                ApplyStatus_SpeakOverhead(E.HarperDruid4, "MMM_SHADOWDRUIDSPEAK3")
                Ext.Timer.WaitFor(4000, function()
                    Osi.SetOnStage(E.HarperDruid3, 1)
                    Osi.PlayEffect(E.HarperDruid3, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
                    Osi.SetOnStage(E.HarperDruidSkeleton3, 0)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.HarperDruid5, 1)
                        Osi.PlayEffect(E.HarperDruid5, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
                        Osi.SetOnStage(E.HarperDruidSkeleton5, 0)
                        Ext.Timer.WaitFor(700, function()
                            Osi.SetOnStage(E.HarperDruid2, 1)
                            Osi.PlayEffect(E.HarperDruid2, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
                            Osi.SetOnStage(E.HarperDruidSkeleton2, 0)
                            Ext.Timer.WaitFor(300, function()
                                Osi.SetOnStage(E.HarperDruid7, 1)
                                Osi.PlayEffect(E.HarperDruid7, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
                                Osi.SetOnStage(E.HarperDruidSkeleton7, 0)
                            end)
                        end)
                    end)
                end)
            end)
        end)
    end)
end

SCL.RaiseDruids = RaiseDruids

-- ==================================== 6. Meazel ambush ====================================

--Meazels Ambush
local function MeazelsAmbush()
    -- Already coming, or the last one's already out
    if running.Meazels or not NeverAppeared(E.MeazelAmbush4) then
        return
    end
    running.Meazels = true
    Log("Meazel ambush")
    Osi.SetOnStage(E.MeazelAmbushTrigger, 0)
    Osi.SetOnStage(E.MeazelAmbush1, 1)
    Osi.PlayEffect(E.MeazelAmbush1, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
    Ext.Timer.WaitFor(1500, function()
        Osi.SetOnStage(E.MeazelAmbush2, 1)
        Osi.PlayEffect(E.MeazelAmbush2, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
        Ext.Timer.WaitFor(2000, function()
            Osi.SetOnStage(E.MeazelAmbush3, 1)
            Osi.PlayEffect(E.MeazelAmbush3, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
            Ext.Timer.WaitFor(400, function()
                Osi.SetOnStage(E.MeazelAmbush4, 1)
                Osi.PlayEffect(E.MeazelAmbush4, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 2)
            end)
        end)
    end)
end

SCL.MeazelsAmbush = MeazelsAmbush

-- ==================================== 7. A lost child ====================================

--Child Wraith Event
local function ChildWraithEvent()
    -- Already turning, or already turned
    if running.ChildWraith or not NeverAppeared(E.ChildWraithUndead) then
        return
    end
    running.ChildWraith = true
    Log("Child wraith turning")
    Ext.Timer.WaitFor(1500, function()
        ApplyStatus_SpeakOverhead(E.ChildWraithKid, "MMM_CHILDWRAITHSPEAK1")
        Ext.Timer.WaitFor(2500, function()
            Osi.PlayEffectAtPosition("55015577-edce-13a7-bfc7-a71f41994b01", 140.89486694336, 55.865234375,
                65.303916931152, 1)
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
    if Osi.GetFlag(Act2ChildWraithFlag, Null) == 1 then
        return
    end
    Osi.SetFlag(Act2ChildWraithFlag, Null, 0, 1)
    ChildWraithEvent()
    local CWEntity = Ext.Entity.Get(E.ChildWraithKid)
    local CWpos = CWEntity.Transform.Transform.Translate
    for _, entity in ipairs(Ext.Entity.GetAllEntitiesWithComponent("BaseHp")) do
        Playeruuid = entity.Uuid.EntityUuid
        if Osi.IsPlayer(Playeruuid) == 1 then
            local CWtarget = entity.Transform.Transform.Translate
            local distance = math.sqrt((CWpos[1] - CWtarget[1]) ^ 2 + (CWpos[2] - CWtarget[2]) ^ 2 +
                (CWpos[3] - CWtarget[3]) ^ 2)
            if distance <= 30 then
                Log("%s rolls Arcana for the child wraith", Playeruuid)
                Osi.RequestPassiveRoll(Playeruuid, E.ChildWraithKid, "", "Arcana",
                    "Act1_Challenging_5e7ff0e9-6c80-459c-a636-3a3e8417a61a", 0, "ChildWrathRoll")
            end
        end
    end
end

function SCL.ChildWraithSeen(character, targetcharacter)
    if UUID(character) == UUID(E.ChildWraithKid) and
        Osi.IsTagged(targetcharacter, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
        ChildWraithSpotted()
    end
end

function SCL.ChildWraithRollResult(roller, resultType)
    Log("Child wraith roll by %s: %s", roller, resultType == 1 and "spotted" or "missed")
    if resultType == 1 then
        -- TODO: Localise?
        Osi.ShowNotification(roller, "You sense evil magic at work in the child.")
        PreparedBoost(12)
    end
end

-- ==================================== 8. Crazed squirrel chest ====================================

--Crazed Squirrels
local function CrazedSquirrelEvent()
    -- Already coming, or the last batch is already out
    if running.Squirrels or not NeverAppeared(E.CrazedSquirrel14) then
        return
    end
    running.Squirrels = true
    Log("Crazed squirrels")
    Ext.Timer.WaitFor(200, function()
        Osi.SetOnStage(E.CrazedSquirrel1, 1)
        Osi.SetOnStage(E.CrazedSquirrel10, 1)
        Ext.Timer.WaitFor(300, function()
            Osi.SetOnStage(E.CrazedSquirrel6, 1)
            Osi.SetOnStage(E.CrazedSquirrel11, 1)
            Ext.Timer.WaitFor(500, function()
                Osi.SetOnStage(E.CrazedSquirrel8, 1)
                Osi.SetOnStage(E.CrazedSquirrel15, 1)
                Ext.Timer.WaitFor(100, function()
                    Osi.SetOnStage(E.CrazedSquirrel4, 1)
                    Osi.SetOnStage(E.CrazedSquirrel13, 1)
                    Ext.Timer.WaitFor(400, function()
                        Osi.SetOnStage(E.CrazedSquirrel5, 1)
                        Osi.SetOnStage(E.CrazedSquirrel12, 1)
                        Osi.SetOnStage(E.CrazedSquirrel2, 1)
                        Ext.Timer.WaitFor(700, function()
                            Osi.SetOnStage(E.CrazedSquirrel3, 1)
                            Osi.SetOnStage(E.CrazedSquirrel9, 1)
                            Osi.SetOnStage(E.CrazedSquirrel7, 1)
                            Osi.SetOnStage(E.CrazedSquirrel14, 1)
                        end)
                    end)
                end)
            end)
        end)
    end)
end

-- Opened or broken
function SCL.SquirrelChest(item)
    if UUID(item) == UUID(E.SquirrelChest) then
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
        ApplyStatus_SpeakOverhead(E.EllieMay, "MMM_ELLIEMAYSPEAK1")
        Ext.Timer.WaitFor(3000, function()
            Osi.SetHasDialog(E.EllieMay, 1)
            for i, v in ipairs(Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter")) do
                Ext.Timer.WaitFor(100, function()
                    local EllieMayTextBox = v.Uuid.EntityUuid
                    if Osi.IsPlayer(EllieMayTextBox) == 1 then
                        Osi.OpenMessageBox(EllieMayTextBox,
                            Osi.ResolveTranslatedString("ha6267b39ga602g434cg9db1g557da2a3e17b"))
                    end
                end)
            end
        end)
    end)
end

-- Put it back in her grave and she thanks you
function SCL.RingReturned(object, inventoryHolder)
    if UUID(object) == UUID(E.RobberWifeRing) and UUID(inventoryHolder) == UUID(E.RobberWifeGrave) then
        ReturnRingEvent()
    end
end

function SCL.EllieMayTalk(target, player)
    if UUID(target) == UUID(E.EllieMay) then
        Log("Talked to Ellie May, blessing given")
        Osi.ApplyStatus(player, "MMM_ELLIEMAYBLESSING", -1, 1)
        Osi.SetOnStage(E.EllieMay, 0)
    end
end

-- ==================================== 11. Balthazar event #1 ====================================

local BalthyZombies = { E.BalthazarZombie1, E.BalthazarZombie2, E.BalthazarZombie3, E.BalthazarZombie4, E.BalthazarZombie5 }

--First Balthazar Event
local function BalthazarEventTown()
    -- Already going, or the last zombie's already up
    if running.BalthazarTown or not NeverAppeared(E.BalthazarZombie5) then
        return
    end
    running.BalthazarTown = true
    Log("Balthazar event #1 started")
    Osi.SetOnStage(E.BalthazerTrigger1, 0)
    Ext.Timer.WaitFor(500, function()
        Osi.SetOnStage(E.BalthazarEvent1, 1)
        Osi.PlayEffect(E.BalthazarEvent1, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 4)
        Ext.Timer.WaitFor(3000, function()
            ApplyStatus_SpeakOverhead(E.BalthazarEvent1, "MMM_BALTHAZARSPEAK1")
            Ext.Timer.WaitFor(4000, function()
                Osi.PlayEffectAtPosition("55015577-edce-13a7-bfc7-a71f41994b01", -19.632179260254, 27.7001953125,
                    217.4959564209, 1)
                Ext.Timer.WaitFor(900, function()
                    Osi.SetOnStage(E.BalthazarEvent1, 0)
                    Osi.RemoveStatus(E.GraveyardTorch1, "BURNING")
                    Osi.RemoveStatus(E.GraveyardTorch2, "BURNING")
                    Osi.RemoveStatus(E.GraveyardTorch3, "BURNING")
                    Osi.RemoveStatus(E.GraveyardTorch4, "BURNING")
                    Osi.RemoveStatus(E.GraveyardTorch5, "BURNING")
                    Osi.RemoveStatus(E.GraveyardTorch6, "BURNING")
                    Osi.RemoveStatus(E.GraveyardTorch7, "BURNING")
                    Ext.Timer.WaitFor(1500, function()
                        Osi.SetOnStage(E.BalthazarZombie1, 1)
                        Osi.PlayEffect(E.BalthazarZombie1, "0fd4132b-444c-a82d-d844-c4ee70706def", "", 4)
                        Ext.Timer.WaitFor(250, function()
                            Osi.SetOnStage(E.BalthazarZombie2, 1)
                            Osi.PlayEffect(E.BalthazarZombie2, "0fd4132b-444c-a82d-d844-c4ee70706def", "", 4)
                            Ext.Timer.WaitFor(300, function()
                                Osi.SetOnStage(E.BalthazarZombie3, 1)
                                Osi.PlayEffect(E.BalthazarZombie3, "0fd4132b-444c-a82d-d844-c4ee70706def", "", 4)
                                Ext.Timer.WaitFor(150, function()
                                    Osi.SetOnStage(E.BalthazarZombie4, 1)
                                    Osi.PlayEffect(E.BalthazarZombie4, "0fd4132b-444c-a82d-d844-c4ee70706def", "", 4)
                                    Ext.Timer.WaitFor(300, function()
                                        Osi.SetOnStage(E.BalthazarZombie5, 1)
                                        Osi.PlayEffect(E.BalthazarZombie5, "0fd4132b-444c-a82d-d844-c4ee70706def", "", 4)
                                    end)
                                end)
                            end)
                        end)
                    end)
                end)
            end)
        end)
    end)
end

local function ZombieSpeakSelector1()
    Ext.Timer.WaitFor(15000, function()
        if Osi.IsDead(E.BalthazarZombie1) == 0 then
            ZombieSpeakRoll1 = Ext.Math.Random(1, 10)
            if ZombieSpeakRoll1 == 1 then
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 2 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie1, "MMM_ZOMBIESPEAKTEXT1")
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 3 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie1, "MMM_ZOMBIESPEAKTEXT2")
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 4 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie1, "MMM_ZOMBIESPEAKTEXT3")
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 5 then
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 6 then
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 7 then
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 8 then
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 9 then
                ZombieSpeakSelector1()
            elseif ZombieSpeakRoll1 == 10 then
                ZombieSpeakSelector1()
            end
        end
    end)
end

local function ZombieSpeakSelector2()
    Ext.Timer.WaitFor(14500, function()
        if Osi.IsDead(E.BalthazarZombie2) == 0 then
            ZombieSpeakRoll2 = Ext.Math.Random(1, 10)
            if ZombieSpeakRoll2 == 1 then
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 2 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie2, "MMM_ZOMBIESPEAKTEXT1")
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 3 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie2, "MMM_ZOMBIESPEAKTEXT2")
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 4 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie2, "MMM_ZOMBIESPEAKTEXT3")
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 5 then
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 6 then
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 7 then
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 8 then
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 9 then
                ZombieSpeakSelector2()
            elseif ZombieSpeakRoll2 == 10 then
                ZombieSpeakSelector2()
            end
        end
    end)
end

local function ZombieSpeakSelector3()
    Ext.Timer.WaitFor(12200, function()
        if Osi.IsDead(E.BalthazarZombie3) == 0 then
            ZombieSpeakRoll3 = Ext.Math.Random(1, 10)
            if ZombieSpeakRoll3 == 1 then
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 2 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie3, "MMM_ZOMBIESPEAKTEXT1")
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 3 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie3, "MMM_ZOMBIESPEAKTEXT2")
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 4 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie3, "MMM_ZOMBIESPEAKTEXT3")
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 5 then
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 6 then
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 7 then
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 8 then
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 9 then
                ZombieSpeakSelector3()
            elseif ZombieSpeakRoll3 == 10 then
                ZombieSpeakSelector3()
            end
        end
    end)
end

local function ZombieSpeakSelector4()
    Ext.Timer.WaitFor(10300, function()
        if Osi.IsDead(E.BalthazarZombie4) == 0 then
            ZombieSpeakRoll4 = Ext.Math.Random(1, 10)
            if ZombieSpeakRoll4 == 1 then
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 2 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie4, "MMM_ZOMBIESPEAKTEXT1")
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 3 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie4, "MMM_ZOMBIESPEAKTEXT2")
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 4 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie4, "MMM_ZOMBIESPEAKTEXT3")
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 5 then
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 6 then
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 7 then
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 8 then
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 9 then
                ZombieSpeakSelector4()
            elseif ZombieSpeakRoll4 == 10 then
                ZombieSpeakSelector4()
            end
        end
    end)
end

local function ZombieSpeakSelector5()
    Ext.Timer.WaitFor(8800, function()
        if Osi.IsDead(E.BalthazarZombie5) == 0 then
            ZombieSpeakRoll5 = Ext.Math.Random(1, 10)
            if ZombieSpeakRoll5 == 1 then
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 2 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie5, "MMM_ZOMBIESPEAKTEXT1")
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 3 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie5, "MMM_ZOMBIESPEAKTEXT2")
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 4 then
                ApplyStatus_SpeakOverhead(E.BalthazarZombie5, "MMM_ZOMBIESPEAKTEXT3")
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 5 then
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 6 then
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 7 then
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 8 then
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 9 then
                ZombieSpeakSelector5()
            elseif ZombieSpeakRoll5 == 10 then
                ZombieSpeakSelector5()
            end
        end
    end)
end

-- Zombies mutter while they're fighting. Once per session, a second fight would stack a second set of loops
local function StartZombieChatter()
    if running.ZombieChatter then
        return
    end
    running.ZombieChatter = true
    Log("Zombie chatter started")
    ZombieSpeakSelector1()
    ZombieSpeakSelector2()
    ZombieSpeakSelector3()
    ZombieSpeakSelector4()
    ZombieSpeakSelector5()
end

-- Saved so the torches only get relit the once, even across loads
Ext.Vars.RegisterModVariable(ModuleUUID, "GraveyardTorchesRelit", { Server = true, Client = false, SyncToClient = false, Persistent = true })

-- Balthazar puts the graveyard torches out, they come back once all his zombies are dead
local function RelightGraveyardTorches()
    local vars = Ext.Vars.GetModVariables(ModuleUUID)
    if vars.GraveyardTorchesRelit or not AllDead(BalthyZombies) then
        return
    end
    vars.GraveyardTorchesRelit = true
    Log("All Balthazar's zombies dead, torches relit")
    Osi.ApplyStatus(E.GraveyardTorch1, "BURNING", -1, 1)
    Osi.ApplyStatus(E.GraveyardTorch2, "BURNING", -1, 1)
    Osi.ApplyStatus(E.GraveyardTorch3, "BURNING", -1, 1)
    Osi.ApplyStatus(E.GraveyardTorch4, "BURNING", -1, 1)
    Osi.ApplyStatus(E.GraveyardTorch5, "BURNING", -1, 1)
    Osi.ApplyStatus(E.GraveyardTorch6, "BURNING", -1, 1)
    Osi.ApplyStatus(E.GraveyardTorch7, "BURNING", -1, 1)
end

SCL.BalthazarEventTown = BalthazarEventTown
SCL.RelightGraveyardTorches = RelightGraveyardTorches

-- He's not there to fight, hitting him just loses you your turn
function SCL.BalthazarAttacked(defender, attackerOwner)
    if UUID(defender) == UUID(E.BalthazarEvent1) then
        Log("%s attacked Balthazar and loses their turn", attackerOwner)
        Osi.UseSpell(E.BalthazarEvent1, "CURSE_SKIP_TURN", attackerOwner)
    end
end

function SCL.ZombieChatterFight(object)
    if UUID(object) == UUID(E.BalthazarZombie1) then
        StartZombieChatter()
    end
end

-- ==================================== 12. Spider King ====================================

--Spider King Chestburster
local function SpiderKingTransform()
    if Osi.GetFlag(Act2SpiderKingFlag, Null) == 1 then
        return
    end
    Osi.SetFlag(Act2SpiderKingFlag, Null, 0, 1)
    Log("Spider King turns into the chestburster")
    local x, y, z = Osi.GetPosition(E.SpiderKing)
    if Osi.IsDead(E.SpiderKing) == 0 then
        Osi.Die(E.SpiderKing, 5, Null, 0, 1, 500)
    end
    local burster = Osi.CreateAt(E.SpiderKingChestburster, x, y, z, 0, 1, "")
    Log("Chestburster spawned: %s", burster)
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
        Log("Tiny spider spawned: %s", spider)
    end
end

local function SpiderKingTurn()
    if Osi.IsDead(E.SpiderKing) == 1 then
        return
    end
    if Osi.IsInCombat(E.SpiderKing) == 1 then
        if Osi.GetFlag(Act2SpiderKingWave1Flag, Null) == 0 then
            Osi.SetFlag(Act2SpiderKingWave1Flag, Null, 0, 1)
            Log("Spider King: more spiders")
            ApplyStatus_SpeakOverhead(E.SpiderKing, "MMM_MORESPIDERS")
            SummonTinySpiders(4)
        elseif Osi.GetFlag(Act2SpiderKingWave2Flag, Null) == 0 then
            Osi.SetFlag(Act2SpiderKingWave2Flag, Null, 0, 1)
            Log("Spider King: even more spiders")
            ApplyStatus_SpeakOverhead(E.SpiderKing, "MMM_EVENMORESPIDERS")
            SummonTinySpiders(4)
        else
            Log("Spider King: two more")
            SummonTinySpiders(2)
        end
    end
    -- Bug Fix: Moved into SpiderKingTransform() so the spider also spawns if Plouf is killed before his turn
    if Osi.GetHitpoints(E.SpiderKing) <= 100 then
        SpiderKingTransform()
    end
end

function SCL.SpiderKingTurnStarted(object)
    if UUID(object) == UUID(E.SpiderKing) then
        SpiderKingTurn()
    end
end

--Spider King killed outright
function SCL.SpiderKingDied(character)
    if UUID(character) == UUID(E.SpiderKing) then
        SpiderKingTransform()
    end
end

-- ==================================== 13. Balthazar event #2 ====================================

--Second Balthazar Event
local function BalthazarEventMausoleum()
    -- Already going, or the skeleton boss is already out
    if running.BalthazarMausoleum or not NeverAppeared(E.BalthazarSkeletonBoss) then
        return
    end
    running.BalthazarMausoleum = true
    Log("Balthazar event #2 started")
    Osi.SetOnStage(E.BalthazerTrigger2, 0)
    Ext.Timer.WaitFor(500, function()
        Osi.SetOnStage(E.BalthazarEvent2, 1)
        Osi.PlayEffect(E.BalthazarEvent2, "3c48f934-629d-0e94-4b6f-66f359cafb03", "", 4)
        local SkeletonSpawnAura = Osi.PlayLoopEffectAtPosition("05e6b214-4477-644e-5c88-ac9a488bdc1e", -155.55741882324,
            31.7490234375, 70.596000671387, 1)
        Ext.Timer.WaitFor(3000, function()
            ApplyStatus_SpeakOverhead(E.BalthazarEvent2, "MMM_BALTHAZARSPEAK2")
            Ext.Timer.WaitFor(4000, function()
                Osi.PlayEffectAtPosition("55015577-edce-13a7-bfc7-a71f41994b01", -155.74822998047, 31.6103515625,
                    64.118644714355, 1)
                Ext.Timer.WaitFor(900, function()
                    Osi.SetOnStage(E.BalthazarEvent2, 0)
                    Ext.Timer.WaitFor(100, function()
                        Osi.SetOnStage(E.BalthazarSkeletonBoss, 1)
                        Osi.PlayEffect(E.BalthazarSkeletonBoss, "0fd4132b-444c-a82d-d844-c4ee70706def", "", 4)
                        Osi.CharacterMoveToPosition(E.BalthazarSkeletonBoss, -155.67816162109, 31.529359817505,
                            62.25838470459, "Walk", "", 0)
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
    if UUID(character) == UUID(E.BalthazerTrigger2) and
        Osi.IsTagged(targetcharacter, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
        BalthazarEventMausoleum()
    end
end

-- ==================================== 14. Team Trajectile event #3 ====================================

--Pixie Talking
-- local function PixieTalking()
--     if Osi.IsOnStage(ThiefPixie) == 1 then
--         ApplyStatus_SpeakOverhead(ThiefPixie, "MMM_THIEFPIXIESPEAK")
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
    ApplyStatus_SpeakOverhead(E.ThiefPixie, "MMM_THIEFPIXIESPEAK2")
    Ext.Timer.WaitFor(3000, function()
        Osi.PlayEffect(E.ThiefPixie, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
        Ext.Timer.WaitFor(500, function()
            Osi.SetOnStage(E.ThiefPixie, 0)
        end)
    end)
end

SCL.ThiefPixieLeaves = ThiefPixieLeaves

-- They get knocked down, get back up and run for it
function SCL.TrajectileDied(character)
    if UUID(character) == UUID(E.Adam2) then
        Osi.SetFlag(Act2AdamFlag, Null, 0, 1)
        Log("Team Trajectile: Adam goes down and runs for it")
        Osi.SetCanFight(E.Adam2, 0)
        Osi.Resurrect(E.Adam2, "", 0)
        Osi.AddBoosts(E.Adam2, "Invulnerable", "", E.Adam2)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Adam2, -279.90866088867, -31.235313415527, -888.38409423828, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Adam2, "MMM_ADAMRUNAWAY1")
            Osi.ApplyStatus(E.Adam2, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Adam2, -279.90866088867, -31.235313415527, -888.38409423828, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Adam2, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Adam2, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Liam2) then
        Osi.SetFlag(Act2LiamFlag, Null, 0, 1)
        Log("Team Trajectile: Liam goes down and runs for it")
        Osi.SetCanFight(E.Liam2, 0)
        Osi.Resurrect(E.Liam2, "", 0)
        Osi.AddBoosts(E.Liam2, "Invulnerable", "", E.Liam2)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Liam2, -279.90866088867, -31.235313415527, -888.38409423828, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Liam2, "MMM_LIAMRUNAWAY1")
            Osi.ApplyStatus(E.Liam2, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Liam2, -279.90866088867, -31.235313415527, -888.38409423828, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Liam2, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Liam2, 0)
                    end)
                end)
            end)
        end)
    end
    if UUID(character) == UUID(E.Mike2) then
        Osi.SetFlag(Act2MikeFlag, Null, 0, 1)
        Log("Team Trajectile: Mike goes down and runs for it")
        Osi.SetCanFight(E.Mike2, 0)
        Osi.Resurrect(E.Mike2, "", 0)
        Osi.AddBoosts(E.Mike2, "Invulnerable", "", E.Mike2)
        Ext.Timer.WaitFor(2000, function()
            Osi.CharacterMoveToPosition(E.Mike2, -279.90866088867, -31.235313415527, -888.38409423828, "Sprint", "", 0)
            ApplyStatus_SpeakOverhead(E.Mike2, "MMM_MIKERUNAWAY1")
            Osi.ApplyStatus(E.Mike2, "MMM_IGNOREAOO", 60, 1, "")
            Ext.Timer.WaitFor(2500, function()
                Osi.CharacterMoveToPosition(E.Mike2, -279.90866088867, -31.235313415527, -888.38409423828, "Sprint", "", 0)
                Ext.Timer.WaitFor(4000, function()
                    Osi.PlayEffect(E.Mike2, "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2", "", 1)
                    Ext.Timer.WaitFor(500, function()
                        Osi.SetOnStage(E.Mike2, 0)
                    end)
                end)
            end)
        end)
    end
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
    if Osi.GetFlag(Act2ChildWraithFlag, Null) == 1 then
        ChildWraithEvent()
    end
    -- Ellie May only gets her dialog 5s after appearing, so if she's out make sure she can be talked to
    if Osi.IsOnStage(E.EllieMay) == 1 then
        Osi.SetHasDialog(E.EllieMay, 1)
    end
end

-- ==================================== Listeners ====================================

function SCL.OnEnteredCombat(object, combat)
    SCL.ZombieChatterFight(object) -- 11
end

function SCL.OnTurnStarted(object)
    SCL.SpiderKingTurnStarted(object) -- 12
end

function SCL.OnAttackedBy(defender, attackerOwner)
    SCL.BalthazarAttacked(defender, attackerOwner) -- 11
end

function SCL.OnCombatEnded(combatGuid)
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

local StatusHandlers = {
    MMM_DETECTION_UNDEADDRUIDS   = function() SCL.RaiseDruids() end,        -- 4
    MMM_DETECTION_MEAZELS        = function() SCL.MeazelsAmbush() end,      -- 6
    MMM_DETECTION_BALTHAZAR      = function() SCL.BalthazarEventTown() end, -- 11
    MMM_DETECTION_THIEFTRIOPIXIE = function(object)                         -- 14
        if Osi.IsTagged(object, "9f55390e-06b7-4f43-9b20-c96b7ee8462e") == 1 then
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

function SCL.OnRollResult(eventName, roller, rollsubject, resultType)
    local handler = RollHandlers[eventName]
    if handler then
        handler(roller, resultType)
    end
end

function SCL.OnUseStarted(character, item)
    SCL.ToiletDoorUsed(character, item) -- 2
    SCL.SquirrelChest(item)             -- 8
end

function SCL.OnDestroyedBy(item, destroyer)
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
    if Osi.GetFlag(InitiateAct2, Null) == 0 then
        Osi.SetFlag(InitiateAct2, Null, 0, 1)
        Log("First visit, setting up")
        InitiateMonstersShadowlands()
    end
    ModifyMonstersShadowlands()
    ToiletGuyTrigger()
    -- PixieTalking()
    ResumeInterruptedEvents()
end

-- ==================================== Return ====================================

return SCL
