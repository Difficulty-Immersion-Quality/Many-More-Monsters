-- ==================================== Helpers ====================================
-- Load with: local Helpers = Ext.Require("MonsterJam/Common/Helpers.lua")

local Data = Ext.Require("MonsterJam/Common/Data.lua")

local Helpers = {}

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

function Helpers.UUID(guid)
    return guid and string.sub(guid, -36) or nil
end

-- ==================================== Helpers - Prepared
-- Gives the party MMM_PREPARED for the given number of turns, for when they spot an ambush coming

function Helpers.PreparedBoost(duration)
    for _, v in ipairs(Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter")) do
        local character = v.Uuid.EntityUuid
        if Osi.IsTagged(character, Data.Tags.Player) == 1 then
            Osi.ApplyStatus(character, "MMM_PREPARED", duration, 1, character)
        end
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
    for _, member in ipairs(list) do
        if Helpers.UUID(member) == Helpers.UUID(character) then
            return true
        end
    end
    return false
end

-- ==================================== Helpers - Level

function Helpers.OnLevel(level)
    return function()
        return Osi.GetRegion(Osi.GetHostCharacter()) == level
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

function Helpers.Notify(character, handle)
    Osi.ShowNotification(character, Ext.Loca.GetTranslatedString(handle))
end

function Helpers.MessageBox(character, handle)
    Osi.OpenMessageBox(character, Ext.Loca.GetTranslatedString(handle))
end

-- ==================================== Helpers - Display name
-- In-game name of a character or item, e.g. "Damon Eyesz". Nil if it hasn't got one

function Helpers.DisplayName(object)
    local entity = Ext.Entity.Get(Helpers.UUID(object))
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
    local uuid = Helpers.UUID(object)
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
        if not string.find(message, "%n", 1, true) then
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
        Logger:BasicDebug("%s", "[" .. tag .. "] " .. text)
    end
end

-- ==================================== Helpers - Return

return Helpers
