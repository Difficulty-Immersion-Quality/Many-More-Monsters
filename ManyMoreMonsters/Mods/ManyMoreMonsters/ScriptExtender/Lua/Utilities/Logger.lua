-- Largely stolen from Auto_Sell_Loot - https://www.nexusmods.com/baldursgate3/mods/2435 Thx m8 (｡･∀･)ﾉﾞ

---@class Logger
Logger = {}

Logger.logBuffer = {}
Logger.timer = nil

Logger.PrintTypes = {
    TRACE = 5,
    DEBUG = 4,
    INFO = 3,
    WARNING = 2,
    ERROR = 1,
    OFF = 0,
    [5] = "TRACE",
    [4] = "DEBUG",
    [3] = "INFO",
    [2] = "WARNING",
    [1] = "ERROR",
    [0] = "OFF",
}

-- BRITISH SPELLING.
local TEXT_COLOURS = {
    black = 30,
    red = 31,
    green = 32,
    yellow = 33,
    blue = 34,
    magenta = 35,
    cyan = 36,
    white = 37,
}

-- These take any number of values, the IDE helpers just say they take none.
---@type fun(...)
local Print = Ext.Log.Print
---@type fun(...)
local PrintWarning = Ext.Log.PrintWarning
---@type fun(...)
local PrintError = Ext.Log.PrintError

-- Same for every line, so worked out once
local LogPath = Ext.Mod.GetMod(ModuleUUID).Info.Directory .. "/log.txt"
local ModName = Ext.Mod.GetMod(ModuleUUID).Info.Name
local ConsolePrefix = ModName .. string.rep(" ", 15 - #ModName) .. "  "
local Side = Ext.IsClient() and "C" or "S"
local BufferLimit = 50

local function GetTimestamp()
    local time = Ext.Timer.MonotonicTime()
    local seconds = time // 1000
    return string.format("[%02d:%02d:%02d.%03d]", seconds // 3600 % 24, seconds // 60 % 60, seconds % 60, time % 1000)
end

-- Tables go in as JSON, everything else as is
local function stringifyTableArgs(...)
    local args = table.pack(...)
    for i = 1, args.n do
        if type(args[i]) == "table" then
            args[i] = Ext.Json.Stringify(args[i])
        end
    end
    return table.unpack(args, 1, args.n)
end

-- Debug on/off. On by default without MCM
function Logger:IsLogLevelEnabled(logLevel)
    return logLevel <= self.PrintTypes.INFO or MCM == nil or MCM.Get("debug")
end

-- Everything goes to log.txt, INFO and up go to the console too
function Logger:BasicPrint(content, messageType, textColor)
    local tag = "[" .. self.PrintTypes[messageType] .. "] (" .. Side .. ")"
    self:LogMessage(tag .. " " .. content)
    if messageType > self.PrintTypes.INFO then
        return
    end
    local prefix = ConsolePrefix .. tag
    local message = string.format("\x1b[%dm%s%s : %s\x1b[0m", textColor or TEXT_COLOURS.cyan, prefix, string.rep(" ", 25 - #prefix), content)
    if messageType == self.PrintTypes.ERROR then
        PrintError(message)
    elseif messageType == self.PrintTypes.WARNING then
        PrintWarning(message)
    else
        Print(message)
    end
end

local function PrintAt(logger, messageType, textColor, content, ...)
    if logger:IsLogLevelEnabled(messageType) then
        logger:BasicPrint(string.format(content, stringifyTableArgs(...)), messageType, textColor)
    end
end

function Logger:BasicError(content, ...)
    PrintAt(self, self.PrintTypes.ERROR, TEXT_COLOURS.red, content, ...)
end

function Logger:BasicWarning(content, ...)
    PrintAt(self, self.PrintTypes.WARNING, TEXT_COLOURS.yellow, content, ...)
end

function Logger:BasicInfo(content, ...)
    PrintAt(self, self.PrintTypes.INFO, nil, content, ...)
end

function Logger:BasicDebug(content, ...)
    PrintAt(self, self.PrintTypes.DEBUG, nil, content, ...)
end

function Logger:BasicTrace(content, ...)
    PrintAt(self, self.PrintTypes.TRACE, nil, content, ...)
end

-- Appends to log.txt instead of re-reading the whole file and rewriting it every time.
function Logger:FlushLogBuffer()
    if #self.logBuffer == 0 then
        return
    end
    Ext.IO.AppendFile(LogPath, table.concat(self.logBuffer, "\n") .. "\n")
    self.logBuffer = {}
end

-- Lines get written in one go half a second after the first one, or once 50 have piled up.
-- One timer per batch, rather than cancelling and making a new one (and a new function) for every line.
local function FlushLater()
    Logger.timer = nil
    Logger:FlushLogBuffer()
end

function Logger:LogMessage(message)
    local buffer = self.logBuffer
    buffer[#buffer + 1] = GetTimestamp() .. " " .. message
    if #buffer >= BufferLimit then
        if self.timer then
            Ext.Timer.Cancel(self.timer)
            self.timer = nil
        end
        self:FlushLogBuffer()
    elseif not self.timer then
        self.timer = Ext.Timer.WaitFor(500, FlushLater)
    end
end

function Logger:ClearLogFile()
    if Ext.IO.LoadFile(LogPath) then
        Ext.IO.SaveFile(LogPath, "")
    end
end

Logger:ClearLogFile()

if Ext.IsClient() then
    -- The bits of a Noesis element the search below uses. The IDE helpers' Child takes an extra argument that isn't there.
    ---@class MMMNoesisNode
    ---@field Name string
    ---@field ChildrenCount integer
    ---@field DataContext table
    ---@field Child fun(self: MMMNoesisNode, index: integer): MMMNoesisNode

    -- Made once up here and handed to pcall, instead of two new functions for every node in the tree.
    ---@param node MMMNoesisNode
    local function ReadName(node)
        return node.Name
    end

    ---@param node MMMNoesisNode
    local function ReadChildrenCount(node)
        return node.ChildrenCount
    end

    -- Walks the whole UI tree for the element with that Name. Pass path to get the child indexes leading to it.
    ---@param parent MMMNoesisNode
    ---@param nodeName string
    ---@param path integer[]?
    ---@return MMMNoesisNode?
    local function FindNodeByName(parent, nodeName, path)
        -- Reading .Name instead of GetProperty("Name"): GetProperty spams "has no property named 'Name'" in the console
        -- for every node that hasn't got one, and pcall can't stop that. .Name just errors, which pcall eats quietly.
        local hasName, name = pcall(ReadName, parent)
        if hasName and name == nodeName then
            return parent
        end
        local hasChildren, childrenCount = pcall(ReadChildrenCount, parent)
        if not (hasChildren and childrenCount) then
            return nil
        end
        for i = 1, childrenCount do
            local node = FindNodeByName(parent:Child(i), nodeName, path)
            if node then
                if path then
                    table.insert(path, 1, i)
                end
                return node
            end
        end
        return nil
    end

    -- UI stuff goes through Ext.UI.Defer since SE v33, touching it outside that can crash the game.
    Ext.RegisterConsoleCommand("Lab_FindNode", function(_, nodeName)
        Ext.UI.Defer(function()
            local root = Ext.UI.GetRoot() --[[@as MMMNoesisNode]]
            local path = {}
            local node = FindNodeByName(root:Child(1):Child(1), nodeName, path)
            Logger:BasicInfo("%s", node and path or "Not Found")
        end)
    end)

    Channels.LogToPlayerOverhead:SetHandler(function(message)
        Ext.UI.Defer(function()
            local root = Ext.UI.GetRoot() --[[@as MMMNoesisNode]]
            local overhead = FindNodeByName(root, "OverheadInfo")
            -- A UI mod can swap the overhead out, so don't blow up if it's not there.
            if not overhead then
                return
            end
            overhead.DataContext.CurrentSubtitleDuration = 6
            overhead.DataContext.CurrentSubtitle = message
        end)
    end)
end
