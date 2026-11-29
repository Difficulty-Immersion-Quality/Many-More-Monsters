-- ==================================== Data ====================================
-- Load with: local Data = Ext.Require("MonsterJam/Common/Data.lua")
-- TODO: Only patrol stuff for now, everything else is still in the level files.

local Data = {}

-- Act 1
Data.WLD_Main_A = {
    -- Patrols
    AlphaM = "MMM_AMINOTAUR_3cefad8c-5cad-4821-a7c7-77ec2201db48",
    ZhentDog = "71cc2238-b47d-410b-93a3-6c7655c6169b",
    DockDuergar = "5b7acfc9-269d-49ba-a2de-727cde8f7f3c",
    MamaBear = "MMM_LOGBEAR_5daaafd1-d23c-41bf-b915-ae129e6c4cf9",
    -- Random wanderers
    AmbushID1 = "998da1c1-b588-4d92-b673-7bad5c71095e",
    AmbushID2 = "75db3611-eca6-41b6-ac65-23a0efe7129c",
    DSpider0 = "MMM_TINYDEFILEDSPIDY_bd90907e-e315-4432-b54d-1e87e232042d",
    -- Duergar army march
    DArmyRanger = "f1a2a17b-01bf-4db0-a243-96a8fd51143f",
    DArmyCleric1 = "5cb04855-2d47-4c17-96d5-eb6f9d5a3195",
    DArmyNecro = "ab119210-5a8a-4121-afc5-6ba1d2f41d7c",
    DArmyFighter = "d3806ca4-a30b-4a57-886e-367c72a4283b",
    DArmyCleric2 = "92751f24-cd64-4627-9cbd-6ff0660b8acd",
}

-- Act 3
Data.BGO_Main_A = {
    -- Rivington
    RivingtonPatrol1 = "MMM_RIVINGTONPATROL_6e8518a8-c7c3-4e78-9515-43e620d82472",
    RivingtonPatrol2 = "MMM_RIVINGTONPATROL_0944a300-cdd8-4d9d-9ac3-cf8e90b9b23e",
    RivingtonPatrol3 = "MMM_RIVINGTONPATROL_3f954530-e65e-4739-9d21-97557f729981",
    RivingtonPatrol4 = "MMM_RIVINGTONPATROL_d8a8f915-d71f-4207-8a89-8161ef87ebf8",
    RivingtonPatrol5 = "MMM_RIVINGTONPATROL_e8073df8-3ca3-4e5f-bab7-32d5ea09d2c0",
}

return Data
