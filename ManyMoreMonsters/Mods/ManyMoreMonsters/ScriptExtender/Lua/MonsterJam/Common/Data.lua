-- ==================================== Data ====================================
-- Flags, factions, tags, roll difficulties and loca handles. Characters and items are in Encounters.lua

local Data = {}

Data.Null = "NULL_00000000-0000-0000-0000-000000000000"

Data.Factions = {
    GoblinRaiders  = "ACT1_DEN_GoblinRaiders_6f5d49b5-1dc8-6226-e625-f0267cdbbbff",
    Zevlor         = "ACT1_DEN_TieflingLeader_a3297c6f-87d1-37c4-a81d-d769d52c88a9",
    Player         = "Hero_Player1_6545a015-1b3d-66a4-6a0e-6ec62065cdb7",
    Evil           = "Evil_NPC_64321d50-d516-b1b2-cfac-2eb773de1ff6",
    Bulette        = "ACT1_UND_Bulette_66e48914-933e-4960-85a3-a6c3e171da9d",
    SexCouple      = "ACT1_FOR_BugBearCouple_9604d2bf-346f-4573-80a7-e02f3aaf9a10",
    HostileGith    = "ACT1_PLA_GithChokepointHostile_ae4c996b-5040-4c68-b682-0314e0334d35",
    NeutralGith    = "Act1B_CRE_Gith_MainCheckpoint_a51f68a3-e53a-4784-ba02-8d465b781646",
    AbsoluteUndead = "Act1B_CRE_CultistUndead_60749034-59cb-4551-b5ea-07d1edd617a9",
    ShadowCreature = "ACT2_HAV_ShadowCreatures_b0b8d20c-89f8-4433-bd62-5cbcbae2e9bc",

    -- MMM's own, from Factions.lsx
    BabyBear       = "MMM_Act1_BabyBear_e7987d56-5803-41e9-b23d-9114067bb12e",
    MamaBear       = "MMM_Act1_MamaBear_6e4e3897-1912-4561-b132-05054dfc504a",
}

Data.Flags = {
    -- Team Trajectile
    Act1Adam           = "MMM_Act1_Adam_f050757b-cfae-4301-a745-dcb73d4b6de7",
    Act1Liam           = "MMM_Act1_Liam_88ad30aa-c051-403b-914b-47b3ddd5da53",
    Act1Mike           = "MMM_Act1_Mike_ab0233fc-f112-4778-8dd7-da9cad510a63",
    Act1bAdam          = "MMM_Act1b_Adam_f5986888-456d-4b43-acdd-5a964397d1b5",
    Act1bLiam          = "MMM_Act1b_Liam_2a947065-d6c4-4497-906b-eefd01403341",
    Act1bMike          = "MMM_Act1b_Mike_e0c88f29-8176-4b2c-ab41-412607a99ed0",
    Act2Adam           = "MMM_Act2_Adam_f054a046-1bec-45b2-967c-a30cda09db62",
    Act2Liam           = "MMM_Act2_Liam_e8712d83-3a05-4948-9934-f2842e5cf360",
    Act2Mike           = "MMM_Act2_Mike_67d7b164-a43d-4c44-b64e-a5d449c02e8a",
    Act3Adam           = "MMM_Act3_Adam_5c52b843-5241-45bc-b1fb-01c01a36abe9",
    Act3Liam           = "MMM_Act3_Liam_a91c83b9-f510-44cc-b851-ac303e8ed86b",
    Act3Mike           = "MMM_Act3_Mike_73c1a7d3-f348-43e8-b689-7f17abb1b05a",
    Act3TrajectileBoss = "MMM_Act3_TrajectileBoss_a0236dd5-ef47-4600-b988-d785c4cb056f",
    Act3TrajectileJail = "MMM_Act3_TrajectileJail_75220041-b369-468a-a488-7fc3919dd231",

    -- Act 1
    InitiateAct1    = "MMM_Act1_Initiate_d5eb10ac-e464-4a4a-86b2-92f682775da5",
    GoblinCrash     = "MMM_Act1_GoblinAmbush_28c414d1-9ad8-4ca4-b978-cf0253c1e92e",
    DrowAmbush1     = "MMM_Act1_DrowAmbush1_b496db28-d908-467b-b15f-ec22ac843685",
    DrowAmbush2     = "MMM_Act1_DrowAmbush2_a11b76aa-3fe6-45c3-9881-41e8a2017f38",
    DrowAmbush3     = "MMM_Act1_DrowAmbush3_ecdd54ff-3966-44d0-b5e2-64f532c5b3bb",
    DuergarMarch    = "MMM_Act1_DuergarArmy_785915dc-33ab-4991-9a9d-7e1c85b948f0",
    Oof             = "MMM_Act1_Oof_70df2597-5bd3-409a-ba68-b1206849e010",
    Grym            = "MMM_Act1_Grym_b9e53cf7-82ad-4717-8584-dcf83c8deec2",
    -- Vanilla, Gregg heads to camp
    GreggMoveToCamp = "UND_EbonLake_Event_MoveToCamp_0da8fee9-b7cb-4551-9baa-ec930c118716",

    -- Act 1b
    InitiateAct1b = "MMM_Act1b_Initiate_5594262e-ed7c-4a3d-b3aa-a6705c1f73e5",
    GithGondola   = "MMM_Act1B_Gondola_40af7e2b-7d22-41bd-b1f9-2747e1be37fb",
    Gishra        = "MMM_Act1B_Gishra_73aa2d9f-1be8-43b9-ae8b-3df2437cba4b",
    -- The vanilla flag for the gondola going up
    FerryActive   = "CRE_Exterior_State_FerryActive_6d076322-51c2-461f-bf29-8b44e4dca804",

    -- Vanilla, Dawnmaster's tally
    HackedGale     = "ORI_DarkUrge_State_HackedGale_a18d0203-6c1e-b758-242a-c01c60b243a6",
    TieflingHealed = "DEN_General_State_PotionTieflingHealed_0dece41d-7a76-193e-1a6b-1efc7e4497ab",
    AlfiraDefeated = "LOW_Elfsong_State_AlfiraPermaDefeated_40cc6764-685b-4abd-ac41-ce20055c8d91",
    MayrinaDied    = "LOW_HagSurvivors_Debug_MayrinaDiedInActI_331b726e-28cc-447f-8bec-6f3d9c8fc796",
    HagTookMother  = "HAG_Hag_State_HagTookMother_38dc6752-5ab3-e108-64ed-fe63971d69fd",
    AteMushroom    = "UND_MushroomHunter_Event_AteMushroom_617a7a68-9ce9-26e8-883d-7cb98665540c",
    SidedDrow      = "UND_DuergarCamp_State_SidedDrow_9c15716b-2e73-3bde-7e1c-8580aa4b1850",
    GaveGithEgg    = "CRE_Expeditioner_Event_GiveGithEggTo_c7666c11-1970-430a-b04f-847870341af6",

    -- Act 2
    InitiateAct2        = "MMM_Act2_Initiate_1c54ccd3-c291-4303-a8f8-c8a16be80de2",
    Act2SpiderKing      = "MMM_Act2_SpiderKing_1513a2ba-e842-470c-9313-bc8b9c803585",
    Act2SpiderKingWave1 = "MMM_Act2_SpiderKing_0cdd3ca4-e974-4c1e-a195-a0ad555112cb",
    Act2SpiderKingWave2 = "MMM_Act2_SpiderKing_3be9f0cc-2a4d-4566-adf3-492f264d65aa",
    Act2ChildWraith     = "MMM_Act2_Child_b58184c2-5ac4-457a-ab5b-dd415fdea886",

    -- Act 3
    InitiateAct3      = "MMM_Act3_Initiate_97abff9b-6ae8-4aac-a9f6-efab3d0474fc",
    Act3SeaCreatures1 = "MMM_Act3_SeaCreatures1_a01e04a5-2a48-47f8-95a0-25d3571db7bf",
    Act3SeaCreatures2 = "MMM_Act3_SeaCreatures2_f93da608-0bba-4eda-87ed-3f468fd4fc14",
    Act3HillGiant     = "MMM_Act3_HillGiant_0fcf3ed1-7fae-4c81-b137-3bf9aceeee7e",

    -- Act 3b
    InitiateAct3B = "MMM_Act3b_Initiate_3cf6df1d-4408-49f8-b991-f85e16f9b0a3",
}

Data.Tags = {
    Player       = "PLAYER_9f55390e-06b7-4f43-9b20-c96b7ee8462e", -- yeah nah just Osi.IsPlayer
    SporeServant = "CREATURE_SPORE_SERVANT_e45d5440-4a29-42e1-845d-890ae8e82a63",

    GoblinCrash  = "MMM_Act1_GoblinCrash_8869085a-bea0-42b6-972d-0701c0365bd0",
    DrowAmbush1  = "MMM_Act1_DrowAmbush1_98ec443f-1c41-42b9-851d-4437e955f74f",
    DrowAmbush2  = "MMM_Act1_DrowAmbush2_8b9725a4-4845-471b-bad2-6ae657b4ac5e",
    DrowAmbush3  = "MMM_Act1_DrowAmbush3_fcfcbe25-ff6b-4848-abec-2050bc896262",
}

-- Roll difficulties
Data.DCs = {
    Act1Challenging = "Act1_Challenging_5e7ff0e9-6c80-459c-a636-3a3e8417a61a",
    Act1Hard        = "Act1_Hard_831e1fbe-428d-4f4d-bd17-4206d6efea35",
    Act1VeryHard    = "Act1_VeryHard_8986db4d-09af-46ee-9781-ac88ec10fa0e",

    Act2Challenging = "Act2_Challenging_c44bfd7d-84de-4568-9c57-a059b8df5435",
    Act2Hard        = "Act2_Hard_91fb3598-dd68-4fa8-a306-2c7284709b08",
    Act2VeryHard    = "Act2_VeryHard_f3aa825b-785e-4f4a-90af-565c7e943609",

    Act3Challenging = "Act3_Challenging_96bc76f2-0b2e-4a79-854f-e4971a772c36",
    Act3Hard        = "Act3_Hard_6298329e-255c-4826-9209-e911873b64e7",
    Act3VeryHard    = "Act3_VeryHard_60916b01-ba4c-418e-9f30-19a669704b4d",
}

-- Loca handles for text shown from script
Data.Text = {
    ZakrugHorn         = "h95f60a98g21f0g4f7ega964gcb69ed95a5b4",
    DuergarFootsteps   = "h180bbdb2g9355g4482gbbf3gf2e494e7d649",
    CaveIn             = "he5c68072g5717g4058g98f6gf8ff803bd4ad",
    OlGregg            = "heaabda15gc321g44fbg9b7dgcf45c39ba9a5",
    GreggShoe          = "hfe1c7dffg007dg4e90g93d7g6599449db603",
    Lolth              = "h519d2423g8cdfg4200g8d84g6a8866079522",

    GondolaGith        = "hb8227ba6g2f82g424dga330gb3817681a77a",
    GishraEyes         = "ha66b6be6g4799g4e71g97fag8eb6156541e6",
    LathanderTheft     = "h982be68cgcc53g4c64gb197g762bba4c4fec",
    DawnmasterUnworthy = "h13d0990eg3c9dg4b35gbd07g81b16b812e63",
    DawnmasterWorthy   = "hfd2be88dg35f5g45f2g98b5ga0f789752fe5",

    ChildWraith        = "ha9e042e2g47beg4122gb11fgaf6c2a283bb4",
    EllieMayBlessing   = "ha6267b39ga602g434cg9db1g557da2a3e17b",

    SeaCreature        = "hea5ff4eeg6416g4d60gb88bgd153beacb283",
    Bode               = "h9d69cf59ga541g4427gb8c2g01391ed6be56",

    TrajectileArrives  = "hdeb59186gf202g4468gac92gf1542bae1d28",
}

-- ==================================== Lookups ====================================

-- Log warnings for doing table lookup of something that doesn't exist
for name, list in pairs({ Factions = Data.Factions, Flags = Data.Flags, Tags = Data.Tags, DCs = Data.DCs, Text = Data.Text }) do
    setmetatable(list, {
        __index = function(_, key)
            Logger:BasicWarning("Nothing called %s in Data.%s", tostring(key), name)
        end,
    })
end

-- ==================================== Return ====================================

return Data
