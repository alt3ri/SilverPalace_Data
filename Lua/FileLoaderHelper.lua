local FileLoaderHelper = {}
local json = require("Util/Json/dkjson")

function FileLoaderHelper.LoadJsonFile(path, tag, directoryType)
  local data = _SP.LoadManager:LoadFileToString(path, tag, directoryType)
  if "" == data then
    return false
  end
  return json.decode(data)
end

function FileLoaderHelper.SaveJsonFile(path, data, directoryType)
  local data = json.encode(data, {indent = true})
  _SP.LoadManager:SaveStringToFile(path, data, directoryType)
end

function FileLoaderHelper.DeleteJsonFile(path, directoryType)
  _SP.LoadManager:DeleteFile(path, directoryType)
end

function FileLoaderHelper.GetProtoFilesList()
  local protoFilesStr = _SP.LoadManager:FindFiles("ProtoPB/", "*.pb", _SP.PathUtil.DirectoryType.Content)
  local list = {}
  local splitFlag = "/"
  string.gsub(protoFilesStr, "[^" .. splitFlag .. "]+", function(w)
    table.insert(list, w)
  end)
  local CSProtoList = {}
  for i, v in ipairs(list) do
    table.insert(CSProtoList, v)
  end
  return CSProtoList
end

function FileLoaderHelper.GetLogFilesList()
  local logFilesStr = _SP.LoadManager:FindFiles("Logs/", "*.log", _SP.PathUtil.DirectoryType.Saved)
  local logFilesList = {}
  local splitFlag = "/"
  string.gsub(logFilesStr, "[^" .. splitFlag .. "]+", function(w)
    table.insert(logFilesList, w)
  end)
  return logFilesList
end

return FileLoaderHelper
