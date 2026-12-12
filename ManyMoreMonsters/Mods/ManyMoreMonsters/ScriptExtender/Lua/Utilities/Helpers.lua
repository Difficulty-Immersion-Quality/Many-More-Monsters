-- ==================================== Helpers ====================================
-- Load with: local Helpers = Ext.Require("Utilities/Helpers.lua")

local Data = Ext.Require("MonsterJam/Common/Data.lua")

local Helpers = {}

local sub  = string.sub
local find = string.find

-- ==================================== Helpers - Overhead dialogue
-- TODO: This could be more robust than just checking SG_Silenced.

function Helpers.SpeakOverhead(character, speakOverheadStatus)
    if Osi.HasActiveStatus(character, "SG_Silenced") == 0 then
        Osi.ApplyStatus(character, speakOverheadStatus, -1, 1, "")
    else
        Osi.ApplyStatus(character, "MMM_SPEAKOVERHEAD_BLOCKED", -1, 1, "")
    end
end

-- ==================================== Helpers - UUID
-- Osiris gives objects and flags as "Name_uuid", this cuts it down to the uuid so comparisons work either way

local function UUID(guid)
    return guid and sub(guid, -36)
end

Helpers.UUID = UUID

-- ==================================== Helpers - Prepared
-- Gives the party MMM_PREPARED for the given number of turns, for when they spot an ambush coming

function Helpers.PreparedBoost(duration)
    for _, player in ipairs(Helpers.Players()) do
        Osi.ApplyStatus(player, "MMM_PREPARED", duration, 1, player)
    end
end

-- ==================================== Helpers - Checks for Events

function Helpers.NeverAppeared(character)
    return Osi.IsOnStage(character) == 0 and Osi.IsDead(character) == 0
end

function Helpers.CountDead(list)
    local dead = 0
    for _, character in ipairs(list) do
        if Osi.IsDead(character) == 1 then
            dead = dead + 1
        end
    end
    return dead
end

function Helpers.AllDead(list)
    return Helpers.CountDead(list) == #list
end

function Helpers.InList(list, character)
    local id = UUID(character)
    for i = 1, #list do
        if UUID(list[i]) == id then
            return true
        end
    end
    return false
end

-- ==================================== Helpers - Players

function Helpers.Players()
    local players = {}
    for i, row in ipairs(Osi.DB_Players:Get(nil)) do
        players[i] = row[1]
    end
    return players
end

function Helpers.PlayersNear(object, range)
    local near = {}
    for _, player in ipairs(Helpers.Players()) do
        local distance = Osi.GetDistanceTo(object, player)
        if distance and distance <= range then
            near[#near + 1] = player
        end
    end
    return near
end

-- ==================================== Helpers - Level

function Helpers.OnLevel(level)
    return function()
        local host = Osi.GetHostCharacter() --[[@as GUIDSTRING]]
        return Osi.GetRegion(host) == level
    end
end

-- ==================================== Helpers - Event state
-- local GetEventState, SetEventState = Helpers.EventState("WildlandsEvents", Log), saves with the game

function Helpers.EventState(name, log)
    Ext.Vars.RegisterModVariable(ModuleUUID, name, { Server = true, Client = false, SyncToClient = false, Persistent = true })

    local function Get(key)
        local saved = Ext.Vars.GetModVariables(ModuleUUID)[name]
        return saved and saved[key]
    end

    local function Set(key, value)
        local vars  = Ext.Vars.GetModVariables(ModuleUUID)
        local saved = vars[name] or {}
        saved[key]  = value
        vars[name]  = saved
        log("Saved %s.%s: %s", name, key, type(value) == "table" and Ext.Json.Stringify(value) or tostring(value))
    end

    return Get, Set
end

-- ==================================== Helpers - Text

-- Shows in the subtitle slot like dialogue
function Helpers.Notify(character, handle)
    local userID = Osi.GetReservedUserID(character) --[[@as integer]]
    Channels.LogToPlayerOverhead:SendToClient(Ext.Loca.GetTranslatedString(handle), userID)
end

-- Send Notify to all clients
function Helpers.NotifyAll(handle)
    Channels.LogToPlayerOverhead:Broadcast(Ext.Loca.GetTranslatedString(handle))
end

-- Gross ass popup box
-- TODO: It doesn't show on screen for long enough really
function Helpers.Notification(character, handle)
    Osi.ShowNotification(character, Ext.Loca.GetTranslatedString(handle))
end

-- For big text boxes with a confirm
function Helpers.MessageBox(character, handle)
    Osi.OpenMessageBox(character, Ext.Loca.GetTranslatedString(handle))
end

-- ==================================== Helpers - Team Trajectile
-- They get knocked down, get back up and run for it. Same in every act, only the escape spot changes

local TrioPoof = "1b923cb2-133a-25bd-6cbf-f808ca1cb8d2"

local function RunForIt(member, escape)
    local thief = member.thief
    Ext.Timer.WaitFor(2000, function()
        Osi.CharacterMoveToPosition(thief, escape[1], escape[2], escape[3], "Sprint", "", 0)
        Helpers.SpeakOverhead(thief, member.bark)
        Osi.ApplyStatus(thief, "MMM_IGNOREAOO", 60, 1, "")
        Ext.Timer.WaitFor(2500, function()
            -- Second nudge in case the first move got interrupted
            Osi.CharacterMoveToPosition(thief, escape[1], escape[2], escape[3], "Sprint", "", 0)
            Ext.Timer.WaitFor(4000, function()
                Osi.PlayEffect(thief, TrioPoof, "", 1)
                Ext.Timer.WaitFor(500, function()
                    Osi.SetOnStage(thief, 0)
                end)
            end)
        end)
    end)
end

function Helpers.TrioRunsOff(character, trio, escape, log)
    local uuid = UUID(character)
    for _, member in ipairs(trio) do
        local thief = member.thief
        if uuid == UUID(thief) then
            Osi.SetFlag(member.flag, Data.Null, 0, 1)
            log("Team Trajectile: %s goes down and runs for it", member.name)
            Osi.SetCanFight(thief, 0)
            Osi.Resurrect(thief, "", 0)
            Osi.AddBoosts(thief, "Invulnerable", "", thief)
            RunForIt(member, escape)
            return
        end
    end
end

function Helpers.TrioResume(trio, escape, log)
    for _, member in ipairs(trio) do
        local thief = member.thief
        if Osi.GetFlag(member.flag, Data.Null) == 1 and Osi.IsOnStage(thief) == 1 then
            log("Team Trajectile: %s got saved mid run-off, finishing it", member.name)
            Osi.SetCanFight(thief, 0)
            Osi.AddBoosts(thief, "Invulnerable", "", thief)
            RunForIt(member, escape)
        end
    end
end

-- ==================================== Helpers - Display name
-- In-game name of a character or item, e.g. "Damon Eyesz". Nil if it hasn't got one

function Helpers.DisplayName(object)
    local entity = Ext.Entity.Get(UUID(object))
    if not (entity and entity.DisplayName) then
        return nil
    end
    local name = Ext.Loca.GetTranslatedString(entity.DisplayName.NameKey.Handle.Handle)
    if name ~= "" then
        return name
    end
end

-- Just print the UUID if there's no DisplayName
function Helpers.Print(object)
    local name = Helpers.DisplayName(object)
    local uuid = UUID(object)
    return name and ('"' .. name .. '" (' .. uuid .. ")") or uuid
end

-- ==================================== Helpers - Logging
-- local Log = Helpers.Logger("WLD"), then Log("Oof spawned on round %s", round). Goes to log.txt only

function Helpers.Logger(tag)
    return function(message, ...)
        if not Logger:IsLogLevelEnabled(Logger.PrintTypes.DEBUG) then
            return
        end
        local text
        if not find(message, "%n", 1, true) then
            text = string.format(message, ...)
        else
            local args = table.pack(...)
            local i = 0
            text = string.gsub(message, "%%([sn])", function(placeholder)
                i = i + 1
                if placeholder == "n" then
                    return Helpers.Print(args[i])
                end
                return tostring(args[i])
            end)
        end
        -- Logger:BasicDebug("%s", ...) asks MCM about debug a second time and formats the line again
        Logger:BasicPrint("[" .. tag .. "] " .. text, Logger.PrintTypes.DEBUG)
    end
end

-- ==================================== Helpers - Return

return Helpers
