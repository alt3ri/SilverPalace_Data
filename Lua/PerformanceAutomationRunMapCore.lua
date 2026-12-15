local GM4Performance = require("Global/GlobalSystem/AutomationSystem/Strategy/Performance/AutomationsGM4Performance")
local PerformanceAutomationRunMapCore = {}
local PERFORMANCE_PATHS = {
  swarm = "PerformanceConfig/Run_Path_Swarm.txt",
  cafe = "PerformanceConfig/Run_Path_Cafe.txt",
  police = "PerformanceConfig/Run_Path_Police.txt"
}
local CALL_STATE = {
  [0] = {
    "StopTrace",
    "RecordLLMTimeStampEnd",
    "StopProfiler"
  },
  [1] = {
    "StartTrace",
    "RecordLLMTimeStampStart",
    "StartProfiler"
  },
  [4] = {
    "ExecuteMemReport"
  },
  [8] = {
    "StartDumpSPLoad",
    "RecordLLMTimeStampStart"
  },
  [16] = {
    "StopDumpSPLoad",
    "RecordLLMTimeStampEnd"
  },
  [32] = {
    "RecordLLMTimeStampStart"
  },
  [64] = {
    "RecordLLMTimeStampEnd"
  },
  RecordLLMTimeStampEnd = -1,
  RecordLLMTimeStampStart = -1,
  DumpSPLoad = 0,
  StartDumpSPLoad = 0,
  StopDumpSPLoad = 0,
  ExecuteMemReport = 0,
  StartTrace = 1,
  StopTrace = 1,
  StartProfiler = 2,
  StopProfiler = 2
}
local TRACE_MODE = {
  [0] = "llm",
  [1] = "trace",
  [2] = "lua",
  llm = 0,
  trace = 1,
  lua = 2
}

local function ExtractBits(n)
  local bits = {}
  n = tonumber(n) or 0
  if n <= 0 then
    return bits
  end
  local b = 1
  while b <= 256 do
    if math.floor(n / b) % 2 >= 1 then
      bits[#bits + 1] = b
    end
    b = b * 2
  end
  return bits
end

function PerformanceAutomationRunMapCore:Init()
  self.paths = {}
  self.path_idx = 0
  self.trace_mode = 0
end

function PerformanceAutomationRunMapCore:StartRunning(run_modes, trace_mode)
end

function PerformanceAutomationRunMapCore:StopRunning()
end

function PerformanceAutomationRunMapCore:CallbackFunc(call_state, trace_state)
  local n = tonumber(call_state)
  _SP.Logger.LogFormat("RunMapCore:CallbackFunc call_state=%s, trace_state=%s, n=%s", tostring(call_state), tostring(trace_state), tostring(n))
  if nil == n or n < 0 then
    return false
  end
  local target_mode = TRACE_MODE[trace_state]
  _SP.Logger.LogFormat("RunMapCore:CallbackFunc target_mode=%s", tostring(target_mode))
  if 0 == n then
    local func_list = self:GetFuncList(0)
    if not func_list then
      return false
    end
    return self:ExecuteFuncList(func_list, target_mode)
  end
  local executed = false
  local bits = ExtractBits(n)
  _SP.Logger.LogFormat("RunMapCore:CallbackFunc ExtractBits(%d) = {%s}", n, table.concat(bits, ","))
  for _, bit in ipairs(bits) do
    local func_list = self:GetFuncList(bit)
    if func_list then
      _SP.Logger.LogFormat("RunMapCore:CallbackFunc bit=%d, func_list={%s}", bit, table.concat(func_list, ","))
      if self:ExecuteFuncList(func_list, target_mode) then
        executed = true
      end
    else
      _SP.Logger.LogFormat("RunMapCore:CallbackFunc bit=%d, no func_list found", bit)
    end
  end
  return executed
end

function PerformanceAutomationRunMapCore:GetFuncList(call_state)
  local func_list = CALL_STATE[tonumber(call_state)]
  if not func_list then
    return nil
  end
  if type(func_list) == "string" then
    return {func_list}
  end
  if type(func_list) == "table" then
    return func_list
  end
  return nil
end

local function FuncListContains(func_list, target_func_name)
  for _, func_name in ipairs(func_list) do
    if func_name == target_func_name then
      return true
    end
  end
  return false
end

function PerformanceAutomationRunMapCore:ExecuteFuncList(func_list, target_mode)
  local executed = false
  local skipTimestampStartForTrace = target_mode == TRACE_MODE.trace and FuncListContains(func_list, "StartTrace")
  local skipTimestampEndForTrace = target_mode == TRACE_MODE.trace and FuncListContains(func_list, "StopTrace")
  for _, func_name in ipairs(func_list) do
    local match = self:IsFuncMatchMode(func_name, target_mode)
    if skipTimestampStartForTrace and "RecordLLMTimeStampStart" == func_name or skipTimestampEndForTrace and "RecordLLMTimeStampEnd" == func_name then
      match = false
    end
    _SP.Logger.LogFormat("RunMapCore:ExecuteFuncList func_name=%s, target_mode=%s, match=%s", func_name, tostring(target_mode), tostring(match))
    if match and self:CallGMFunction(func_name) then
      executed = true
    end
  end
  return executed
end

function PerformanceAutomationRunMapCore:IsFuncMatchMode(func_name, target_mode)
  local func_mode = CALL_STATE[func_name]
  return -1 == func_mode or func_mode == target_mode
end

function PerformanceAutomationRunMapCore:CallGMFunction(func_name)
  local func = nil ~= GM4Performance and GM4Performance[func_name] or nil
  _SP.Logger.LogFormat("RunMapCore:CallGMFunction func_name=%s, wrapper_exists=%s", tostring(func_name), tostring(type(func) == "function"))
  if type(func) == "function" then
    local ok, result = pcall(func)
    if not ok then
      _SP.Logger.LogError(string.format("RunMapCore:CallGMFunction failed, func_name=%s, error=%s", tostring(func_name), tostring(result)))
      return false
    end
    return true == result
  end
  return false
end

return PerformanceAutomationRunMapCore
