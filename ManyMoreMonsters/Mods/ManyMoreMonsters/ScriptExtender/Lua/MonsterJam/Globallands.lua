-- ==================================== Helpers ====================================

local Helpers    = Ext.Require("Utilities/Helpers.lua")
local Data       = Ext.Require("MonsterJam/Common/Data.lua")

local Null     = Data.Null
local Factions = Data.Factions
local Flags    = Data.Flags
local Tags     = Data.Tags
local DCs      = Data.DCs
local Text     = Data.Text

local SpeakOverhead = Helpers.SpeakOverhead
local UUID          = Helpers.UUID
local PreparedBoost = Helpers.PreparedBoost
local NeverAppeared = Helpers.NeverAppeared
local CountDead     = Helpers.CountDead
local AllDead       = Helpers.AllDead
local InList        = Helpers.InList
local DisplayName   = Helpers.DisplayName
local Print         = Helpers.Print
local Notify        = Helpers.Notify
local NotifyAll     = Helpers.NotifyAll
local MessageBox    = Helpers.MessageBox
local Log           = Helpers.Logger("GLO")

-- ==================================== Companions ====================================

local Companions = {
    Karlach     = "S_Player_Karlach_2c76687d-93a2-477b-8b18-8a14b549304c",
    Minsc       = "S_Player_Minsc_0de603c5-42e2-4811-9dad-f652de080eba",
    Minthara    = "S_GOB_DrowCommander_25721313-0c15-4935-8176-9f134385451b",
    Halsin      = "S_GLO_Halsin_7628bc0e-52b8-42a7-856a-13a6fd413323",
    Jaheira     = "S_Player_Jaheira_91b6b200-7d00-4d62-8dc9-99e8339dfa1a",
    Gale        = "S_Player_Gale_ad9af97d-75da-406a-ae13-7071c563f604",
    Astarion    = "S_Player_Astarion_c7c13742-bacd-460a-8f65-f864fe41f255",
    Laezel      = "S_Player_Laezel_58a69333-40bf-8358-1d17-fff240d7fb12",
    Wyll        = "S_Player_Wyll_c774d764-4a17-48dc-b470-32ace9ce447d",
    Shadowheart = "S_Player_ShadowHeart_3ed74f06-3c60-42dc-83f6-f034cb47c679",
}

-- ==================================== Ambush ====================================

-- Ext.Osiris.RegisterListener("EnteredCombat", 2, "after", function(object, combat)
--     -- Remove Ambush from enemies in combat
--     if Osi.HasActiveStatus(object, "MMM_AMBUSHING") == 1 then
--         Osi.RemoveStatus(object, "MMM_AMBUSHING")
--     end
-- end)

-- Animal Saved

-- ==================================== Camp coordinates ====================================

-- Act One
-- Wilderness Campsite: This is the primary campsite the party visit when in the Wilderness or its outdoor locations.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -644.44354248047, 0.0, -186.83346557617, "", 1, 1, 1, 0, 1)

-- Overgrown Chapel Campsite: Interior of the Overgrown Ruins or inside the Shattered Sanctum of the Goblin Camp.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -827.49859619141, -0.0009765625, -77.206909179688, "", 1, 1, 1, 0, 1)

-- Blighted Village (Basement) Campsite: In the basement / cellar of any home in the Blighted Village.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -1084.6918945312, 3.0040740966797e-05, -23.621147155762, "", 1, 1, 1, 0, 1)

-- Cavern Campsite: In the Whispering Depths.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -854.74224853516, -0.025309756398201, -378.09487915039, "", 1, 1, 1, 0, 1)

-- Underdark Campsite: In the primary Underdark region.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -1086.0716552734, -0.56640625, -224.98709106445, "", 1, 1, 1, 0, 1)

-- Underdark (Grymforge) In the Grymforge area of the Underdark.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -978.81683349609, 13.9208984375, -370.20126342773, "", 1, 1, 1, 0, 1)

-- Underground Campsite: In underground over-land regions such as the Zhentarim Basement or the Underground Passage.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -853.39965820312, -0.0009765625, -232.33283996582, "", 1, 1, 1, 0, 1)

-- Rosymorn Monastery Trail Campsite: In the main area of Rosymorn Monastery Trail.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), -400.93112182617, 26.252183914185, -1000.9058227539, "", 1, 1, 1, 0, 1)

-- Crèche Y'llek Campsite: Inside Crèche Y'llek.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), 570.75732421875, 18.359375, -902.02197265625, "", 1, 1, 1, 0, 1)

-- Act Two
-- Shadow-Cursed Lands Campsite: In many of the areas within the Shadow-Cursed Lands.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )

-- The Last Light Inn Campsite: In the Last Light Inn location of the Shadow-Cursed Lands.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )

-- The Gauntlet of Shar Campsite: In the Gauntlet of Shar.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )

-- Moonrise Towers Campsite: In Moonrise Towers.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )

-- Act Three
-- Wyrm's Lookout Campsite: Intermission after completing Act Two.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )

-- Rivington Campsite: In Rivington or Wyrm's Rock.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )

-- Baldur's Gate Alley Campsite: In the Lower City.
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )

-- Elfsong Tavern Suite
-- Osi.TeleportToPosition(Osi.GetHostCharacter(), )
