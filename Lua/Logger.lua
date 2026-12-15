local LogConfig = require("Global/Common/LogConfig")
local Logger = {}
print("LuaLogger Init")

local function LogDebug(...)
end

local function LogWarn(...)
end

local function LogError(...)
end

local function LogErrorWithoutPanel(...)
end

function Logger.Log(...)
end

function _SP.LogStack()
end

function Logger.LogWithGFrameNumber(...)
end

function Logger.LogWarn(...)
end

function Logger.LogError(...)
end

function Logger.LogErrorWithoutPanel(...)
end

function Logger.LogFormat(...)
end

function Logger.LogTable(TableName, Table)
end

function Logger.LogCfgError(tbl, key, field, description, ...)
end

return Logger
