-- ==================================== Mimics ====================================
-- Every act's mimic chests in one place. On the first visit to a level each chest rolls:
-- 1 in 5 becomes a mimic, 2 in 5 get hidden, the rest stay as normal chests.
-- Load with: local Mimics = Ext.Require("MonsterJam/Common/Mimics.lua")
-- TODO: Some chests are smaller than the mimic, so it looks oversized and can get nudged off the chest position

local Null    = Ext.Require("MonsterJam/Common/Data.lua").Null
local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")

local UUID   = Helpers.UUID
local Log    = Helpers.Logger("Mimics")
local Mimics = {}

local GetMimics, SetMimics = Helpers.EventState("Mimics", Log)

-- The mimic chests still waiting on the level you're on, by UUID. Saved per level so they survive a load
local currentLevel
local sleeping = {}

-- Keyed by the level name LevelGameplayStarted gives
local Levels = {
    -- Act 1: Wilderness, Underdark, Grymforge
    WLD_Main_A = {
        flag = "MMM_Act1_Mimics_cebdd7f4-380d-4cf3-9789-a182d7df0c24",
        status = "MMM_MIMIC1",
        mimic = "MMM_ACT1MIMIC_de1e25f5-fa08-430a-aaf8-e0cc80406ba6",
        chests = {
            "MMM_ACT1CHEST_6bce32e3-8b70-4a61-adde-49a8a15a51e4",
            "MMM_ACT1CHEST_76105be3-32e8-47af-a349-472a5bb4bedc",
            "MMM_ACT1CHEST_24d5a7df-86c4-42e4-8ab0-4608597ed46a",
            "MMM_ACT1CHEST_7697cae3-4d92-4690-9668-7e9a9f780801",
            "MMM_ACT1CHEST_4a88d86b-1c54-40c7-82bd-db49be0465bc",
            "MMM_ACT1CHEST_a28b7500-27a9-4cb3-af6f-1e4b1b22ad6f",
            "MMM_ACT1CHEST_e8608a5f-05b5-45a6-82e8-a0f796ed03c9",
            "MMM_ACT1CHEST_3a7cd481-8709-47b8-a6f1-aab9a3df12bf",
            "MMM_ACT1CHEST_eaa884a3-efd1-4cf2-ac58-7bc59da0b88a",
            "MMM_ACT1CHEST_a47cebed-1d30-4b99-857b-b29565553359",
            "MMM_ACT1CHEST_42a9cbf6-11ac-4e9d-83a0-1719378d7016",
            "MMM_ACT1CHEST_480b028a-7d81-452b-95d3-583b446224e5",
            "MMM_ACT1CHEST_997f3c18-8fc6-4692-a96f-7b8873a7adc8",
            "MMM_ACT1CHEST_aec3d70d-e607-48db-bea0-1e55cf496481",
            "MMM_ACT1CHEST_5d4679f9-c7fe-44e5-a8f2-dec79decd51d",
            "MMM_ACT1CHEST_ed253ca1-0d8c-4b8f-ae90-8e0bc80b3e2b",
        },
    },
    -- Act 1: Mountain Pass and Creche
    CRE_Main_A = {
        flag = "MMM_Act1B_Mimics_e1554499-db23-4a02-b4fa-0a50e8ea2543",
        status = "MMM_MIMIC1B",
        mimic = "MMM_ACT1MIMIC_de1e25f5-fa08-430a-aaf8-e0cc80406ba6",
        chests = {
            "MMM_ACT1BCHEST_22aca5c2-6335-4161-833d-a809e1455554",
            "MMM_ACT1BCHEST_c0fec1c4-45ad-457f-b677-5916e3654866",
            "MMM_ACT1BCHEST_e91c0289-438d-4353-be34-3e9aee9e78d3",
            "MMM_ACT1BCHEST_48788b47-4a51-4ae7-a31d-5280183714d8",
            "MMM_ACT1BCHEST_d922bfae-1d48-457f-af5e-007afd466397",
            "MMM_ACT1BCHEST_e8c10bb7-9cc6-4fd7-8988-f9f3a2f66779",
            "MMM_ACT1BCHEST_954a4263-46c7-409d-8c79-d69f953f47aa",
            "MMM_ACT1BCHEST_19a27cb0-e783-4a12-91ae-ca4d9a0405ff",
            "MMM_ACT1BCHEST_cab7d4e4-2064-4922-94de-5f2c537d65c2",
        },
    },
    -- Act 2: Shadow-Cursed Lands
    SCL_Main_A = {
        flag = "MMM_Act2_Mimics_0d8437a9-e234-47cf-9498-bebe14ed8d78",
        status = "MMM_MIMIC2",
        mimic = "MMM_ACT2MIMIC_95a8f34e-f91c-4763-b947-b16751ff6378",
        chests = {
            "MMM_ACT2CHEST_1d9926fd-e69c-4cde-8ec9-ccaf5f0825da",
            "MMM_ACT2CHEST_fafb1cd4-4d93-4264-8251-1e597cde58e9",
            "MMM_ACT2CHEST_04c52d4d-7bc1-4dc2-be6e-e3024370d46b",
            "MMM_ACT2CHEST_4f98b9c3-a472-4e17-98b8-544f0613f3b5",
            "MMM_ACT2CHEST_fa56edea-8448-49c4-bd9b-e75334d2b475",
            "MMM_ACT2CHEST_d8541621-cd1c-49fc-8041-245a397559a6",
            "MMM_ACT2CHEST_3d79243b-6538-4731-a5e1-6847b3869782",
            "MMM_ACT2CHEST_6d68711b-05a6-43e2-a09a-4597c1150934",
            "MMM_ACT2CHEST_ed245a2c-78fc-463a-8927-bd3863a59a52",
            "MMM_ACT2CHEST_b15a24f4-a019-4659-bfa3-1507b305f9cc",
            "MMM_ACT2CHEST_4ef6a7ea-4539-4ca8-93d4-600c721d5d82",
            "MMM_ACT2CHEST_7579212d-f056-4820-85cc-47be9a11ae9a",
            "MMM_ACT2CHEST_93ac0962-ee20-4f56-b527-f0ad7747af7b",
            "MMM_ACT2CHEST_6304f8d8-884f-445e-9c52-1a026e94ab8c",
            "MMM_ACT2CHEST_8da172fb-93b8-44c2-9128-d6e974c3a060",
            "MMM_ACT2CHEST_bba7e81d-3512-4eaf-9cab-311658508455",
            "MMM_ACT2CHEST_83e17915-f572-483f-aaa4-d50ab5453bff",
            "MMM_ACT2CHEST_b5dafc12-97da-40c2-9b05-60e241ecadec",
            "MMM_ACT2CHEST_e1f69e6f-2dbe-46b2-a73b-e42a1237c042",
            "MMM_ACT2CHEST_9b290aeb-8bc5-42d3-a005-0c26114f1751",
            "MMM_ACT2CHEST_17603e87-514c-4599-a416-6901a669378f",
            "MMM_ACT2CHEST_ca7fd4c6-d1d4-41ce-bc8f-70e921847c1a",
            "MMM_ACT2CHEST_4d53d39c-68a5-4434-9f30-43ffb28f32f0",
            "MMM_ACT2CHEST_687838b8-464e-4d33-921c-36ce0d58c6f0",
            "MMM_ACT2CHEST_2d0804ea-f40f-4b53-8b62-7eebd00327ee",
            "MMM_ACT2CHEST_8f16c67c-9fb2-48e8-bc8a-1fd175315c41",
            "MMM_ACT2CHEST_7b603e5e-a651-4c09-ad9e-0c125df0af1a",
            "MMM_ACT2CHEST_9f7c246d-841b-4d59-bc0c-540552a6e21f",
            "MMM_ACT2CHEST_196142f3-de41-481e-a221-6ceb301f273a",
            "MMM_ACT2CHEST_66414d7d-4f34-476d-b1be-5a3dbb7ed2ff",
            "MMM_ACT2CHEST_ede6087f-89ed-486d-bb27-e923c3b0bcd7",
            "MMM_ACT2CHEST_e23dbf01-375f-46e0-9a3d-a193c454a4d7",
            "MMM_ACT2CHEST_7a786fbd-d02d-4bd2-a14f-f7606a9d4c9b",
        },
    },
    -- Act 3: Rivington
    BGO_Main_A = {
        flag = "MMM_Act3_Mimics_6eb1cc13-8597-411c-b43c-68cac6e42ebe",
        status = "MMM_MIMIC3",
        mimic = "MMM_ACT3MIMIC_c3a019a8-bbae-4591-ad10-0f45580be467",
        chests = {
            "MMM_ACT3ACHEST_7716db14-e9a1-410f-b214-b24526112811",
            "MMM_ACT3ACHEST_a4bfefc2-f3e0-4462-8315-9884cb21f35e",
            "MMM_ACT3ACHEST_bffa505b-2465-46b1-b150-a6240899ac87",
            "MMM_ACT3ACHEST_a376e66b-2321-4baf-b197-2a986ad86e28",
            "MMM_ACT3ACHEST_9879e58d-a6de-4938-82cd-f135559e8965",
            "MMM_ACT3ACHEST_bb5a1b88-7354-4bbd-9e1a-568da411de68",
            "MMM_ACT3ACHEST_e29549c9-c60e-434a-913b-4790ccc7402b",
            "MMM_ACT3ACHEST_ead92772-2b52-41d9-9474-b0b7c02d2e89",
            "MMM_ACT3ACHEST_3b577bba-fbb2-45dc-a197-f9a344d33e40",
            "MMM_ACT3ACHEST_7691ad55-f418-4c24-ab10-431439fddd17",
            "MMM_ACT3ACHEST_c40be486-b6de-44ba-927e-fa7355389cce",
            "MMM_ACT3ACHEST_10f5ae46-6771-4db6-9f0c-0e6b313ab348",
            "MMM_ACT3ACHEST_5be1cf07-3c5f-4dc5-ac3d-f4ec97965974",
            "MMM_ACT3ACHEST_57ef76dc-4794-43bc-b513-0a4fef47a9f0",
            "MMM_ACT3ACHEST_f911e055-9b88-466b-bd34-813333d2cff3",
            "MMM_ACT3ACHEST_bd0f24b2-7d56-47cc-97b1-a14bac41f63a",
        },
    },
    -- Act 3: Lower City
    CTY_Main_A = {
        flag = "MMM_Act3B_Mimics_4b0dc035-7f21-4432-a9ba-36e1897a758c",
        status = "MMM_MIMIC3B",
        mimic = "MMM_ACT3MIMIC_c3a019a8-bbae-4591-ad10-0f45580be467",
        chests = {
            "MMM_ACT3BCHEST_5adb8ba4-48c2-4b99-a10e-75832ca94dae",
            "MMM_ACT3BCHEST_ca61ec9a-b78d-4e07-b3e6-745449a10e81",
            "MMM_ACT3BCHEST_0342ae23-252e-4238-9efb-9088d2fad031",
            "MMM_ACT3BCHEST_641283e8-bb0f-4bcb-bc6d-8c96da4f8596",
            "MMM_ACT3BCHEST_022345f9-7f21-472b-9cd8-41b46c327291",
            "MMM_ACT3BCHEST_58c38d01-6e0b-44f0-882a-063b1f116fd0",
            "MMM_ACT3BCHEST_4686c2ac-42b6-4cb2-ae5c-125fad3efba9",
            "MMM_ACT3BCHEST_eab4bbd8-cba4-472e-b578-42da33922578",
            "MMM_ACT3BCHEST_06f881be-083d-4bf1-882b-a3df31d63c25",
            "MMM_ACT3BCHEST_672c0869-fc0b-4b84-bd9e-a356c3dd2bcd",
            "MMM_ACT3BCHEST_c63d0e70-21f8-4a84-b9f0-abd97470b07c",
            "MMM_ACT3BCHEST_f3cba79b-541c-454d-8f1a-7c2deaf72fab",
            "MMM_ACT3BCHEST_5cec3081-ad12-43d2-9a82-cacc37a18528",
            "MMM_ACT3BCHEST_da01fc10-df4c-45c1-8cc4-f3e1717fe98d",
            "MMM_ACT3BCHEST_9cedcedb-0b4e-4be9-a884-323d9b074354",
            "MMM_ACT3BCHEST_fc0627a9-f449-43cf-ac41-100cf52d0be7",
            "MMM_ACT3BCHEST_c6e6bca1-fb2a-416a-b896-40eaa18c05e9",
            "MMM_ACT3BCHEST_5e258802-dcdc-4d6a-af41-dbf0ef2d08a3",
            "MMM_ACT3BCHEST_9446674c-75fd-4fdc-a37a-74e1da4b3e13",
            "MMM_ACT3BCHEST_cdde16d3-ccca-4fdf-8909-cc2ce9a58b90",
            "MMM_ACT3BCHEST_0e4766df-f66a-4809-afde-6f0353f9ea2d",
            "MMM_ACT3BCHEST_241c8f4a-c774-4685-be0d-45dea19da3df",
            "MMM_ACT3BCHEST_ac0ddcbc-080e-4f8c-85ae-c2f55bee5291",
            "MMM_ACT3BCHEST_ef30068d-4df3-4621-9a3a-36aeac847203",
            "MMM_ACT3BCHEST_2f210f8d-e8bd-4dd4-881e-7f2a2b820cf6",
            "MMM_ACT3BCHEST_bb8316c7-1b26-4555-9d52-bd4687de6172",
        },
    },
}

-- Roll every chest on the level, once per save
function Mimics.Create(levelName)
    sleeping = {}
    local level = Levels[levelName]
    currentLevel = level and levelName
    if not level then
        return
    end
    if Osi.GetFlag(level.flag, Null) == 0 then
        Osi.SetFlag(level.flag, Null, 0, 1)
        Log("Rolling %s chests on %s", #level.chests, levelName)
        for _, chest in ipairs(level.chests) do
            local roll = Ext.Math.Random(1, 5)
            if roll == 1 then
                sleeping[UUID(chest)] = true
                Log("%n is a mimic", chest)
            elseif roll == 4 or roll == 5 then
                Osi.SetOnStage(chest, 0)
            end
        end
        SetMimics(levelName, sleeping)
        return
    end
    local saved = GetMimics(levelName)
    if saved then
        for key in pairs(saved) do
            sleeping[key] = true
        end
        return
    end
    -- Saves from before 5.0 marked them with a status instead, carry those over once
    for _, chest in ipairs(level.chests) do
        if Osi.HasActiveStatus(chest, level.status) == 1 then
            sleeping[UUID(chest)] = true
        end
    end
    SetMimics(levelName, sleeping)
end

-- Swap a mimic chest for the real thing when someone opens, hits or breaks it
function Mimics.TurnIntoMimic(item, character)
    local key = UUID(item)
    if not sleeping[key] then
        return
    end
    local x, y, z = Osi.GetPosition(item)
    -- Chest goes first so the mimic can spawn right where it was, rather than getting pushed off to the side
    Osi.SetOnStage(item, 0)
    local MimicSpawnID = Osi.CreateAt(Levels[currentLevel].mimic, x, y, z, 0, 1, '')
    if not MimicSpawnID then
        Osi.SetOnStage(item, 1) -- failsafe for putting the chest back if the mimic doesn't want to spawn
        return
    end
    sleeping[key] = nil
    Log("%n woke up a mimic: %n, spawned %n", character, item, MimicSpawnID)
    SetMimics(currentLevel, sleeping)
    Osi.MoveAllItemsTo(item, MimicSpawnID, 0, 0, 1)
    if Osi.IsPlayer(character) == 1 then
        if Osi.IsImmuneToStatus(character, "SURPRISED", Null) == 1 then
            Log("%n can't be surprised", character)
            Osi.QRY_StartDialogCustom_Fixed("GLO_PAD_Mimic_Revealed_55471c86-3b69-ccae-d0e3-e8749cf41d9e", character, Null, Null, Null, Null, Null, 1, 1, -1, 1)
        else
            Osi.QRY_StartDialogCustom_Fixed("GLO_PAD_Mimic_Surprised_cb5f94c8-ee5b-c17a-959c-64bc6f88b417", character, Null, Null, Null, Null, Null, 1, 1, -1, 1)
            Osi.ApplyStatus(character, "SURPRISED", 6, 1, MimicSpawnID)
        end
    end
end

-- ==================================== Return ====================================

return Mimics
