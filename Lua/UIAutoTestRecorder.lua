local JsonBuilder = require("Global/GlobalSystem/AutomationSystem/Tool/UIAutoTestRecorder/UIAutoTestJsonBuilder")
local JsonPretty = require("Global/GlobalSystem/AutomationSystem/Tool/UIAutoTestRecorder/UIAutoTestJsonPretty")
local M = {}
local LOG_RELATIVE = "Logs/SilverPalace.log"
local STATE = {
  bRecording = false,
  SystemName = nil,
  JumpId = nil,
  LogByteOffset = 0
}

local function LogInfo(fmt, ...)
  if _SP and _SP.Logger and _SP.Logger.Log then
    _SP.Logger.Log("[UIAutoTestRecorder] " .. string.format(fmt, ...))
  end
end

local function LogWarn(fmt, ...)
  if _SP and _SP.Logger and _SP.Logger.LogWarn then
    _SP.Logger.LogWarn("[UIAutoTestRecorder] " .. string.format(fmt, ...))
  elseif _SP and _SP.Logger and _SP.Logger.LogWarning then
    _SP.Logger.LogWarning("[UIAutoTestRecorder] " .. string.format(fmt, ...))
  end
end

local function LogError(fmt, ...)
  if _SP and _SP.Logger and _SP.Logger.LogError then
    _SP.Logger.LogError("[UIAutoTestRecorder] " .. string.format(fmt, ...))
  end
end

function M.ValidateSystemName(systemName)
  if type(systemName) ~= "string" or "" == systemName then
    return false, "\231\179\187\231\187\159\229\144\141\228\184\141\232\131\189\228\184\186\231\169\186"
  end
  if not string.match(systemName, "^[A-Za-z][A-Za-z0-9_]*$") then
    return false, "\231\179\187\231\187\159\229\144\141\228\187\133\229\133\129\232\174\184\229\173\151\230\175\141\229\188\128\229\164\180\239\188\140\229\144\142\230\142\165\229\173\151\230\175\141/\230\149\176\229\173\151/\228\184\139\229\136\146\231\186\191"
  end
  return true, nil
end

local function GetFolderRelative(systemName)
  return "AutomationConfig/UIAutoTest_" .. systemName
end

local function GetSystemJsonRelative(systemName)
  return GetFolderRelative(systemName) .. "/UIAutoTest_" .. systemName .. ".json"
end

local function GetSuitJsonRelative(systemName)
  return GetFolderRelative(systemName) .. "/UIAutoTest_Suit_" .. systemName .. ".json"
end

local function ResolveSavedFullPath(relativePath)
  if _SP == nil or nil == _SP.PathUtil or nil == _SP.PathUtil.CombinePathByType then
    return nil
  end
  return _SP.PathUtil.CombinePathByType(relativePath, _SP.PathUtil.DirectoryType.Saved)
end

local function DeleteOutputFolderIfExists(systemName)
  local relative = GetFolderRelative(systemName)
  local fullPath = ResolveSavedFullPath(relative)
  local exists = false
  if fullPath and UE and UE.UBlueprintPathsLibrary and UE.UBlueprintPathsLibrary.DirectoryExists then
    exists = UE.UBlueprintPathsLibrary.DirectoryExists(fullPath) == true
  end
  if not exists then
    return true
  end
  local ok, err = pcall(function()
    _SP.LoadManager:DeleteDirectoryRecursively(relative, _SP.PathUtil.DirectoryType.Saved)
  end)
  if not ok then
    LogError("\229\136\160\233\153\164\230\151\167\231\155\174\229\189\149\229\164\177\232\180\165: %s err=%s", relative, tostring(err))
    return false
  end
  LogInfo("\229\183\178\229\136\160\233\153\164\230\151\167\231\155\174\229\189\149: %s", relative)
  return true
end

local function SetButtonClickPathDebug(bEnable)
  if UE == nil or nil == UE.USPUIFunctionLibrary or nil == UE.USPUIFunctionLibrary.SetButtonClickPathDebugEnabled then
    LogWarn("USPUIFunctionLibrary.SetButtonClickPathDebugEnabled \228\184\141\229\143\175\231\148\168")
    return false
  end
  UE.USPUIFunctionLibrary.SetButtonClickPathDebugEnabled(true == bEnable)
  return true
end

local function GetLogFileSize()
  local fullPath = ResolveSavedFullPath(LOG_RELATIVE)
  if type(fullPath) ~= "string" or "" == fullPath then
    return 0
  end
  local f = io.open(fullPath, "rb")
  if not f then
    return 0
  end
  local size = f:seek("end") or 0
  f:close()
  return size
end

local function ReadLogDelta(fromOffset)
  local fullPath = ResolveSavedFullPath(LOG_RELATIVE)
  if type(fullPath) ~= "string" or "" == fullPath then
    return nil, "\230\151\160\230\179\149\232\167\163\230\158\144\230\151\165\229\191\151\232\183\175\229\190\132"
  end
  local f = io.open(fullPath, "rb")
  if not f then
    return nil, "\230\151\160\230\179\149\230\137\147\229\188\128 " .. LOG_RELATIVE
  end
  f:seek("set", fromOffset or 0)
  local content = f:read("*a") or ""
  f:close()
  return content, nil
end

local function ShouldSkipUserWidget(userWidget)
  if type(userWidget) ~= "string" or "" == userWidget then
    return true
  end
  if "UMG_Common_GMUI" == userWidget or string.find(userWidget, "UMG_Common_GMUI", 1, true) ~= nil or 1 == string.find(userWidget, "UMG_Common_GM", 1, true) or 1 == string.find(userWidget, "UMG_Common_Debug", 1, true) or "UMG_Common_QAGMPanel" == userWidget or "UMG_QAGM_PreviewHost" == userWidget then
    return true
  end
  return false
end

local function FilterActionsForExport(actions)
  local filtered = {}
  for i = 1, #(actions or {}) do
    local action = actions[i]
    if action and not ShouldSkipUserWidget(action.UserWidget) then
      filtered[#filtered + 1] = action
    end
  end
  return filtered
end

local function MatchKvString(line, key)
  return string.match(line, "%{%s*\"key\"%s*:%s*\"" .. key .. "\"%s*,%s*\"value\"%s*:%s*\"([^\"]*)\"%s*%}")
end

local function IsSameAction(a, b)
  if nil == a or nil == b or a.Kind ~= b.Kind then
    return false
  end
  if a.UserWidget ~= b.UserWidget or a.Target ~= b.Target then
    return false
  end
  if a.Kind == "EditableText" then
    return a.Text == b.Text
  end
  return true
end

function M.ParseOutputActionLog(text)
  local actions = {}
  if type(text) ~= "string" or "" == text then
    return actions
  end
  for line in string.gmatch(text, "[^\r\n]+") do
    local action
    if string.find(line, "OutputEditableTextCommit", 1, true) then
      local userWidget = MatchKvString(line, "UserWidget")
      local target = MatchKvString(line, "Target")
      local textValue = MatchKvString(line, "Text")
      if userWidget and target then
        action = {
          Kind = "EditableText",
          UserWidget = userWidget,
          Target = target,
          Text = textValue or ""
        }
      end
    elseif string.find(line, "OutputButtonPath", 1, true) then
      local userWidget = MatchKvString(line, "UserWidget")
      local target = MatchKvString(line, "Target")
      if userWidget and target then
        action = {
          Kind = "Click",
          UserWidget = userWidget,
          Target = target
        }
      end
    end
    if action and not ShouldSkipUserWidget(action.UserWidget) then
      local last = actions[#actions]
      if not IsSameAction(last, action) then
        actions[#actions + 1] = action
      end
    end
  end
  return actions
end

function M.ParseOutputButtonPathLog(text)
  local clicks = {}
  local actions = M.ParseOutputActionLog(text)
  for i = 1, #actions do
    local action = actions[i]
    if action.Kind == "Click" then
      clicks[#clicks + 1] = {
        UserWidget = action.UserWidget,
        Target = action.Target
      }
    end
  end
  return clicks
end

local function SaveJson(relativePath, tableData)
  local encodeOk, jsonContent = pcall(function()
    return JsonPretty.Encode(tableData)
  end)
  if not encodeOk or type(jsonContent) ~= "string" then
    return false, "JSON encode failed: " .. tostring(jsonContent)
  end
  local saveOk, saveResult = pcall(function()
    return _SP.LoadManager:SaveStringToFile(relativePath, jsonContent, _SP.PathUtil.DirectoryType.Saved, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
  end)
  if not saveOk or true ~= saveResult then
    return false, "SaveStringToFile failed: " .. tostring(relativePath)
  end
  return true, nil
end

function M.IsRecording()
  return STATE.bRecording == true
end

function M.GetSystemName()
  return STATE.SystemName
end

local function NormalizeJumpId(jumpId)
  if nil == jumpId then
    return nil
  end
  local text = tostring(jumpId)
  text = string.match(text, "^%s*(.-)%s*$") or text
  if "" == text then
    return nil
  end
  local num = tonumber(text)
  if not num then
    return nil, "JumpId \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151"
  end
  return tostring(math.floor(num)), nil
end

local function ExecuteSystemJump(jumpId)
  if nil == jumpId then
    return true, nil
  end
  local numJumpId = tonumber(jumpId)
  if not numJumpId then
    return false, "\230\151\160\230\149\136 JumpId: " .. tostring(jumpId)
  end
  if nil == _SP or nil == _SP.SystemFunctionController or nil == _SP.SystemFunctionController.ExecuteSystemJump then
    return false, "SystemFunctionController.ExecuteSystemJump \228\184\141\229\143\175\231\148\168"
  end
  local reason = _SP.SystemFunctionController.Config and _SP.SystemFunctionController.Config.SwitchReason and _SP.SystemFunctionController.Config.SwitchReason.UserOperation
  _SP.SystemFunctionController:ExecuteSystemJump(numJumpId, reason)
  LogInfo("\229\183\178\230\137\167\232\161\140\231\179\187\231\187\159\232\183\179\232\189\172 JumpId=%s", tostring(jumpId))
  return true, nil
end

function M.Start(systemName, jumpId)
  local ok, err = M.ValidateSystemName(systemName)
  if not ok then
    return false, err
  end
  local normalizedJumpId, jumpErr = NormalizeJumpId(jumpId)
  if jumpErr then
    return false, jumpErr
  end
  if STATE.bRecording then
    return false, string.format("\229\183\178\229\156\168\229\189\149\229\136\182\228\184\173\239\188\136%s\239\188\137\239\188\140\232\175\183\229\133\136\229\129\156\230\173\162\229\175\188\229\135\186", tostring(STATE.SystemName))
  end
  if not DeleteOutputFolderIfExists(systemName) then
    return false, "\229\136\160\233\153\164\230\151\167\231\155\174\229\189\149\229\164\177\232\180\165"
  end
  local jumpOk, jumpExecErr = ExecuteSystemJump(normalizedJumpId)
  if not jumpOk then
    return false, jumpExecErr
  end
  SetButtonClickPathDebug(true)
  STATE.bRecording = true
  STATE.SystemName = systemName
  STATE.JumpId = normalizedJumpId
  STATE.LogByteOffset = GetLogFileSize()
  LogInfo("\229\188\128\229\167\139\229\189\149\229\136\182 SystemName=%s JumpId=%s LogOffset=%s AutoName=UIAutoTest_%s/UIAutoTest_Suit_%s", systemName, tostring(normalizedJumpId), tostring(STATE.LogByteOffset), systemName, systemName)
  if normalizedJumpId then
    return true, string.format("\229\188\128\229\167\139\229\189\149\229\136\182 UIAutoTest_%s\239\188\136\229\183\178\232\183\179\232\189\172 JumpId=%s\239\188\137", systemName, normalizedJumpId)
  end
  return true, string.format("\229\188\128\229\167\139\229\189\149\229\136\182 UIAutoTest_%s", systemName)
end

function M.StopAndExport()
  if not STATE.bRecording or type(STATE.SystemName) ~= "string" then
    return false, "\229\189\147\229\137\141\230\156\170\229\156\168\229\189\149\229\136\182"
  end
  local systemName = STATE.SystemName
  local jumpId = STATE.JumpId
  local logText, readErr = ReadLogDelta(STATE.LogByteOffset)
  STATE.bRecording = false
  STATE.SystemName = nil
  STATE.JumpId = nil
  STATE.LogByteOffset = 0
  if nil == logText then
    return false, readErr or "\232\175\187\229\143\150\230\151\165\229\191\151\229\164\177\232\180\165"
  end
  local actions = FilterActionsForExport(M.ParseOutputActionLog(logText))
  local clickCount = 0
  local editableCount = 0
  for i = 1, #actions do
    if actions[i].Kind == "EditableText" then
      editableCount = editableCount + 1
    else
      clickCount = clickCount + 1
    end
  end
  if 0 == #actions then
    LogWarn("\230\156\170\232\167\163\230\158\144\229\136\176\228\187\187\228\189\149 OutputButtonPath / OutputEditableTextCommit\239\188\136\229\183\178\229\137\148\233\153\164 UMG_Common_GMUI \231\173\137 GM \233\157\162\230\157\191\239\188\137\239\188\140\228\187\141\229\134\153\229\135\186\231\169\186 ChildList \233\133\141\231\189\174")
  end
  if not DeleteOutputFolderIfExists(systemName) then
    return false, "\229\175\188\229\135\186\229\137\141\229\136\160\233\153\164\230\151\167\231\155\174\229\189\149\229\164\177\232\180\165"
  end
  local systemConfig = JsonBuilder.BuildSystemConfig(systemName, actions, jumpId)
  local suitConfig = JsonBuilder.BuildSuitConfig(systemName)
  local systemPath = GetSystemJsonRelative(systemName)
  local suitPath = GetSuitJsonRelative(systemName)
  local saveOk, saveErr = SaveJson(systemPath, systemConfig)
  if not saveOk then
    return false, saveErr
  end
  saveOk, saveErr = SaveJson(suitPath, suitConfig)
  if not saveOk then
    return false, saveErr
  end
  local runCmd = string.format("EditorPythonRun Automation.AutoTest UseConfigMode=0 AutoName=UIAutoTest_%s/UIAutoTest_Suit_%s ServerName=\231\167\129\230\156\141-XX", systemName, systemName)
  local msg = string.format("\229\175\188\229\135\186\229\174\140\230\136\144 JumpId=%s actions=%d (click=%d editable=%d) \226\134\146 Saved/%s \228\184\142 Saved/%s\n\232\191\144\232\161\140\229\145\189\228\187\164: %s", tostring(jumpId), #actions, clickCount, editableCount, systemPath, suitPath, runCmd)
  LogInfo("%s", msg)
  return true, msg
end

function M.Cancel()
  if not STATE.bRecording then
    return false, "\229\189\147\229\137\141\230\156\170\229\156\168\229\189\149\229\136\182"
  end
  local name = STATE.SystemName
  STATE.bRecording = false
  STATE.SystemName = nil
  STATE.JumpId = nil
  STATE.LogByteOffset = 0
  LogInfo("\229\183\178\229\143\150\230\182\136\229\189\149\229\136\182 SystemName=%s", tostring(name))
  return true, "\229\183\178\229\143\150\230\182\136\229\189\149\229\136\182"
end

return M
