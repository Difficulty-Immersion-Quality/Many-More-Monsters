-- Largely stolen from Auto_Sell_Loot - https://www.nexusmods.com/baldursgate3/mods/2435 Thx m8 (｡･∀･)ﾉﾞ

---@class Logger
Logger = {}

Logger.fileName = "log.txt"
Logger.logBuffer = {}
Logger.timer = nil
Logger.prefix = true
---@type "buffer"|"timer"
Logger.mode = "buffer"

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

local TEXT_COLORS = {
    black = 30,
    red = 31,
    green = 32,
    yellow = 33,
    cyan = 34,
    magenta = 35,
    blue = 36,
    white = 37,
}

-- The two functions from the old FileUtils the logger used, nothing else in the mod needed the rest.
--- Builds the absolute file path to the mod's ScriptExtender directory
---@param filepath string
---@return string
local function BuildAbsoluteFileTargetPath(filepath)
    return Ext.Mod.GetMod(ModuleUUID).Info.Directory .. "/" .. filepath
end

--- Loads a file under the mod's ScriptExtender directory
---@param filepath string relative to the mod directory
---@return string|nil
local function LoadFile(filepath)
    local success, result = xpcall(function()
        return Ext.IO.LoadFile(BuildAbsoluteFileTargetPath(filepath))
    end, debug.traceback)

    if not success then
        if result then
            Logger:BasicError("Failed to load %s due to error\n\t%s",
                BuildAbsoluteFileTargetPath(filepath),
                result)
        end
    else
        return result
    end
end

---@return Logger
function Logger:new(fileName, prefix)
    ---@type Logger
    local instance = {}

    setmetatable(instance, self)
    self.__index = self

    instance.fileName = fileName or self.fileName
    instance.logBuffer = {}
    instance.prefix = prefix == nil and true or prefix

    return instance
end

local function GetTimestamp()
    local time = Ext.Timer.MonotonicTime()
    local milliseconds = time % 1000
    local seconds = math.floor(time / 1000) % 60
    local minutes = math.floor((time / 1000) / 60) % 60
    local hours = math.floor(((time / 1000) / 60) / 60) % 24
    return string.format("[%02d:%02d:%02d.%03d]",
        hours, minutes, seconds, milliseconds)
end

local function ConcatPrefix(prefix, message)
    local paddedPrefix = prefix .. string.rep(" ", 25 - #prefix) .. " : "

    if type(message) == "table" then
        local serializedMessage = Ext.Json.Stringify(message)
        return paddedPrefix .. serializedMessage
    else
        return paddedPrefix .. tostring(message)
    end
end

local function ConcatOutput(...)
    local varArgs = { ... }
    local outStr = ""
    local firstDone = false
    for _, v in pairs(varArgs) do
        if not firstDone then
            firstDone = true
            outStr = tostring(v)
        else
            outStr = outStr .. " " .. tostring(v)
        end
    end
    return outStr
end
local function GetRainbowText(text)
    local colors = { "31", "33", "32", "36", "35", "34" } -- Red, Yellow, Green, Cyan, Magenta, Blue
    local coloredText = ""
    for i = 1, #text do
        local char = text:sub(i, i)
        local color = colors[i % #colors + 1]
        coloredText = coloredText .. string.format("\x1b[%sm%s\x1b[0m", color, char)
    end
    return coloredText
end

-- Debug on/off. On by default without MCM
function Logger:IsLogLevelEnabled(logLevel)
    return logLevel <= self.PrintTypes.INFO or MCM == nil or MCM.Get("debug")
end

--- Function to print text with custom colors, message type, custom prefix, rainbowText, and prefix length
function Logger:BasicPrint(content, messageType, textColor, customPrefix, rainbowText, prefixLength)
    prefixLength = self.prefix and (prefixLength or 15) or 0
    messageType = messageType or self.PrintTypes.INFO
    local textColorCode = textColor or TEXT_COLORS.cyan -- Default to cyan

    customPrefix = customPrefix or Ext.Mod.GetMod(ModuleUUID).Info.Name
    local padding = string.rep(" ", prefixLength - #customPrefix)
    local message = ConcatOutput(ConcatPrefix(customPrefix .. padding .. "  [" .. self.PrintTypes[messageType] .. "]" .. " (" .. (Ext.IsClient() and "C" or "S") .. ")", content))

    if self.prefix then
        self:LogMessage(ConcatOutput("[" .. self.PrintTypes[messageType] .. "]" .. " (" .. (Ext.IsClient() and "C" or "S") .. ")", content))
    else
        self:LogMessage(content)
    end
    if messageType <= self.PrintTypes.INFO then
        local coloredMessage = rainbowText and GetRainbowText(message) or
            string.format("\x1b[%dm%s\x1b[0m", textColorCode, message)
        if messageType == self.PrintTypes.ERROR then
            Ext.Log.PrintError(coloredMessage)
        elseif messageType == self.PrintTypes.WARNING then
            Ext.Log.PrintWarning(coloredMessage)
        else
            Ext.Log.Print(coloredMessage)
        end
    end
end

-- Dropped the entity/userdata serialising here, the mod only ever logs text and plain tables
local function stringifyTableArgs(...)
    local args = { ... }
    for i, val in ipairs(args) do
        if type(val) == "table" then
            args[i] = Ext.Json.Stringify(val, {
                AvoidRecursion = true,
                IterateUserdata = true,
                StringifyInternalTypes = true
            })
        end
    end

    return table.unpack(args)
end

function Logger:BasicError(content, ...)
    if self:IsLogLevelEnabled(self.PrintTypes.ERROR) then
        self:BasicPrint(string.format(content, stringifyTableArgs(...)), self.PrintTypes.ERROR, TEXT_COLORS.red)
    end
end

function Logger:BasicWarning(content, ...)
    if self:IsLogLevelEnabled(self.PrintTypes.WARNING) then
        self:BasicPrint(string.format(content, stringifyTableArgs(...)), self.PrintTypes.WARNING, TEXT_COLORS.yellow)
    end
end

function Logger:BasicDebug(content, ...)
    if self:IsLogLevelEnabled(self.PrintTypes.DEBUG) then
        self:BasicPrint(string.format(content, stringifyTableArgs(...)), self.PrintTypes.DEBUG)
    end
end

function Logger:BasicTrace(content, ...)
    if self:IsLogLevelEnabled(self.PrintTypes.TRACE) then
        self:BasicPrint(string.format(content, stringifyTableArgs(...)), self.PrintTypes.TRACE)
    end
end

function Logger:BasicInfo(content, ...)
    if self:IsLogLevelEnabled(self.PrintTypes.INFO) then
        self:BasicPrint(string.format(content, stringifyTableArgs(...)), self.PrintTypes.INFO)
    end
end

local bufferLimit = 50

function Logger:FlushLogBuffer()
    if #self.logBuffer == 0 then return end
    local fileContent = LoadFile(self.fileName) or ""
    local logMessages = table.concat(self.logBuffer, "\n")
    Ext.IO.SaveFile(BuildAbsoluteFileTargetPath(self.fileName), fileContent .. logMessages .. "\n")
    self.logBuffer = {}
end

function Logger:LogMessage(message)
    local logMessage = (self.prefix and (GetTimestamp() .. " ") or "") .. message
    table.insert(self.logBuffer, logMessage)

    if self.mode == "buffer" then
        if self.timer then
            Ext.Timer.Cancel(self.timer)
            self.timer = nil
        end

        if #self.logBuffer >= bufferLimit then
            self:FlushLogBuffer()
        else
            self.timer = Ext.Timer.WaitFor(500, function()
                self:FlushLogBuffer()
                self.timer = nil
            end)
        end
    else
        if not self.timer then
            self.timer = Ext.Timer.WaitFor(3000, function()
                self:FlushLogBuffer()
                self.timer = nil
            end)
        end
    end
end

function Logger:ClearLogFile()
    if LoadFile(self.fileName) then
        Ext.IO.SaveFile(BuildAbsoluteFileTargetPath(self.fileName), "")
    end
end

Logger:ClearLogFile()

if Ext.IsClient() then
    local childPath = {}

    ---@param parent NoesisBaseComponent
    ---@return NoesisBaseComponent?
    local function recursiveFindForHitChance(parent, nodeName)
        local success, name = pcall(function(...)
            return parent:GetProperty("Name")
        end)

        if success and name == nodeName then
            return parent
        else
            local success, childrenCount = pcall(function(...)
                return parent.ChildrenCount
            end)
            if success and childrenCount then
                for i = 1, childrenCount do
                    local node = recursiveFindForHitChance(parent:Child(i), nodeName)
                    if node then
                        table.insert(childPath, 1, i)
                        return node
                    end
                end
            end
        end
    end

    -- UI stuff goes through Ext.UI.Defer since SE v33, touching it outside that can crash the game
    Ext.RegisterConsoleCommand("Lab_FindNode", function(cmd, ...)
        local nodeName = ({ ... })[1]
        Ext.UI.Defer(function()
            local root = recursiveFindForHitChance(Ext.UI.GetRoot():Child(1):Child(1), nodeName)
            Logger:BasicInfo("%s", root and childPath or "Not Found")
        end)
    end)

    Channels.LogToPlayerOverhead:SetHandler(function(message, user)
        Ext.UI.Defer(function()
            local print_info                         = { Duration = 6, Text = message}

            local root                               = recursiveFindForHitChance(Ext.UI.GetRoot(), "OverheadInfo")
            -- A UI mod can swap the overhead out, so don't blow up if it's not there
            if not root then
                return
            end
            root.DataContext.CurrentSubtitleDuration = print_info.Duration
            root.DataContext.CurrentSubtitle         = print_info.Text
        end)
    end)
end
