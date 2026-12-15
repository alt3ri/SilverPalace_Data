local s_CSM_SSO_GameFuncControll = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GameFuncEventKey = "s_CSM_SSO_GameFuncControll"

function s_CSM_SSO_GameFuncControll:OnConstruct()
  self.StateCacheTable = {}
  self.StateChangeDelegates = {}
  self.DisableControllTable = {}
  self.FunctionStateCache = {}
  self.OnSystemEnableDisableEvent = _SP.DeclarationUtil.EventDispatcher()
  self.OnSystemEnableDisableEvent:OnInitialize(false, "s_CSM_SSO_GameFuncControll")
  self.ListenerEventCache = {}
  self.DirectGameFunctionDrive = {}
end

function s_CSM_SSO_GameFuncControll:OnInitialize()
  self.Observer = self.ParentSubModule:GetSubModuleSystem("Observer")
  if not self.Observer then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][OnInitialize] Observer is nil")
    return
  end
  self:InitSystemStateListener()
end

function s_CSM_SSO_GameFuncControll:OnUnInitialize()
  if self.Observer then
    for disable_source, bind_id in pairs(self.StateChangeDelegates) do
      self.Observer:UnRegisterStateChangeDelegate(disable_source, bind_id)
    end
  end
  self.DirectGameFunctionDrive = {}
  self.FunctionStateCache = {}
  if self.OnSystemEnableDisableEvent then
    self.OnSystemEnableDisableEvent:OnUnInitialize()
    self.OnSystemEnableDisableEvent = nil
  end
end

function s_CSM_SSO_GameFuncControll:InitSystemStateListener()
  for _, disable_infos in pairs(self.DisableControllTable) do
    for _, disable_info in pairs(disable_infos) do
      local disable_sources = disable_info.Reason
      for _, disable_source in ipairs(disable_sources) do
        if not self.StateChangeDelegates[disable_source] then
          self.StateChangeDelegates[disable_source] = self.Observer:RegisterStateChangeDelegate(disable_source, self, self.OnSystemStateChanged)
          self.StateCacheTable[disable_source] = false
        end
      end
    end
  end
end

function s_CSM_SSO_GameFuncControll:OnSystemStateChanged(new_state, state_type)
  if self.StateCacheTable[state_type] ~= new_state then
    self.StateCacheTable[state_type] = new_state
    self:UpdateSystemDisableState()
  end
end

function s_CSM_SSO_GameFuncControll:_getEventName(game_function_enum)
  if not self.ListenerEventCache[game_function_enum] then
    self.ListenerEventCache[game_function_enum] = GameFuncEventKey .. game_function_enum
  end
  return self.ListenerEventCache[game_function_enum]
end

function s_CSM_SSO_GameFuncControll:RegisterOnFunctionalStateChanged(game_function_enum, luaobject, callback, ...)
  return self.OnSystemEnableDisableEvent:RegisterEvent(self:_getEventName(game_function_enum), luaobject, callback, ...)
end

function s_CSM_SSO_GameFuncControll:UnRegisterOnFunctionalStateChanged(bind_id)
  if self.OnSystemEnableDisableEvent then
    self.OnSystemEnableDisableEvent:UnRegisterEvent(bind_id)
  end
end

function s_CSM_SSO_GameFuncControll:GetEnableState(game_function_enum)
  local StateInfo = self.FunctionStateCache[game_function_enum]
  if not StateInfo then
    return true, 0
  end
  return StateInfo.State, StateInfo.Toast
end

function s_CSM_SSO_GameFuncControll:UpdateSystemDisableState()
  for game_function_enum, disable_infos in pairs(self.DisableControllTable) do
    local system_disabled = false
    local diable_toast
    for _, disable_info in pairs(disable_infos) do
      local toast = disable_info.Toast
      local disable_sources = disable_info.Reason
      for _, disable_source in ipairs(disable_sources) do
        if self.StateCacheTable[disable_source] then
          _SP.Logger.LogWithGFrameNumber("[SystemStateObserver][GameFuncControll][UpdateSystemDisableState] Disable %d", game_function_enum)
          system_disabled = true
          diable_toast = toast
          break
        end
      end
      if system_disabled then
        break
      end
    end
    if not system_disabled then
      _SP.Logger.LogWithGFrameNumber("[SystemStateObserver][GameFuncControll][UpdateSystemDisableState] Enable %d", game_function_enum)
    end
    local listener_events = self.ListenerEventCache[game_function_enum]
    if listener_events then
      local StateInfo = self.FunctionStateCache[game_function_enum]
      if not StateInfo then
        StateInfo = {State = true, Toast = 0}
        self.FunctionStateCache[game_function_enum] = StateInfo
      end
      if system_disabled then
        if StateInfo.State then
          self.OnSystemEnableDisableEvent:DispatchEvent(listener_events, true, diable_toast)
          StateInfo.State = false
          StateInfo.Toast = diable_toast
        end
      elseif not StateInfo.State then
        self.OnSystemEnableDisableEvent:DispatchEvent(listener_events, false)
        StateInfo.State = true
        StateInfo.Toast = 0
      end
    end
  end
end

function s_CSM_SSO_GameFuncControll:UpdateSystemDisableStateDirectly(game_function_enum, bDisable, Reason)
  if type(Reason) ~= "string" or Reason:match("^%s*$") then
    _SP.Logger.LogError([[
[SystemStateObserver][GameFuncControll][UpdateSystemDisableStateDirectly] requires a non-empty Reason, GameFunctionalType=%s, Reason=%s
%s]], tostring(game_function_enum), tostring(Reason), debug.traceback("", 2))
    return
  end
  local normalized_reason = string.lower(Reason)
  local state = self.DirectGameFunctionDrive[game_function_enum]
  if nil == state then
    state = {
      ReasonCountMap = {},
      ReasonNameMap = {},
      bDisabled = false
    }
    self.DirectGameFunctionDrive[game_function_enum] = state
  end
  state.ReasonNameMap = state.ReasonNameMap or {}
  local was_disabled = state.bDisabled
  local previous_reason_count = state.ReasonCountMap[normalized_reason] or 0
  local reason_count = previous_reason_count
  if bDisable then
    reason_count = reason_count + 1
  else
    if 0 == previous_reason_count then
      _SP.Logger.LogFormat([[
[SystemStateObserver][GameFuncControll][UpdateSystemDisableStateDirectly] Unmatched Enable, GameFunctionalType=%s, Reason=%s, ReasonCount=%d
%s]], tostring(game_function_enum), Reason, previous_reason_count, debug.traceback("", 2))
    end
    reason_count = math.max(reason_count - 1, 0)
  end
  if reason_count > 0 then
    state.ReasonCountMap[normalized_reason] = reason_count
    state.ReasonNameMap[normalized_reason] = state.ReasonNameMap[normalized_reason] or Reason
  else
    state.ReasonCountMap[normalized_reason] = nil
    state.ReasonNameMap[normalized_reason] = nil
  end
  local is_disabled = false
  for _, count in pairs(state.ReasonCountMap) do
    if count > 0 then
      is_disabled = true
      break
    end
  end
  if nil == next(state.ReasonCountMap) then
    self.DirectGameFunctionDrive[game_function_enum] = nil
  else
    state.bDisabled = is_disabled
  end
  local StateInfo = self.FunctionStateCache[game_function_enum]
  if not StateInfo then
    StateInfo = {State = true, Toast = 0}
    self.FunctionStateCache[game_function_enum] = StateInfo
  end
  local was_final_disabled = not StateInfo.State
  local is_final_disabled = is_disabled
  StateInfo.State = not is_final_disabled
  StateInfo.Toast = 0
  _SP.Logger.LogWithGFrameNumber("[SystemStateObserver][GameFuncControll][UpdateSystemDisableStateDirectly] %s GameFunctionalType=%s Reason=%s ReasonCount=%d->%d was_direct_disabled=%s direct_disabled=%s was_final_disabled=%s final_disabled=%s", bDisable and "Disable" or "Enable", tostring(game_function_enum), Reason, previous_reason_count, reason_count, tostring(was_disabled), tostring(is_disabled), tostring(was_final_disabled), tostring(is_final_disabled))
  if was_final_disabled ~= is_final_disabled then
    _SP.Logger.LogWithGFrameNumber("[SystemStateObserver][GameFuncControll][UpdateSystemDisableStateDirectly] DispatchEvent GameFunctionalType=%s is_disabled=%s", tostring(game_function_enum), tostring(is_final_disabled))
    if self.OnSystemEnableDisableEvent then
      self.OnSystemEnableDisableEvent:DispatchEvent(self:_getEventName(game_function_enum), is_final_disabled)
    end
  end
end

function s_CSM_SSO_GameFuncControll:LogAllGameFunctionStates()
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local GameFunctionalType = DataEnumTypeConfig and DataEnumTypeConfig.GameFunctionalType
  if type(GameFunctionalType) ~= "table" then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][LogAllGameFunctionStates] GameFunctionalType is unavailable")
    return
  end
  local GameFunctionalTypes = {}
  for Name, Value in pairs(GameFunctionalType) do
    if type(Name) == "string" and type(Value) == "number" then
      GameFunctionalTypes[#GameFunctionalTypes + 1] = {Name = Name, Value = Value}
    end
  end
  table.sort(GameFunctionalTypes, function(Left, Right)
    if Left.Value == Right.Value then
      return Left.Name < Right.Name
    end
    return Left.Value < Right.Value
  end)
  for _, FunctionalTypeInfo in ipairs(GameFunctionalTypes) do
    local State = self.DirectGameFunctionDrive[FunctionalTypeInfo.Value]
    local ReasonCountMap = State and State.ReasonCountMap or {}
    local ReasonKeys = {}
    for NormalizedReason, Count in pairs(ReasonCountMap) do
      if type(Count) == "number" and Count > 0 then
        ReasonKeys[#ReasonKeys + 1] = NormalizedReason
      end
    end
    table.sort(ReasonKeys)
    local ReasonInfoList = {}
    for _, NormalizedReason in ipairs(ReasonKeys) do
      local ReasonNameMap = State and State.ReasonNameMap
      local ReasonName = ReasonNameMap and ReasonNameMap[NormalizedReason] or NormalizedReason
      ReasonInfoList[#ReasonInfoList + 1] = string.format("%s:%d", ReasonName, ReasonCountMap[NormalizedReason])
    end
    local FunctionStateInfo = self.FunctionStateCache[FunctionalTypeInfo.Value]
    local bEnabled = nil == FunctionStateInfo or FunctionStateInfo.State == true
    local ReasonInfoText = 0 == #ReasonInfoList and "None" or table.concat(ReasonInfoList, ",")
    _SP.Logger.LogWithGFrameNumber("[SystemStateObserver][GameFuncControll][LogAllGameFunctionStates] GameFunctionalType=%s(%d) Enabled=%s Reasons=%s", FunctionalTypeInfo.Name, FunctionalTypeInfo.Value, tostring(bEnabled), ReasonInfoText)
  end
end

return s_CSM_SSO_GameFuncControll
