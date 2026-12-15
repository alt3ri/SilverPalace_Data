local json = require("Util/Json/dkjson")
local PerformanceAutomationComm = {}
PerformanceAutomationComm._runtime_path = "Logs/auto_profile_runtime.log"
PerformanceAutomationComm._result_path = "Logs/auto_profile_result.log"
PerformanceAutomationComm._record_tag = "StepRecorder"
PerformanceAutomationComm._record_dir = _SP.PathUtil.DirectoryType.Saved
PerformanceAutomationComm.runtag = nil

function PerformanceAutomationComm:InitRecorder(path, reset)
  return _SP.LoadManager:SaveStringToFile(self._runtime_path, "", self._record_dir, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
end

function PerformanceAutomationComm:RecordStep(stepKey, success, extra)
  if nil == stepKey then
    return
  end
  local currentNode = self.runtag or "UNKNOWN"
  if nil == self.runtag and nil ~= self.ParseRunTag then
    local tag = self:ParseRunTag()
    currentNode = tag
    self.runtag = tag
  end
  local errorMessage = tostring(stepKey)
  if extra and type(extra) == "table" and nil ~= extra.error_message then
    local extraMsg = tostring(extra.error_message)
    if "" ~= extraMsg then
      errorMessage = errorMessage .. " | " .. extraMsg
    end
  end
  local record = {
    current_node = currentNode,
    error_code = -1,
    error_message = errorMessage
  }
  if extra and type(extra) == "table" then
    if nil ~= extra.error_code then
      record.error_code = extra.error_code
    end
    for k, v in pairs(extra) do
      if "error_code" ~= k and "error_message" ~= k then
        record[k] = v
      end
    end
  end
  return _SP.LoadManager:SaveStringToFile(self._runtime_path, json.encode(record, {indent = true}), self._record_dir, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
end

function PerformanceAutomationComm:FlushResult()
  local content = _SP.LoadManager:LoadFileToString(self._runtime_path, self._record_tag, self._record_dir)
  if not content or "" == content then
    _SP.Logger.Log("CopyRecordFile: \229\142\159\230\150\135\228\187\182\228\184\186\231\169\186\230\136\150\228\184\141\229\173\152\229\156\168")
    return false
  end
  local ok, record = pcall(json.decode, content)
  if ok and nil ~= record then
    record.error_code = 0
    local resultContent = json.encode(record, {indent = true})
    _SP.LoadManager:SaveStringToFile(self._result_path, resultContent, self._record_dir, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
    record.error_code = -1
    _SP.LoadManager:SaveStringToFile(self._runtime_path, json.encode(record, {indent = true}), self._record_dir, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
  else
    _SP.LoadManager:SaveStringToFile(self._result_path, content, self._record_dir, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
  end
  return true
end

function PerformanceAutomationComm:LoadPathFindingFileLines(RunPointFilePaths)
  local saved_dir = UE.UKismetSystemLibrary.GetProjectSavedDirectory()
  local result = {}
  local file_boundaries = {}
  for _, filePath in ipairs(RunPointFilePaths) do
    local stringData = _SP.LoadManager:LoadFileToString(filePath, "AutomationPerformanceRunMap", _SP.PathUtil.DirectoryType.Saved)
    if not stringData or false == stringData then
      _SP.Logger.LogFormat("PerformanceCollectionAutomation: File %s not found. Please check /%s", filePath, saved_dir)
    else
      local startIdx = #result + 1
      local lines = _SP.SPUtil.split(stringData, "\n", true)
      for i = 1, #lines do
        result[#result + 1] = lines[i]
      end
      local name = string.match(filePath, "([^/\\]+)%.txt$") or filePath
      file_boundaries[#file_boundaries + 1] = {name = name, startLine = startIdx}
    end
  end
  return result, file_boundaries
end

function PerformanceAutomationComm:ParsePathFindingPositions(lines)
  local track_points = _SP.BaseType.TArray.New()
  local positions = _SP.BaseType.TArray.New()
  for _, line in ipairs(lines) do
    local posArr = _SP.SPUtil.split(line, ",", true)
    local x = tonumber(posArr[1])
    local y = tonumber(posArr[2])
    local z = tonumber(posArr[3])
    if x and y and z then
      local pos = _SP.BaseType.FVector:new(x, y, z)
      local idx = positions:Add(pos)
      if #posArr > 3 then
        track_points[idx] = tonumber(posArr[4])
      end
    end
  end
  return positions, track_points
end

function PerformanceAutomationComm:ParseRunTag()
  local switches = UE.USPFunctionLibrary.GetCommandParseSwitches()
  if nil == switches then
    return "Unknown"
  end
  for i = 1, switches:Num() do
    local command = switches:Get(i)
    if string.find(command, "^runtag") then
      local tagValue = string.match(command, "^runtag=(.*)$")
      if tagValue then
        return tagValue
      end
    end
  end
  return "Unknown"
end

return PerformanceAutomationComm
