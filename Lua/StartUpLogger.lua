local StartUpLogger = {}

function StartUpLogger.Error(info)
  error(info)
end

function StartUpLogger.Log(info)
  print(info)
end

return StartUpLogger
