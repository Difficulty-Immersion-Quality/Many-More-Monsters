-- ==================================== Encounters ====================================
-- entities: MMM dudes that can be toggled off
-- vanilla: vanilla dudes can't be toggled off, just here for logging and all that
-- templates: spawned with CreateAt, not removed by toggling an encounter off after spawning
-- toggle: uses the name given instead of the usual encounter name, false for non-configurable dudes added by the mod

local Helpers = Ext.Require("Utilities/Helpers.lua")
local Config  = Ext.Require("MonsterJam/Common/Config.lua")
local UUID    = Helpers.UUID
local Log     = Helpers.Logger("Encounters")

local Encounters = {}

Encounters.All = {
    -- Act 1: Wilderness, Underdark, Grymforge
    WLD_1 = {
        name = "1. Lost Intellect Devourer",
        entities = {
            LostID = "MMM_LOSTINTELLECT_c518330d-cc41-46f5-a9c7-bddc8738f993",
        },
    },
    WLD_2 = {
        name = "2. Kuo-toa on the docks",
        entities = {
            KuotoaDock1      = "MMM_KUOTOADOCK_484f7b3a-db90-4857-8c6f-f4014f555088",
            KuotoaDockCleric = "MMM_KUOTOADOCK_6f043e7e-8491-4525-82c2-b7b5ad5c4535",
            KuotoaDock2      = "MMM_KUOTOADOCK_5a818130-eccf-4648-bdcf-24219d57e7ee",
        },
    },
    WLD_3 = {
        name   = "3. Team Trajectile event #1",
        toggle = "TeamTrajectile",
        entities = {
            Adam1 = "MMM_THIEFTRIO_ab8be8db-2ad3-4a8f-819f-e58a3d1eacc5",
            Mike1 = "MMM_THIEFTRIO_ccdeaaba-50e9-4e61-8f3c-912839e0a930",
            Liam1 = "MMM_THIEFTRIO_b07175bc-6ba7-4043-a9fb-9c36b9ab3af2",
        },
    },
    WLD_4 = {
        name = "4. Wolves eating a dead mind flayer",
        entities = {
            CrashWolf1      = "MMM_CRASHWOLF_449e7239-6220-4de7-afc4-28094f6b60c4",
            CrashWolf2      = "MMM_CRASHWOLF_c44ba05b-250d-4fbb-a839-f2ff0f7b46f4",
            CrashFlayerBody = "MMM_CRASHWOLF_9db0da30-5f2d-4287-bafb-282e185210bb",
        },
    },
    WLD_5 = {
        name = "5. Mind flayer ambush",
        entities = {
            AmbushID1 = "MMM_FLAYERAMBUSH_998da1c1-b588-4d92-b673-7bad5c71095e",
            AmbushID2 = "MMM_FLAYERAMBUSH_75db3611-eca6-41b6-ac65-23a0efe7129c",
            AmbushMF  = "MMM_FLAYERAMBUSH_b45c012b-05f9-4252-9960-fade2c05ee34",
        },
    },
    WLD_6 = {
        name = "6. Goblin scout ambush",
        entities = {
            AmbushGob1 = "MMM_GOBCRASHAMBUSH_73519ba4-833f-4f9d-9eac-ab5a5b3983f8",
            AmbushGob2 = "MMM_GOBCRASHAMBUSH_0fc76ab7-46d9-4aaa-8019-0b1478e90cc4",
            AmbushGob3 = "MMM_GOBCRASHAMBUSH_d32a13dc-771a-4a96-94c6-ec728aa23613",
        },
    },
    WLD_7 = {
        name = "7. Crypt spiders",
        entities = {
            CryptSpider1  = "MMM_TINYCRYPTSPIDY_657df351-f72f-4d43-a8fd-fc8df400faed",
            CryptSpider2  = "MMM_TINYCRYPTSPIDY_38cacb6f-f757-43ab-bd5f-9872efae22c2",
            CryptSpider3  = "MMM_TINYCRYPTSPIDY_3c31563f-d3cc-4411-9b5e-f2829aa7bf6f",
            CryptSpider4  = "MMM_TINYCRYPTSPIDY_e0e5cfa5-76ca-43ce-91fb-03aacda52f41",
            CryptSpider5  = "MMM_TINYCRYPTSPIDY_573f68aa-8248-4b38-bec2-824473f81ac4",
            CryptSpider6  = "MMM_TINYCRYPTSPIDY_46b92d39-a774-43c3-9423-ce5680f2b397",
            CryptSpider7  = "MMM_TINYCRYPTSPIDY_94285222-2308-4234-82f4-7e3b86c2e301",
            CryptSpider8  = "MMM_TINYCRYPTSPIDY_a504142a-496f-40ad-8d60-dd5bd5f75d50",
            CryptSpider9  = "MMM_TINYCRYPTSPIDY_5d7265c2-3f5e-4f13-a6e8-76e6200c86b4",
            CryptSpider10 = "MMM_TINYCRYPTSPIDY_9aa72706-ae00-4168-b7ec-c0ab06a76085",
        },
    },
    WLD_8 = {
        name = "8. Kobold looters",
        entities = {
            DankKob1 = "MMM_DANKKOBS_ae86b789-d58e-4b7d-8029-813085eda9ea",
            DankKob2 = "MMM_DANKKOBS_ae462939-c92a-4b15-abc7-dafdee13d350",
            DankKob3 = "MMM_DANKKOBS_8193536f-7793-4b87-a04b-36c9570128bb",
        },
    },
    WLD_9 = {
        name = "9. Oof the clumsy ogre",
        entities = {
            Oof = "MMM_OOF_1119bea0-a63f-4617-99ab-7f0af17bfdf4",
        },
        vanilla = {
            Zevlor = "S_DEN_TieflingLeader_475200ee-cc3c-4dbe-84b1-1820c02ea26a",
            Zakrug = "S_DEN_GoblinRaider_Captain_22d80f21-7f31-4240-b981-9137d53ad77d",
        },
    },
    WLD_10 = {
        name = "10. Thieves hiding treasure",
        entities = {
            GroveBandit1 = "MMM_GROVEBANDIT_29fa5c10-f876-483d-9364-d6186f5e876e",
            GroveBandit2 = "MMM_GROVEBANDIT_3081a4d4-4868-4398-ac50-cbf5f64db555",
        },
    },
    WLD_11 = {
        name = "11. Kuo-toa on the cove beach",
        entities = {
            HarpyKuotoa1      = "MMM_HARPYKUOTOA_a077eaa8-2d24-47fa-94d4-349f7b5f78d5",
            HarpyKuotoaCleric = "MMM_HARPYKUOTOA_8713f7ac-0b55-4048-81fc-ff46a56e2504",
            HarpyKuotoa2      = "MMM_HARPYKUOTOA_6b0a7e23-3c46-431c-b1a8-e70a239f2e42",
        },
    },
    WLD_12 = {
        name = "12. Harpy Matriarch",
        entities = {
            HarpyMatriarch = "MMM_HARPYMATRIARCH_48ae4a20-8e6c-4211-b53f-7c1dd31b200a",
        },
    },
    WLD_13 = {
        name = "13. Eagle on the cliff",
        entities = {
            DenEagle = "MMM_DENEAGLE_604d28b4-5f0b-4c18-87e7-5905d160d3de",
        },
    },
    WLD_15 = {
        name = "15. Goblins at the Harper lookout",
        entities = {
            HarperCliff1 = "MMM_HARPERCLIFF_dcb82d38-5ba5-4f9f-ab1d-d2a2cb447f63",
            HarperCliff2 = "MMM_HARPERCLIFF_cb7fe039-20d8-4b8c-a844-0102ac1c50c5",
            HarperCliff3 = "MMM_HARPERCLIFF_ea763d6a-c52d-4a2c-a006-87a44828282f",
            HarperCliff4 = "MMM_HARPERCLIFF_5fbebcf7-b9b0-49a4-85bc-47608f69463e",
            HarperCliff5 = "MMM_HARPERCLIFF_a08dfd63-39b8-47e1-936e-663ccef90cef",
        },
    },
    WLD_16 = {
        name = "16. Harper lookout commander",
        entities = {
            HarperHob = "MMM_HARPERNEST_4e31814e-7498-4a5c-ac97-bcd89fedcad3",
        },
    },
    WLD_17 = {
        name = "17. Troll under the bridge",
        entities = {
            BridgeTroll = "MMM_BRIDGETROLL_711e0cb6-6d7d-4233-9157-2a218f5f348d",
        },
    },
    WLD_18 = {
        name = "18. Bugbear champion",
        entities = {
            BugbearChallenger = "MMM_BUGBEARCHALLENGER_46545754-5089-4e85-b34d-81395e5ebb44",
        },
        vanilla = {
            Remira = "S_DEN_RaidAdventurer_4faf77a0-b883-4f7b-acbf-4500973f446d",
            Barth  = "S_DEN_RobbedAdventurer_534bceaf-678c-40a0-8ca9-e1134f95ba0d",
            Aradin = "S_DEN_AdventurerLeader_82d1b843-9e8c-48a5-9d87-caddea5c193c",
        },
    },
    WLD_19 = {
        name = "19. Ancient Owlbear",
        entities = {
            ElderBear = "MMM_ELDERBEAR_57da58c2-b6f5-4432-8c50-e4208a83e41e",
        },
    },
    WLD_20 = {
        name = "20. Fishing bear",
        entities = {
            FishingBear = "MMM_FISHINGBEAR_500e8dac-7089-4e30-8e01-e41b5d43405e",
        },
    },
    WLD_21 = {
        name = "21. It's Complicated",
        entities = {
            Bogsnap      = "MMM_ITSCOMPLICATED_fee2b522-e440-4fae-9b9a-a597cf03c434",
            Slegbezzle   = "MMM_ITSCOMPLICATED_4295596a-1cae-45ff-a481-e29ca6d616ec",
            VoyeurBarrel = "MMM_QUESTIONABLEBARREL_2dff1009-962a-4f24-a94d-76253102237a",
        },
        vanilla = {
            Buthir  = "S_FOR_OgreMate_489c7f56-b461-41a6-b519-7ef5f1a1bbdc",
            Grukkoh = "S_FOR_BugBearMate_b6c6764f-ba9d-4109-8b4e-c0d1da72be7d",
        },
    },
    WLD_22 = {
        name = "22. Murderous bugbear",
        entities = {
            MurderBugbear = "MMM_BUGBEARMURDER_1d905255-1735-4afe-988d-5cfee3f85643",
        },
    },
    WLD_24 = {
        name = "24. Mama bear and baby bear",
        entities = {
            MamaBear = "MMM_LOGBEAR_5daaafd1-d23c-41bf-b915-ae129e6c4cf9",
            BabyBear = "MMM_LOGBEAR_48277221-bd08-42f4-a3af-09415731ee58",
        },
    },
    WLD_25 = {
        name = "25. Will-o'-wisps",
        entities = {
            WispTree1 = "MMM_WISPTREE_ff395467-76a1-442e-8e49-0fe3d86637db",
            WispTree2 = "MMM_WISPTREE_67b9514a-d06a-413f-b5c6-8b47eeb07222",
            WispTree3 = "MMM_WISPTREE_02165ff4-4106-4ee4-b0b0-8dea210e4854",
            WispTree4 = "MMM_WISPTREE_777abf83-5e31-4a4f-a9e3-2206d3db2b4c",
            WispTree5 = "MMM_WISPTREE_1a924fa7-857e-4a2d-8623-5a731fb99ad3",
        },
    },
    WLD_26 = {
        name = "26. Will-o'-wisp over the child",
        entities = {
            WispChild = "MMM_WISPCHILD_34836620-de40-4778-b1f7-e35fece1015c",
        },
    },
    WLD_27 = {
        name = "27. Kuo-toa behind the hag's house",
        entities = {
            HagKuotoa1 = "MMM_HAGKUOTOA_45a349dc-640e-45c2-8aad-540d9e952267",
            HagKuotoa2 = "MMM_HAGKUOTOA_86072fb8-ee20-417a-8a44-5fc19c59466b",
            HagKuotoa3 = "MMM_HAGKUOTOA_b9b4429a-48fd-4cfe-9fc9-fae098014a4f",
        },
    },
    WLD_28 = {
        name = "28. Chicken run",
        entities = {
            Chickenrunner = "MMM_CHICKENRUN_e3be0621-86c4-4da5-882d-288098db0274",
            Chickenguard  = "MMM_CHICKENRUN_5915b958-417f-459f-8b33-157b1b8d7c3a",
            Chicken1      = "MMM_CHICKENRUN_1bdc583b-760b-40ea-9ec7-5337ba025ab2",
            Chicken2      = "MMM_CHICKENRUN_c1d24765-6202-4899-a016-e99826708647",
            Chicken3      = "MMM_CHICKENRUN_fbd9eefa-0fe2-4f9c-833e-0ed18f717c04",
            Chicken4      = "MMM_CHICKENRUN_399df9f7-510d-451e-a95d-39c94e01067a",
            Chicken5      = "MMM_CHICKENRUN_b62f031c-0fe7-4e12-9b0e-71867f2ce2c3",
        },
        vanilla = {
            FestivitiesTrader = "S_GOB_Festivities_Trader_3c9f9d17-835c-46bf-929d-240e3b4adb55",
        },
    },
    WLD_29 = {
        name = "29. Bathing goblins",
        entities = {
            GobBathing1 = "MMM_GOBBATHING_d8412646-0c5b-434e-aaea-2ef007b7a112",
            GobBathing2 = "MMM_GOBBATHING_bf15f5ae-420a-4f31-875a-ea6be86d0b6f",
        },
    },
    WLD_30 = {
        name = "30. Defiled temple spiders",
        entities = {
            DSpider0   = "MMM_TINYDEFILEDSPIDY_bd90907e-e315-4432-b54d-1e87e232042d",
            DSpider11  = "MMM_TINYDEFILEDSPIDY_9a9d6d3f-75a8-41ce-a548-2f467626b729",
            DSpider12  = "MMM_TINYDEFILEDSPIDY_e1002219-2a46-42e9-9b09-93ef6c63fcc4",
            DSpider13  = "MMM_TINYDEFILEDSPIDY_a1bd6f70-60f3-426f-bf72-04d2273148ab",
            DSpider14  = "MMM_TINYDEFILEDSPIDY_16863871-249e-4f7b-ae5d-986df3494fa2",
            DSpider15  = "MMM_TINYDEFILEDSPIDY_384fc0e4-5a0f-4e7d-a62f-2143a79a9a30",
            DSpider16  = "MMM_TINYDEFILEDSPIDY_ed9dffff-49f2-4a9e-b605-08d3c81e143b",
            DSpider17  = "MMM_TINYDEFILEDSPIDY_b75c83fb-e8fb-4cbc-9a68-de871ee6e5ca",
            DSpider18  = "MMM_TINYDEFILEDSPIDY_7e158ab9-755a-4bad-90c5-1056531ccb3e",
            DSpider19  = "MMM_TINYDEFILEDSPIDY_bddc48f4-e940-43db-957f-97fab968be99",
            DSpider110 = "MMM_TINYDEFILEDSPIDY_4f909f4e-5c5b-4719-9d0a-53965a24d3de",
            DSpider111 = "MMM_TINYDEFILEDSPIDY_26237c20-2a8e-49a8-9951-b387e50e0301",
            DSpider112 = "MMM_TINYDEFILEDSPIDY_1cd36f3e-51ca-42d2-aac9-6a0fe9c311c8",
            DSpider21  = "MMM_TINYDEFILEDSPIDY_3d73e245-a580-476a-b42b-4fd2e1a1aace",
            DSpider22  = "MMM_TINYDEFILEDSPIDY_fcb0a5d1-9062-42ff-ac2a-5fe5499e319d",
            DSpider23  = "MMM_TINYDEFILEDSPIDY_5d752712-121f-4132-9a5d-8ba2cc495cdb",
            DSpider24  = "MMM_TINYDEFILEDSPIDY_1b5144e6-ec2f-43a9-9763-816976ac5227",
            DSpider25  = "MMM_TINYDEFILEDSPIDY_6985939e-e70e-4e21-a0f2-f6a15f5b952a",
            DSpider26  = "MMM_TINYDEFILEDSPIDY_78a60a46-7aca-4d26-a457-04c71d05617a",
            DSpider27  = "MMM_TINYDEFILEDSPIDY_5cfaad47-8498-4488-839b-1528581c313b",
            DSpider28  = "MMM_TINYDEFILEDSPIDY_6eb8deb4-89de-4c08-a40a-c901281f1a48",
            DSpider29  = "MMM_TINYDEFILEDSPIDY_f64a2651-4da6-43f0-8f83-40145ff18b78",
            DSpider210 = "MMM_TINYDEFILEDSPIDY_dcfc07e3-04f9-43c7-8e47-6b08cae3dc37",
            DSpider211 = "MMM_TINYDEFILEDSPIDY_2a49bd3d-30f0-4120-8c58-29f549cb96ab",
            DSpider212 = "MMM_TINYDEFILEDSPIDY_b437de35-9d28-4ba9-8dbb-923a138cd94f",
        },
    },
    WLD_31 = {
        name = "31. Gnoll backdoor",
        entities = {
            BackdoorGnoll1 = "MMM_CAVEBACKDOOR_d743f4f3-2dae-47cb-bfb2-ec4332881937",
            BackdoorGnoll2 = "MMM_CAVEBACKDOOR_bd069598-65c0-47ab-819c-8a8bbef5fc27",
            BackdoorGnoll3 = "MMM_CAVEBACKDOOR_31da9358-a6a4-4a98-a199-85e09dea5b0e",
        },
        vanilla = {
            Flind             = "S_PLA_ConflictedFlind_Gnoll_Ranger_01_8c73365b-a23e-4aba-b556-fa7dedc8d33b",
            BackdoorBarricade = "S_PLA_BanditCave_PlatformBarricade_01_f82470f0-72b2-487e-9b0b-10a4a3388d99",
        },
    },
    WLD_32 = {
        name = "32. Drow assassins",
        entities = {
            DrowAssassin1 = "MMM_DROWASSASSIN_fc6882a1-2ed2-4d0d-8a59-86e8b5467d7f",
            DrowAssassin2 = "MMM_DROWASSASSIN_e2dec5a0-45c6-4352-9f23-c78707ad0b17",
            DrowAssassin3 = "MMM_DROWASSASSIN_4de60d52-2fcd-4221-b92f-83d5341e36ea",
        },
    },
    WLD_33 = {
        name = "33. Juvenile red dragon",
        entities = {
            JuvDragon           = "MMM_JUVENILERED_c0ce95ee-8112-4977-a2bf-97f53d051cf7",
            RedDragonBossMarker = "MMM_BOSSMARKER_60a347be-473c-4b4f-b7a1-7622961e8659",
        },
        vanilla = {
            GithCaptain = "S_GLO_GithCaptain_27fa0802-fa38-4eea-9c03-496f2e022259",
        },
    },
    WLD_34 = {
        name = "34. Alpha Minotaur",
        entities = {
            AlphaM = "MMM_AMINOTAUR_3cefad8c-5cad-4821-a7c7-77ec2201db48",
        },
    },
    WLD_35 = {
        name = "35. Zhentarim storage",
        entities = {
            ZhentDog = "MMM_ZHENTSTORAGE_71cc2238-b47d-410b-93a3-6c7655c6169b",
            Alister  = "MMM_ZHENTSTORAGE_548da10f-f67b-4cbd-9421-bffb2c8c6faa",
            Mustaf   = "MMM_ZHENTSTORAGE_4d0458ed-cb3b-4e7e-81e8-3ccb976b825f",
            Bobb     = "MMM_ZHENTSTORAGE_0460434f-f391-4488-8322-92681e50c50c",
            Theo     = "MMM_ZHENTSTORAGE_9e7cd46d-ef52-4575-8f08-ac1c262c8fc9",
        },
    },
    WLD_36 = {
        name = "36. Duergar patrol",
        entities = {
            DuergarTrigger1 = "MMM_TRIGGERPOINT_DUERGAR_c10f43ec-a507-4ce2-ad95-ce4f053447bc",
            DuergarTrigger2 = "MMM_TRIGGERPOINT_DUERGAR_fce833ba-a2af-451f-94fe-0459db3afa38",
            DArmyRanger     = "MMM_DUERGARARMY_f1a2a17b-01bf-4db0-a243-96a8fd51143f",
            DArmyCleric1    = "MMM_DUERGARARMY_5cb04855-2d47-4c17-96d5-eb6f9d5a3195",
            DArmyNecro      = "MMM_DUERGARARMY_ab119210-5a8a-4121-afc5-6ba1d2f41d7c",
            DArmyFighter    = "MMM_DUERGARARMY_d3806ca4-a30b-4a57-886e-367c72a4283b",
            DArmyCleric2    = "MMM_DUERGARARMY_92751f24-cd64-4627-9cbd-6ff0660b8acd",
        },
    },
    WLD_37 = {
        name = "37. Cave-in",
        entities = {
            WeakBeholder = "MMM_CAVEIN_558beb96-818b-4377-997e-2958aaad0645",
            CaveInRock   = "MMM_CAVEIN_c9e44fb1-98b5-4677-930f-dceee8a52200",
        },
    },
    WLD_38 = {
        name = "38. Duergar on the other dock",
        entities = {
            DockDuergar = "MMM_DUERGARDOCK_5b7acfc9-269d-49ba-a2de-727cde8f7f3c",
            Widdle      = "MMM_DUERGARDOCK_d1f3759e-a68d-46ca-8167-57547d915e9b",
            Imeh        = "MMM_DUERGARDOCK_3486bb49-300c-4539-afe1-dc359febb580",
        },
    },
    WLD_39 = {
        name = "39. Bulette nest",
        entities = {
            BuletteTrigger = "MMM_TRIGGERPOINT_BULETTE_6d1577e4-9c79-46f6-8b9a-d61539710b22",
            Bulette1       = "MMM_BULETTEBABY_03ee80fc-bba1-4bf6-b665-11d61f3d03b6",
            Bulette2       = "MMM_BULETTEBABY_b668a3d5-821b-497f-9f0f-2e8c4407060d",
            Bulette3       = "MMM_BULETTEBABY_a714b6b4-ad5c-4b2c-bd23-c71ca8db6441",
            Bulette4       = "MMM_BULETTEBABY_4d99d3ff-f468-47e2-9c59-1c2b22b11f47",
            Bulette5       = "MMM_BULETTEBABY_099e4ee1-4d67-4adb-926c-8fd4ab4e3114",
            Bulette6       = "MMM_BULETTEBABY_741543fc-bbb1-412d-b503-89508b2f7d37",
            Bulette7       = "MMM_BULETTEBABY_1644c2be-d7c5-413b-9b5e-65a5e6090111",
            Bulette8       = "MMM_BULETTEBABY_81aeeb8c-59d9-4d4d-adaf-b0b7d431f3f9",
            Bulette9       = "MMM_BULETTEBABY_b63e752d-e682-4e1a-8583-da24eed44ba2",
        },
        vanilla = {
            MamaBulette = "S_UND_Bulette_307934b5-6fb5-4fdc-a7ff-433a7ba175b3",
        },
    },
    WLD_40 = {
        name = "40. Mega Mimic",
        entities = {
            MegaMimic = "MMM_MIMICBOSS_533cfc38-9097-4b0d-b457-e78719463757",
        },
        vanilla = {
            HarperMimic1 = "S_UND_HarperSpy_RealMimic_000_6cb8e7a4-5247-4f93-9781-1fa9712355e5",
            HarperMimic2 = "S_UND_HarperSpy_RealMimic_001_23158926-5f3e-4997-a04e-bbebdd914e13",
            HarperMimic3 = "S_UND_HarperSpy_RealMimic_002_f0e2d852-b374-4e51-ac9d-d429ffdaac33",
        },
    },
    WLD_41 = {
        name = "41. Lava elemental",
        entities = {
            LavaElemental = "MMM_LAVAELEMENTAL_bc37c6a1-ed92-4f31-92a4-7ce718ffc5b6",
        },
        vanilla = {
            MithralVein = "S_UND_MithralVein_df5366a7-aa59-4104-9a1f-f744e8883f06",
        },
    },
    WLD_43 = {
        name = "43. Grym upgrade",
        entities = {
            Grym2          = "MMM_GRYM2_a251f7c6-5a4e-49d9-984b-501c8a3aba65",
            ForgeGhost1    = "MMM_FORGEGHOST_a075abe3-fc24-4887-a3ab-afbbc651f1ee",
            ForgeGhost2    = "MMM_FORGEGHOST_0eaeb8bc-fd5a-46bf-9c20-51d302c89f88",
            GrymBossMarker = "MMM_BOSSMARKER_02c3342c-d419-4ccc-824d-7ed706d20dee",
        },
        vanilla = {
            Grym         = "S_UND_KethericCity_AdamantineGolem_2a5997fc-5f2a-4a13-b309-bed16da3b255",
            ForgeMephit1 = "S_UND_AdamantinteGolem_Mephit_001_c33491f2-17f1-48bd-ad4c-7df70049025e",
            ForgeMephit2 = "S_UND_AdamantinteGolem_Mephit_002_e96e33ae-870c-4cc2-9742-201e61dbe162",
            ForgeMephit3 = "S_UND_AdamantinteGolem_Mephit_003_2c07b751-f1d1-41f9-a3a6-1f9597171b32",
            ForgeMephit4 = "S_UND_AdamantinteGolem_Mephit_004_8df15cf3-5880-4618-8c5d-b1522dff1bac",
        },
    },
    WLD_Boss1 = {
        name = "Boss #1. Ol' Gregg",
        entities = {
            OlGregg = "MMM_OLGREGG_14541d9b-7fcc-4cd4-adde-2a36ea204163",
        },
        vanilla = {
            RaftCaptain   = "S_UND_DuergarRaftCaptain_473ae3b0-d8e9-428d-9129-bbffe449b8ec",
            RaftAlchemist = "S_UND_DuergarSquadAlchemist_2243e892-f360-44cf-b2ef-90364059dd22",
            RaftDefiant   = "S_UND_DuergarSquadDefiant_3cec487d-d5cf-42c9-a009-0124cb432341",
            RaftDilligent = "S_UND_DuergarSquadDilligent_a7338653-4d88-440e-aee6-4d5b3e611a2d",
            RaftRude      = "S_UND_DuergarSquadRude_b15669aa-831b-43d7-ac7b-efea2eb09018",
            RaftRatty     = "S_UND_DuergarSquadRatty_64e38ef0-9779-499c-9f0a-ea013ee81442",
        },
    },
    WLD_Boss2 = {
        name = "Boss #2. Servants of Lolth",
        entities = {
            LolthTrigger  = "MMM_TRIGGERPOINT_LOLTH_d07a376c-68c1-4201-946c-bbf4eeca1339",
            LolthTrigger2 = "MMM_TRIGGERPOINT_LOLTH_48fdefde-3fd2-4ed4-a78b-00c9a79515f8",
            LolthTrigger3 = "MMM_TRIGGERPOINT_LOLTH_d86c97df-329a-4565-9b89-9eac0d1aed96",
            LolthRanger   = "MMM_LOLTHEVENT_8ac2a3ed-6c1f-4bc6-b438-f394e0301567",
            LolthCleric   = "MMM_LOLTHEVENT_c7cdd75a-5a88-4ace-a723-0ef34acd0c25",
            LolthDrider   = "MMM_LOLTHEVENT_02c83cab-7c83-4a66-a26d-a2d7b0c6930f",
        },
        vanilla = {
            LolthCandle = "LTS_DUN_Candles_Cluster_B_Gold_000_82a59deb-c0f8-41bb-9158-57af3e7d808f",
        },
    },
    WLD_Other = {
        name   = "Other",
        toggle = false,
        entities = {
            GoblinPee = "MMM_OVERLOG_8ab4d871-bc1c-4045-93d2-91234ff163d8",
        },
    },

    -- Act 1b: Mountain Pass and Creche
    CRE_1 = {
        name = "1. Mountain goblins",
        entities = {
            MountainGob1    = "MMM_MOUNTAINGOBS_68304a4f-95ae-4a67-8626-5daf30725d5e",
            MountainGob2    = "MMM_MOUNTAINGOBS_5c6525c1-a91d-4d7c-90da-84350bff1a27",
            MountainGob3    = "MMM_MOUNTAINGOBS_bccba48e-7daa-4c97-a742-0c607a8ed33d",
            MountainGob4    = "MMM_MOUNTAINGOBS_10a57eba-31b6-4d1c-b4cb-30a997f15408",
            MountainGob5    = "MMM_MOUNTAINGOBS_567f86aa-33fe-4539-8f5e-27e991daafa8",
            MountainGob6    = "MMM_MOUNTAINGOBS_b0483404-6331-47a7-bdbf-6ce4cb4248f7",
            MountainChicken = "MMM_CHICKENRUN_42bd9bf1-80d8-42ee-a9a1-312ce9e630a0",
        },
    },
    CRE_2 = {
        name = "2. Three-way battlefield",
        entities = {
            MountainTrigger1 = "MMM_TRIGGERPOINT_MOUNTAIN_4252845c-6c3c-4720-96ea-6984d5006d60",
            MountainTrigger2 = "MMM_TRIGGERPOINT_MOUNTAIN_98b18ddd-494d-4a42-8ee1-d5eb6cda1836",
            GithTroop1       = "MMM_GITHTROOPS_2f25f6aa-16e8-4477-8de3-593561147a76",
            GithTroop2       = "MMM_GITHTROOPS_2aeb720e-038d-4d07-a49e-7b31d7c52b3e",
            GithTroop3       = "MMM_GITHTROOPS_fc8d0feb-9f2c-4f44-882a-e67c27fda222",
            GithTroop4       = "MMM_GITHTROOPS_781ea218-0da6-4fc2-9146-132a2ddbe02c",
            GithTroop5       = "MMM_GITHTROOPS_569eff9f-7152-45ad-9231-60d2e262cb6d",
            AbsoluteTroop1   = "MMM_ABSOLUTETROOPS_9c7c2e45-8a75-41d5-a2de-8c2d999f172c",
            AbsoluteTroop2   = "MMM_ABSOLUTETROOPS_e3f4450b-b21a-4286-bdcc-4103dd122db6",
            AbsoluteTroop3   = "MMM_ABSOLUTETROOPS_c4697028-cf81-4bcf-97d5-4ac54a90bc39",
        },
        vanilla = {
            DeathShephard  = "S_CRE_CultistsUndead_GiantSkeleton_000_09f52656-f262-48a2-bdbb-949264077dc4",
            DeathShephard2 = "S_CRE_CultistsUndead_GiantSkeleton_001_d5aec90b-aa86-4c8a-b27d-53002d0f659e",
            MountainGhast  = "S_CRE_CultistsUndead_Ghast_000_9487bdb9-54b1-4e13-88cd-55340c8369d4",
            MountainGhoul1 = "S_CRE_CultistsUndead_Ghoul_000_88ac37a0-e51b-49e6-9b71-148a02dd5b70",
            MountainGhoul2 = "S_CRE_CultistsUndead_Ghoul_001_d216757b-b7aa-43c1-b2bb-729db5694fbd",
            MountainGhoul3 = "S_CRE_CultistsUndead_Ghoul_002_eb2b5dd7-578a-4724-ade5-a1f462dcf6da",
            MountainGhoul4 = "S_CRE_CultistsUndead_Ghoul_003_f8faf06b-f2af-4b33-a4fd-4aa1027e7545",
        },
    },
    CRE_3 = {
        name = "3. The darkness encroaches",
        entities = {
            MountainTriggerDoor = "MMM_TRIGGERPOINT_MOUNTAIN_822f1c67-3d3c-48bd-b748-33dd907e502d",
            ShadowSpawnDoor     = "MMM_SHADOWSPAWNDOOR_c0f07a71-a404-43a8-9b61-b082fddefe05",
        },
    },
    CRE_4 = {
        name = "4. Gondola gith",
        entities = {
            GithGondola1 = "MMM_GITHGONDOLA_1c524a48-5618-4115-9653-076dae88cb76",
            GithGondola2 = "MMM_GITHGONDOLA_30db150e-2e0a-4dfa-b142-13ef8e2f0b42",
            GithGondola3 = "MMM_GITHGONDOLA_2c3b16ad-77d1-42b9-8a46-0e52069917fb",
            GithGondola4 = "MMM_GITHGONDOLA_1c4b58c5-ab99-4f8c-b028-48dabff63df2",
            GithGondola5 = "MMM_GITHGONDOLA_9a2c3864-736f-4260-bfa3-c59c49d5938c",
        },
        vanilla = {
            GondolaLever    = "S_CRE_ElevatorUpLever_000_c4d746c1-22e4-4dfd-9be9-33e40428850a",
            GondolaPlatform = "S_LTN_PLT_CRE_RailLift_000_70bb740a-76eb-4255-b607-e2dcad69dbeb",
            GondolaTop      = "S_CRE_RailLift000_Up_c44a85bd-ff13-4c4d-bb29-553327c99d69",
        },
    },
    CRE_5 = {
        name   = "5. Team Trajectile event #2",
        toggle = "TeamTrajectile",
        entities = {
            Adam1b = "MMM_THIEFTRIO1B_54e633bb-07f6-467e-b7a5-f2293d7ecee4",
            Liam1b = "MMM_THIEFTRIO1B_f7b34dfd-62e2-488e-bd9b-e04ac9b4b4f9",
            Mike1b = "MMM_THIEFTRIO1B_7ad4c9dd-4a91-4b41-b724-7dec947855e1",
        },
    },
    CRE_6 = {
        name = "6. Harpies",
        entities = {
            MonestaryHarpy1 = "MMM_MONESTARYHARPY_9f1dc8ea-9f21-41b7-8ba0-e0275fb0821c",
            MonestaryHarpy2 = "MMM_MONESTARYHARPY_ce4caab9-0d94-4839-bb6e-7c6c53594244",
            MonestaryHarpy3 = "MMM_MONESTARYHARPY_9fbd570d-e564-457c-86fb-c8be2a2b894a",
        },
    },
    CRE_7 = {
        name = "7. Kobold picnic",
        entities = {
            PicnicKob1 = "MMM_PICNICKOBS_f1ded2a0-26b6-4854-b8bc-aa373c5a9589",
            PicnicKob2 = "MMM_PICNICKOBS_6c8746e0-c539-48da-bc7e-266f65bc606e",
        },
    },
    CRE_8 = {
        name = "8. Gish'ra in the Creche",
        entities = {
            CrecheGishra1    = "MMM_GISHRACRECHE_cf1334ef-51dc-4b3e-a78c-51db5bbb2e4a",
            CrecheGishra2    = "MMM_GISHRACRECHE_2a355838-6605-4087-b96c-a592b31eff2d",
            GishCrechTrigger = "MMM_TRIGGERPOINT_MOUNTAIN_96ae372c-defc-4856-82e2-7f7346ee11f0",
        },
    },
    CRE_9 = {
        name = "9. Spiritual weapons",
        entities = {
            SpiritualMonestary1 = "MMM_SPIRITUALMONESTARY_f2f64925-6a13-485a-8c2b-6064e43053c8",
            SpiritualMonestary2 = "MMM_SPIRITUALMONESTARY_3d4b7ed4-851f-4028-b492-c6d0057197a0",
            SpiritualMonestary3 = "MMM_SPIRITUALMONESTARY_56886dc3-34ad-4062-98be-0e5d277f863c",
            SpiritualMonestary4 = "MMM_SPIRITUALMONESTARY_16731ec4-2a31-419f-97c4-903fd6f127b2",
        },
        vanilla = {
            WeaponsPuzzleDoor = "S_CRE_WeaponsPuzzle_HiddenDoor_5e2d9891-0dfb-4d00-9691-6ed69a50c58a",
        },
    },
    CRE_10 = {
        name = "10. Gith prisoners",
        entities = {
            Prisoner1 = "MMM_GITHPRISONER_be856487-d5f9-4b54-992f-6ea6cb1e8c01",
            Prisoner2 = "MMM_GITHPRISONER_20be8a27-01a3-49e0-9235-7c4262973384",
            Prisoner3 = "MMM_GITHPRISONER_4c962fec-81ef-4565-8984-9fc663696b05",
        },
        vanilla = {
            CrecheCheckpoint  = "S_CRE_MainCheckpointMainGuard_161701af-17b7-4def-b378-5f24e95d667f",    -- Gish Far'aag
            CheckpointRaider  = "S_CRE_CrecheGuard01_5a5c5878-fd9f-41c0-9c8c-b74cea0e3fd9",              -- Raider Ra'gur
            CheckpointArdent  = "S_CRE_CrecheGuard02_99439816-fcaa-4167-a20a-8f3dfff4e345",              -- Ardent Lin'a'an
            CheckpointWarrior = "S_CRE_MainCheckpointWarningGuard_a6c0d21e-ce59-4dbb-9f64-1ec80b95c838", -- Warrior Khunaruth
        },
    },
    CRE_11 = {
        name = "11. Mad Hand sorcerer",
        entities = {
            MadHandSorc = "MMM_MADHANDS_9b0e491e-b6ed-4a34-b8aa-b1affdee7707",
            MadHand1    = "MMM_MADHANDS_2ed07b70-c98c-4aa3-92cc-1a628524334d",
            MadHand2    = "MMM_MADHANDS_a1213f8b-9d93-4f78-a7ec-3b4d42a3ddd6",
            MadHand3    = "MMM_MADHANDS_f72d64a4-d593-444f-878c-80e62694ac25",
            MadHand4    = "MMM_MADHANDS_e3c811cc-8e15-46e6-9b85-47a66078d6be",
            MadHand5    = "MMM_MADHANDS_501cf501-814b-4656-9da0-08f633dd411a",
            MadHand6    = "MMM_MADHANDS_3a9ddbd4-2be3-4f55-8299-0485df990124",
            MadHand7    = "MMM_MADHANDS_82394b4f-7994-4364-ba75-83b964738894",
            MadHand8    = "MMM_MADHANDS_53d0c3f6-0911-4aac-9562-6effe3e3febb",
        },
    },
    CRE_12 = {
        name = "12. Dawnmaster Vaseid",
        entities = {
            Dawnmaster = "MMM_DAWNMASTER_e4c919df-5e52-4a68-ab65-4d550debfcdb",
        },
        -- Dawnmaster judgement largely based on if these characters died
        vanilla = {
            Zevlor            = "S_DEN_TieflingLeader_475200ee-cc3c-4dbe-84b1-1820c02ea26a",
            Kagha             = "S_DEN_DruidLeader_95eb2b0b-a522-4ea5-8167-c5f4d1418156",
            ParalysedTiefling = "S_DEN_Tiefling_005_e5319db6-ea86-43cc-9fd0-5ec1e0eab492",
            Barcus            = "S_FOR_UnfortunateGnome_6e45a00b-bad2-40bb-9403-147b9e92d976",
            Arabella          = "S_DEN_SnakeKid_02257c1c-bbec-4ae3-9bcb-31c75a0a982f",
            PriestessGut      = "S_GOB_GoblinPriest_b983c336-9a14-4e9b-adb9-4689e7e0afa9",
            DrorRagzlin       = "S_GOB_GoblinKing_11337af0-6a57-426b-a820-c4b00923dd54",
            MyconidSovereign  = "S_UND_MyconidSovereign_ea0f222f-eaad-4d83-bbcd-cbae51ccf265",
        },
    },
    CRE_Other = {
        name   = "Other",
        toggle = false,
        entities = {
            EstherMerc1    = "MMM_ESTHERMERC_54ce2dee-7a19-4192-8687-b1d3a84b8c9e",
            EstherMerc2    = "MMM_ESTHERMERC_b3d4d2e6-a6fe-4860-a951-3f893633f716",
            -- Not placed in any level file
            -- GithCathGuard1 = "MMM_GITHCATHGUARD_144dd936-a4b9-4ce3-902c-585a840bef62",
            -- GithCathGuard2 = "MMM_GITHCATHGUARD_fd1482cb-11f7-436d-96c2-a902f29a16b6",
            -- GithCathGuard3 = "MMM_GITHCATHGUARD_52afecd6-334f-4614-8f41-506565755629",
            -- GithCathGuard4 = "MMM_GITHCATHGUARD_95577b02-a6d7-4002-af8d-480eb0630bac",
            -- GithCathGuard5 = "MMM_GITHCATHGUARD_28d28e15-7e69-4bd9-83fd-c191cd5f53b9",
        },
        vanilla = {
            MountainMine1 = "PUZ_CONST_GTY_Mine_A_000_7d81e391-6328-4d08-bad1-a5c233d4f8fa",
            MountainMine2 = "PUZ_CONST_GTY_Mine_A_001_59e7a534-fc60-4419-b9aa-edc2e5abc43a",
            MountainMine3 = "PUZ_CONST_GTY_Mine_A_002_8b1c284a-3c0b-41ed-b9eb-e1a6de1f742e",
            MountainMine4 = "PUZ_CONST_GTY_Mine_A_003_136ae96b-cf0a-4a4e-b9aa-f3a75aeebeee",
            MountainMine5 = "PUZ_CONST_GTY_Mine_A_004_072acd27-f11d-400a-a0f5-b8dc01cbdf58",
            MountainMine6 = "PUZ_CONST_GTY_Mine_A_005_e823c684-aab4-435b-8a11-6e90dd57652b",
        },
    },

    -- Act 2: Shadow-Cursed Lands
    SCL_1 = {
        name = "1. Shadowcursed Githyanki",
        entities = {
            ShadowGithSouth1 = "MMM_SCGITH_SOUTHDOOR_46a41ea3-1788-411d-949f-a32c299d7d06",
            ShadowGithSouth2 = "MMM_SCGITH_SOUTHDOOR_b993991f-a98c-4691-8f64-e354c3badba3",
            ShadowGithSouth3 = "MMM_SCGITH_SOUTHDOOR_884bd262-0b6a-4339-bc56-88294e19aa64",
            ShadowGithSouth4 = "MMM_SCGITH_SOUTHDOOR_c329e6b5-e96d-4a85-a0d7-edc7f13cbcc9",
        },
    },
    SCL_2 = {
        name = "2. Shadow-cursed on the toilet",
        entities = {
            ShadowToiletGuy = "MMM_SHADOWTOILET_3c9e62e8-b85f-4c5d-a0c8-9efa8f49516a",
        },
        vanilla = {
            ShadowToiletSeat = "BLD_GEN_Outhouse_Toilet_Seat_A_002_6891fef4-458e-4358-af3c-3c1cc73af4c3",
            ShadowToiletDoor = "BLD_GEN_Outhouse_Toilet_Door_A_002_d1c55c03-e9e2-48ac-901a-249d17b90c19",
        },
    },
    SCL_3 = {
        name = "3. Shadowcursed family",
        entities = {
            ShadowFamily1 = "MMM_SHADOWFAMILY_d0ccd7a6-5958-4074-8031-833c3495e229",
            ShadowFamily2 = "MMM_SHADOWFAMILY_7356984b-1a29-497f-bc9a-f9f1828b4222",
            ShadowFamily3 = "MMM_SHADOWFAMILY_c3daa7c5-e40a-46f7-bf8d-b3b0a4475f2b",
            ShadowFamily4 = "MMM_SHADOWFAMILY_2626f012-653a-45c6-a57c-67679555f6fb",
        },
    },
    SCL_4 = {
        name = "4. Restless druids and Harpers",
        entities = {
            HarperDruidTrigger1 = "MMM_TRIGGERPOINT_HARPERDRUIDS_0f026cc6-05d1-44b7-a8e8-2ff86f56cf60",
            HarperDruid1        = "MMM_HARPERDRUIDBATTLEFIELD_6eaf3dc3-a0ec-4248-a593-d7b22075295b",
            HarperDruid2        = "MMM_HARPERDRUIDBATTLEFIELD_c6741d50-fb1e-4d10-a8e1-8f3f25c84029",
            HarperDruid3        = "MMM_HARPERDRUIDBATTLEFIELD_2d337d97-b62e-4e7b-a235-1a74ee096f85",
            HarperDruid4        = "MMM_HARPERDRUIDBATTLEFIELD_93074113-200e-4791-bb49-7c6a59e10b49",
            HarperDruid5        = "MMM_HARPERDRUIDBATTLEFIELD_9a414810-94ca-4a27-a073-37e6af6ec95b",
            HarperDruid6        = "MMM_HARPERDRUIDBATTLEFIELD_12b1ea52-c574-4f81-a0ff-96a1cec8d719",
            HarperDruid7        = "MMM_HARPERDRUIDBATTLEFIELD_dfd36798-52dc-45b7-8101-ac3598fed65d",
        },
        vanilla = {
            HarperDruidSkeleton1 = "DEC_Dungeon_Skeleton_Dark_Justiciar_Laying_C_009_842cd769-a547-49c5-a1f2-f5351ea14b0e",
            HarperDruidSkeleton2 = "DEC_Dungeon_Skeleton_Dark_Justiciar_Laying_C_008_0ebd41a0-1044-4a91-8107-4322dd452af6",
            HarperDruidSkeleton3 = "DEC_Dungeon_Skeleton_Dark_Justiciar_GravelPile_B_002_1d8c4366-585d-47f1-b315-bbb37629155b",
            HarperDruidSkeleton4 = "S_SCL_EmeraldSkeleton1_19e06153-b42b-4019-9af9-a5cdf5609e02",
            HarperDruidSkeleton5 = "DEC_Dungeon_Skeleton_Crawling_B_007_0921c4f6-d0c8-40a6-8678-22af6ea5c791",
            HarperDruidSkeleton6 = "DEC_Dungeon_Skeleton_Dark_Justiciar_Laying_A_004_792e172f-3b11-46d2-8698-8f730a49fb6b",
            HarperDruidSkeleton7 = "DEC_Dungeon_Skeleton_Dark_Justiciar_LayingTable_B_001_c0827f2a-75c9-45c8-b5b7-e148118a9e30",
        },
    },
    SCL_5 = {
        name = "5. Shadowcursed druids and Harpers",
        entities = {
            HarperDruid8  = "MMM_SHADOWHARPERDRUID1_bcee554a-6c98-4215-bf95-6bf9221947e0",
            HarperDruid9  = "MMM_SHADOWHARPERDRUID1_8efce3f5-9d57-4cb4-8ab2-b5d28c56dc94",
            HarperDruid10 = "MMM_SHADOWHARPERDRUID1_2898b4d7-ae3c-487c-82e4-4eb3a63e259b",
            HarperDruid11 = "MMM_SHADOWHARPERDRUID1_206858d7-9b15-4acf-8915-3918e7478aca",
        },
    },
    SCL_6 = {
        name = "6. Meazel ambush",
        entities = {
            MeazelAmbushTrigger = "MMM_TRIGGERPOINT_MEAZELAMBUSH_54a95892-849b-452e-a0f6-9defcff3dce4",
            MeazelAmbush1       = "MMM_MEAZELAMBUSH_58022613-d175-4751-8fff-c897f778fd6d",
            MeazelAmbush2       = "MMM_MEAZELAMBUSH_7245a674-cdd3-43e7-ba75-6fdfdd38d23f",
            MeazelAmbush3       = "MMM_MEAZELAMBUSH_b3ec2c95-7a2c-42b2-a696-c7a58acd6e92",
            MeazelAmbush4       = "MMM_MEAZELAMBUSH_7032883f-5803-4689-a641-88edea9d98fe",
        },
    },
    SCL_7 = {
        name = "7. A lost child",
        entities = {
            ChildWraithKid    = "MMM_CHILDWRAITH_42ab304e-a3d3-41e0-878a-f54241e75478",
            ChildWraithUndead = "MMM_CHILDWRAITH_dff8911e-f42c-4825-854c-8f6793ab78a7",
        },
    },
    SCL_8 = {
        name = "8. Crazed squirrel chest",
        entities = {
            CrazedSquirrel1  = "MMM_CRAZEDSQUIRREL_6275db9d-499a-4c33-a4c1-6d8d3874a94b",
            CrazedSquirrel2  = "MMM_CRAZEDSQUIRREL_0df5e645-3bbd-443a-9bcb-0f3d4c7e57ba",
            CrazedSquirrel3  = "MMM_CRAZEDSQUIRREL_7f78517b-fce3-4217-b8c3-e8cbfbbb41d2",
            CrazedSquirrel4  = "MMM_CRAZEDSQUIRREL_41a3c31a-26b7-4dc3-b570-8cff96b47080",
            CrazedSquirrel5  = "MMM_CRAZEDSQUIRREL_4a55cc16-d9f3-4ebb-824c-5426045b8482",
            CrazedSquirrel6  = "MMM_CRAZEDSQUIRREL_06475630-c519-4dfe-9da4-6ced402a04ce",
            CrazedSquirrel7  = "MMM_CRAZEDSQUIRREL_66e02b7e-0bc0-4bf2-b8cf-bb4297df55cc",
            CrazedSquirrel8  = "MMM_CRAZEDSQUIRREL_178f0e08-d8ae-41d0-99a5-d8e8144b4945",
            CrazedSquirrel9  = "MMM_CRAZEDSQUIRREL_3eca352e-5b02-473c-8e27-6be750516f2c",
            CrazedSquirrel10 = "MMM_CRAZEDSQUIRREL_b083eefc-4eda-460b-87e6-ddc8de0a27bd",
            CrazedSquirrel11 = "MMM_CRAZEDSQUIRREL_9b926545-54bd-49db-923f-3349c335e297",
            CrazedSquirrel12 = "MMM_CRAZEDSQUIRREL_470d4ed0-85a2-4e6e-bd09-f37a47662a9d",
            CrazedSquirrel13 = "MMM_CRAZEDSQUIRREL_5d9f6dd6-1a7c-4e76-8e1d-042617ef1b40",
            CrazedSquirrel14 = "MMM_CRAZEDSQUIRREL_e8560c15-f1a0-43bd-b619-a301b9b24544",
            CrazedSquirrel15 = "MMM_CRAZEDSQUIRREL_2f69c995-54bd-4b34-ac72-f12f823a5b94",
        },
        vanilla = {
            SquirrelChest = "S_SCL_Chest_000_269f30ee-fad4-4632-aec3-68fc7b6d1176",
        },
    },
    SCL_9 = {
        name = "9. Shadar-kai",
        entities = {
            Shadarkai1 = "MMM_SHADARKAIGROUP_7595107d-f96c-4525-944f-98dde61c9c72",
            Shadarkai2 = "MMM_SHADARKAIGROUP_664d414d-57ad-459b-822a-10c0e43b80e4",
            Shadarkai3 = "MMM_SHADARKAIGROUP_3204422c-e6e7-4937-a418-3f113e88b994",
        },
    },
    SCL_10 = {
        name = "10. Ellie May's ring",
        entities = {
            EllieMay = "MMM_RINGEVENT_77bde205-4dcf-4978-a452-cb686bc1db1c",
        },
        vanilla = {
            RobberWifeRing  = "S_SCL_SkepticalRobber_WifesRing_bd1d4654-d29e-420d-8bfa-ded0d89bb6ed",
            RobberWifeGrave = "S_SCL_SkepticalRobber_Grave_ebc38f3c-6638-4394-8ea5-f77d65578919",
        },
    },
    SCL_11 = {
        name = "11. Balthazar event #1",
        entities = {
            BalthazerTrigger1 = "MMM_TRIGGERPOINT_BALTHAZAR_ef903bef-1c07-46ca-8643-e48aeebc4427",
            BalthazarEvent1   = "S_SHA_Necromancer_a7a2cdb7-fc6b-4bb5-b4d8-feff84e466d3",
            BalthazarZombie1  = "MMM_BALTHAZARZOMBIE_df0c3aa8-1d07-49f8-b035-d04d0f5684d1",
            BalthazarZombie2  = "MMM_BALTHAZARZOMBIE_c63affdb-c020-494d-a1e9-5fcb7819a82b",
            BalthazarZombie3  = "MMM_BALTHAZARZOMBIE_9136f7ba-1d20-48c8-94ab-5db5ead804d1",
            BalthazarZombie4  = "MMM_BALTHAZARZOMBIE_a2d93742-9537-438e-b396-34d1f312f059",
            BalthazarZombie5  = "MMM_BALTHAZARZOMBIE_b8b9c59f-4743-404a-b59f-4287d02003b2",
        },
        vanilla = {
            GraveyardTorch1 = "LTS_GEN_Torch_A_077_b2dfd78a-01b3-49f2-ae14-19f0d40bdabe",
            GraveyardTorch2 = "LTS_GEN_Torch_A_079_b4509aea-bf43-4675-8a4a-b8a363482770",
            GraveyardTorch3 = "LTS_GEN_Torch_A_078_e7d51025-f009-44d3-a236-8b590ab0a4ed",
            GraveyardTorch4 = "LTS_GEN_Torch_A_076_9f1f366a-6af8-4f1d-b412-1cb1156db925",
            GraveyardTorch5 = "LTS_GEN_Torch_A_073_c375af24-497d-4a1d-bfd9-f4d145ede1ca",
            GraveyardTorch6 = "LTS_GEN_Torch_A_080_141dc77e-8951-4b18-b4e1-1f5328ca9af9",
            GraveyardTorch7 = "LTS_GEN_Torch_A_075_60ae669b-2272-4d74-b65d-b44273ec7968",
        },
    },
    SCL_12 = {
        name = "12. Spider King",
        entities = {
            SpiderKing        = "MMM_SPIDERKING_0683b560-c29e-4a0b-b15f-f02703d3e219",
            SpiderKingSpider1 = "MMM_TINYSPIDY_211dc42d-76c1-41f5-9658-26fea4592ca0",
            SpiderKingSpider2 = "MMM_TINYSPIDY_5b278a88-dd16-4191-9ef3-9a4859a07a52",
            SpiderKingSpider3 = "MMM_TINYSPIDY_28a41258-c933-43b8-bac3-46212a290c28",
            SpiderKingSpider4 = "MMM_TINYSPIDY_5e00c1e9-caef-4be9-b399-c725d67e40cd",
        },
        templates = {
            SpiderKingChestburster = "MMM_SPIDERKING_14abb173-f375-4dfd-96e2-afc6e7cba83f",
            SpiderKingSummon       = "MMM_TINYSPIDY_04c2d10f-b08e-4966-9a71-352629e4f16f",
        },
    },
    SCL_13 = {
        name = "13. Balthazar event #2",
        entities = {
            BalthazerTrigger2     = "MMM_TRIGGERPOINT_BALTHAZAR_3a0b4676-c655-4088-94ca-4a63d7775f9c",
            BalthazarEvent2       = "S_SHA_Necromancer_5406f805-858d-4399-9a12-8c7ff4124802",
            BalthazarSkeletonBoss = "MMM_BALTHAZARSKELETON_45437558-8c7b-45b3-8a4f-4201643ebe9a",
        },
    },
    SCL_14 = {
        name   = "14. Team Trajectile event #3",
        toggle = "TeamTrajectile",
        entities = {
            Adam2      = "MMM_THIEFTRIO2_a240a700-d98a-47aa-acd6-02d555a188b4",
            Liam2      = "MMM_THIEFTRIO2_6fb1c8ce-5874-44dd-9061-3315edeb3121",
            Mike2      = "MMM_THIEFTRIO2_25dc141c-5e1c-4dd6-a327-ffc77bbc6418",
            ThiefPixie = "MMM_THIEFTRIO2_57f0740b-352e-464e-ab47-2e112aa5a8a4",
        },
    },

    -- Act 3: Rivington
    BGO_1 = {
        name   = "1. Team Trajectile event #4",
        toggle = "TeamTrajectile",
        entities = {
            Adam3 = "MMM_THIEFTRIO3_70a7129a-f413-4d07-b297-4cf540d0c6cc",
            Liam3 = "MMM_THIEFTRIO3_db593fe5-9fb7-48a6-b5f9-d7a6becc7865",
            Mike3 = "MMM_THIEFTRIO3_872af681-9bd6-464e-91f6-29992903f3ab",
        },
    },
    BGO_2 = {
        name = "2. Hill giant and the chicken",
        entities = {
            HillGiant = "MMM_HILLGIANT_5bcd9958-dbe6-402a-9f7b-4bcf09a16974",
        },
        vanilla = {
            RivingtonDeadChicken = "S_WYR_RefugeeCamp_DeadChicken_000_c492aa1c-ce7f-4a12-8b27-8950e7f4dd3d",
        },
    },
    BGO_3 = {
        name = "3. Sea creatures on the beach",
        entities = {
            SeaCreature101 = "MMM_SEACREATURE1_45b8fd96-ca15-448d-aac1-a5197a9ddef7",
            SeaCreature102 = "MMM_SEACREATURE1_2a4ee504-3e91-4334-a27b-8ae6129b4997",
            SeaCreature103 = "MMM_SEACREATURE1_805adc8d-047e-491a-a931-db16f5b97589",
            SeaCreature104 = "MMM_SEACREATURE1_9226d987-9b8d-45e6-b700-ef763ac218db",
        },
        vanilla = {
            SeaCreatureMound = "DEC_HAR_Fish_Barrel_A_006_91e67f45-a976-4a79-bae1-70091f694a86",
        },
    },
    BGO_4 = {
        name = "4. Sea creatures at the wreck",
        entities = {
            SeaCreature201 = "MMM_SEACREATURE2_f29443b5-4d60-4942-bd4b-d340d7c192a8",
            SeaCreature202 = "MMM_SEACREATURE2_0ab5e757-776c-4c82-bbab-1fe2dd92a8ff",
            SeaCreature203 = "MMM_SEACREATURE2_f4ea38b5-d822-44c9-b241-18f05f28a86a",
            SeaCreature204 = "MMM_SEACREATURE2_860d6f36-edd3-4082-9c4d-1ee4015f982f",
        },
        vanilla = {
            SeaCreatureChest = "CONT_GEN_Crate_Wood_B_108_c46e610a-bfb8-4995-b915-cae888084c9d",
        },
    },
    BGO_5 = {
        name = "5. Murdered refugees",
        entities = {
            SusRefugee1 = "MMM_SUSREFUGEE_80d10f30-08a1-443f-b45d-4e5e55f473a9",
            SusRefugee2 = "MMM_SUSREFUGEE_a28a24bc-b7a3-46b2-b9f1-ab173ea37b1f",
            SusRefugee3 = "MMM_SUSREFUGEE_b878bbc0-e622-436e-a35d-e781ab79629d",
        },
    },
    BGO_6 = {
        name = "6. BODE",
        entities = {
            BODE = "MMM_BODE_803e4140-5d5d-45d1-bc01-af309f8d94ee",
        },
        templates = {
            SuccubusRoot = "MMM_SUCCUBUS_7ecffc82-c69e-46d4-95ab-fe1737334116",
            IncubusRoot  = "MMM_INCUBUS_caa4cb59-d5b0-4dfe-a5da-fba628830896",
        },
    },
    BGO_7 = {
        name = "7. Githyanki patrol",
        entities = {
            RivingtonPatrol1 = "MMM_RIVINGTONPATROL_6e8518a8-c7c3-4e78-9515-43e620d82472",
            RivingtonPatrol2 = "MMM_RIVINGTONPATROL_0944a300-cdd8-4d9d-9ac3-cf8e90b9b23e",
            RivingtonPatrol3 = "MMM_RIVINGTONPATROL_3f954530-e65e-4739-9d21-97557f729981",
            RivingtonPatrol4 = "MMM_RIVINGTONPATROL_d8a8f915-d71f-4207-8a89-8161ef87ebf8",
            RivingtonPatrol5 = "MMM_RIVINGTONPATROL_e8073df8-3ca3-4e5f-bab7-32d5ea09d2c0",
        },
    },

    -- Act 3b: Lower City
    CTY_1 = {
        name   = "1. Team Trajectile events #5 and #6",
        toggle = "TeamTrajectile",
        entities = {
            Adam3b = "MMM_THIEFTRIO3B_6d0c7554-12aa-4f16-bb96-78dff9ca6709",
            Liam3b = "MMM_THIEFTRIO3B_f420416e-edf0-46fe-98dc-0984574dd1bb",
            Mike3b = "MMM_THIEFTRIO3B_ec5ff08f-47b0-4706-8d20-9c73709bd5c3",
            Adam3j = "MMM_THIEFTRIO3J_0f33779b-7c84-48f1-aa29-0a574463f81a",
            Liam3j = "MMM_THIEFTRIO3J_f9b0c0c8-a916-4a9a-9cf8-63754a60fda7",
            Mike3j = "MMM_THIEFTRIO3J_15820d6d-6637-467d-850b-c13cc00fd654",
        },
        vanilla = {
            PrisonDoor = "DOOR_Single_Prison_Grating_Iron_A_002_6e75b249-1d4b-43e9-8672-ac854c9fed45",
        },
    },

    -- Act 3c: Upper City
    END_2 = {
        name   = "2. Team Trajectile event #7",
        toggle = "TeamTrajectile",
        entities = {
            Adam3c = "MMM_THIEFTRIO3C_87dcbb53-0485-4790-855f-5a769f96e747",
            Liam3c = "MMM_THIEFTRIO3C_68f5754e-5b91-4e46-882b-fad46244a787",
            Mike3c = "MMM_THIEFTRIO3C_fdbdbf7b-1d48-4174-a6c0-3fc2101744f8",
        },
        vanilla = {
            TrioDemonKill = "S_END_PatrolGhoul_1f29a90a-af31-47c8-8216-e45d401a6628",
        },
    },
}

-- ==================================== Lookups ====================================

local levels = {}

-- Everything on a level by name, e.g. local E = Encounters.Level("WLD") then E.Oof
-- Stored as bare UUIDs so level files can compare UUID(object) == E.Oof without cutting both sides every time because osiris accepts either in this context
-- Log warnings for doing table lookup of something that doesn't exist
function Encounters.Level(code)
    if not levels[code] then
        local names = {}
        for id, encounter in pairs(Encounters.All) do
            if string.sub(id, 1, 4) == code .. "_" then
                for name, uuid in pairs(encounter.entities or {}) do
                    names[name] = UUID(uuid)
                end
                for name, uuid in pairs(encounter.vanilla or {}) do
                    names[name] = UUID(uuid)
                end
                for name, uuid in pairs(encounter.templates or {}) do
                    names[name] = UUID(uuid)
                end
            end
        end
        levels[code] = setmetatable(names, {
            __index = function(_, name)
                Logger:BasicWarning("Nothing called %s in the %s encounters", tostring(name), code)
            end,
        })
    end
    return levels[code]
end

local byLevel = {} -- built per level, so vanilla characters in two acts' encounters (e.g. Zevlor) get this level's label

-- Which encounter on this level something's in, for the logs. Gives the label and its name, or nil
function Encounters.Find(object, code)
    local byUuid = byLevel[code]
    if not byUuid then
        byUuid = {}
        for id, encounter in pairs(Encounters.All) do
            if string.sub(id, 1, 3) == code then
                local label = code .. " " .. encounter.name
                for name, uuid in pairs(encounter.entities or {}) do
                    byUuid[UUID(uuid)] = { label = label, name = name }
                end
                for name, uuid in pairs(encounter.vanilla or {}) do
                    byUuid[UUID(uuid)] = { label = label, name = name }
                end
            end
        end
        byLevel[code] = byUuid
    end
    local entry = byUuid[UUID(object)]
    if entry then
        return entry.label, entry.name
    end
end

-- ==================================== MCM ====================================
-- Turning an encounter off hides whatever of it is out when you next load the level, and turning it back on brings those back.
-- Anything that hasn't come out yet stays put, the level files check EncounterOn before starting it.

local GetHidden, SetHidden = Helpers.EventState("HiddenEncounters", Log)

-- IsDead doesn't work on items
local function Gone(entity)
    if Osi.IsItem(entity) == 1 then
        return Osi.IsDestroyed(entity) == 1
    end
    return Osi.IsDead(entity) == 1
end

function Encounters.On(id)
    local encounter = Encounters.All[id]
    if not encounter then
        Logger:BasicWarning("Nothing called %s in Encounters.All", tostring(id))
        return true
    end
    if encounter.toggle == false then
        return true
    end
    return Config.Get(encounter.toggle or id, true) ~= false
end

-- local EncounterOn, e.g. Encounters.EncounterOn("WLD"), then EncounterOn(9) or EncounterOn("Boss1")
function Encounters.EncounterOn(code)
    return function(encounter)
        return Encounters.On(code .. "_" .. encounter)
    end
end

-- Before the level's Load, so the level sees them back where they were
function Encounters.Restore(code)
    for id, encounter in pairs(Encounters.All) do
        if string.sub(id, 1, 4) == code .. "_" then
            local hidden = GetHidden(id)
            if hidden and Encounters.On(id) then
                Log("%s %s turned back on, bringing back %s", code, encounter.name, #hidden)
                for _, entity in ipairs(hidden) do
                    -- Encounter scripts (chicken killer) can kill dudes while they're hidden, leave off stage corpses off stage
                    if not Gone(entity) then
                        Osi.SetOnStage(entity, 1)
                    end
                end
                SetHidden(id, nil)
            end
        end
    end
end

-- After the level's Load, dudes already set OffStage
function Encounters.Hide(code)
    for id, encounter in pairs(Encounters.All) do
        if string.sub(id, 1, 4) == code .. "_" and not Encounters.On(id) then
            local hidden = GetHidden(id) or {}
            local before = #hidden
            for _, entity in pairs(encounter.entities or {}) do
                if Osi.IsOnStage(entity) == 1 and not Gone(entity) then
                    Osi.SetOnStage(entity, 0)
                    table.insert(hidden, entity)
                end
            end
            if #hidden > before then
                Log("%s %s turned off, hid %s", code, encounter.name, #hidden - before)
                SetHidden(id, hidden)
            end
        end
    end
end

-- For dudes a level gets rid of for good, crosses them off what Hide wrote down so turning it back on doesn't bring them back
function Encounters.Remove(id, entities)
    local removed = {}
    for _, entity in ipairs(entities) do
        Osi.SetOnStage(entity, 0)
        removed[UUID(entity)] = true
    end
    local hidden = GetHidden(id)
    if not hidden then
        return
    end
    -- Hide writes down the full names from Encounters.All, levels pass bare UUIDs, so compare the UUIDs.
    local kept = {}
    for _, entity in ipairs(hidden) do
        if not removed[UUID(entity)] then
            table.insert(kept, entity)
        end
    end
    if #kept < #hidden then
        SetHidden(id, #kept > 0 and kept or nil)
    end
end

-- ==================================== Return ====================================

return Encounters
