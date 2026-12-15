local Match3OfflineLogger = {}

function Match3OfflineLogger.Install()
  _SP = _SP or {}
  if _SP.Logger then
    return _SP.Logger
  end
  local Logger = {
    Records = {}
  }
  
  local function Record(Level, Format, ...)
    local Message = string.format(Format, ...)
    Logger.Records[#Logger.Records + 1] = {Level = Level, Message = Message}
    if #Logger.Records > 256 then
      table.remove(Logger.Records, 1)
    end
  end
  
  function Logger.LogError(Format, ...)
    Record("Error", Format, ...)
  end
  
  function Logger.LogWarn(Format, ...)
    Record("Warn", Format, ...)
  end
  
  function Logger.Log(Format, ...)
    Record("Log", Format, ...)
  end
  
  _SP.Logger = Logger
  return Logger
end

return Match3OfflineLogger
