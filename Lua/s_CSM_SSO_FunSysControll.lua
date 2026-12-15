local s_CSM_SSO_FunSysControll = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SystemDisableSource = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
local InvalidBindID = -1

function s_CSM_SSO_FunSysControll:OnConstruct()
  self.DisableControllTable = {}
  self.StateCacheTable = {}
  self.DisableReason = "SystemStateObserver"
  self.StateChangeDelegates = {}
  self.WorldStateRuleMap = {}
  self.AppliedWorldStateRuleMap = {}
  self.CurrentWorldState = nil
  self.WorldStateEnterBindID = nil
  self.WorldStateLeaveBindID = nil
  self.FunctionSystemState = {}
end

function s_CSM_SSO_FunSysControll:OnInitialize()
  self.Observer = self.ParentSubModule:GetSubModuleSystem("Observer")
  if not self.Observer then
    _SP.Logger.LogError("s_CSM_SSO_FunSysControll:OnInitialize Observer is nil")
    return
  end
  self:InitConfig()
  self:InitSystemStateListener()
  self:InitWorldStateListener()
end

function s_CSM_SSO_FunSysControll:OnUnInitialize()
  if self.Observer then
    for disable_source, bind_id in pairs(self.StateChangeDelegates) do
      self.Observer:UnRegisterStateChangeDelegate(disable_source, bind_id)
    end
  end
  self.StateChangeDelegates = {}
  local WorldStateSystem = _SP.WorldStateSystem
  if WorldStateSystem then
    if self.WorldStateEnterBindID then
      WorldStateSystem:UnRegisterOnWorldStateEnter(self.WorldStateEnterBindID)
    end
    if self.WorldStateLeaveBindID then
      WorldStateSystem:UnRegisterOnWorldStateLeave(self.WorldStateLeaveBindID)
    end
  end
  self.WorldStateEnterBindID = nil
  self.WorldStateLeaveBindID = nil
  self:ClearWorldStateDisableRules()
  self.CurrentWorldState = nil
end

function s_CSM_SSO_FunSysControll:_NormalizeDisableState(Source, State)
  if type(State) == "boolean" then
    return State
  end
  if nil == State then
    return false
  end
  _SP.Logger.Log("s_CSM_SSO_FunSysControll: source %s state is not boolean: %s", tostring(Source), tostring(State))
  return false
end

function s_CSM_SSO_FunSysControll:InitSystemStateListener()
  local bAnyHit = false
  local bRefreshFalling = false
  for _, disable_infos in pairs(self.DisableControllTable) do
    for _, disable_info in pairs(disable_infos) do
      local disable_sources = disable_info.Reason or {}
      for _, disable_source in ipairs(disable_sources) do
        if not self.StateChangeDelegates[disable_source] then
          self.StateChangeDelegates[disable_source] = self.Observer:RegisterStateChangeDelegate(disable_source, self, self.OnSystemStateChanged)
          local BindID = self.StateChangeDelegates[disable_source]
          if disable_source == SystemDisableSource.Falling and type(BindID) == "number" and BindID >= 0 then
            bRefreshFalling = true
          end
          local State = self:_NormalizeDisableState(disable_source, self.Observer:GetConditionState(disable_source))
          self.StateCacheTable[disable_source] = State
          if State then
            bAnyHit = true
          end
        end
      end
    end
  end
  if bRefreshFalling then
    self.Observer:ForceUpdateMonitor(SystemDisableSource.Falling)
    local State = self:_NormalizeDisableState(SystemDisableSource.Falling, self.Observer:GetConditionState(SystemDisableSource.Falling))
    self.StateCacheTable[SystemDisableSource.Falling] = State
    bAnyHit = bAnyHit or State
  end
  if bAnyHit then
    self:UpdateSystemDisableState()
  end
end

function s_CSM_SSO_FunSysControll:OnSystemStateChanged(new_state, state_type)
  local Normalized = self:_NormalizeDisableState(state_type, new_state)
  if self.StateCacheTable[state_type] ~= Normalized then
    self.StateCacheTable[state_type] = Normalized
    self:UpdateSystemDisableState()
  end
end

function s_CSM_SSO_FunSysControll:InitConfig()
  self.DisableControllTable = {}
  self.WorldStateRuleMap = {}
  local ConfigTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemDisableTable)
  if nil == ConfigTbl then
    _SP.Logger.LogCfgError("C_SystemDisableTable", nil, nil, "s_CSM_SSO_FunSysControll:InitConfig    C_SystemDisableTable not found !")
    return
  end
  for _, v in pairs(ConfigTbl) do
    if not self.DisableControllTable[v.SystemFunctionType] then
      self.DisableControllTable[v.SystemFunctionType] = {}
    end
    local Count = #self.DisableControllTable[v.SystemFunctionType]
    self.DisableControllTable[v.SystemFunctionType][Count + 1] = {
      Toast = v.DisableToast,
      Reason = v.DisableCondition
    }
    if type(v.DisableWorldStates) == "table" then
      for _, WorldStateName in ipairs(v.DisableWorldStates) do
        local WorldState = type(WorldStateName) == "string" and UE.EWorldState[WorldStateName] or nil
        if type(WorldState) ~= "number" then
          _SP.Logger.LogCfgError("C_SystemDisableTable", v.ID, "DisableWorldStates", "s_CSM_SSO_FunSysControll:InitConfig invalid EWorldState name: " .. tostring(WorldStateName))
        else
          self:AddWorldStateRule(WorldState, v)
        end
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_SSO_FunSysControll:InitConfig    InitConfig Success !")
end

function s_CSM_SSO_FunSysControll:AddWorldStateRule(WorldState, Config)
  local StateRules = self.WorldStateRuleMap[WorldState]
  if not StateRules then
    StateRules = {}
    self.WorldStateRuleMap[WorldState] = StateRules
  end
  local ExistingRule = StateRules[Config.SystemFunctionType]
  local NewRule = {
    ID = Config.ID,
    SystemFunctionType = Config.SystemFunctionType,
    ToastID = Config.DisableToast or 0
  }
  if ExistingRule then
    _SP.Logger.LogCfgError("C_SystemDisableTable", Config.ID, "DisableWorldStates", "s_CSM_SSO_FunSysControll:AddWorldStateRule duplicate WorldState and SystemFunctionType")
    if ExistingRule.ID <= NewRule.ID then
      return
    end
  end
  StateRules[Config.SystemFunctionType] = NewRule
end

function s_CSM_SSO_FunSysControll:InitWorldStateListener()
  if not next(self.WorldStateRuleMap) then
    return
  end
  if type(SystemDisableSource.WorldState) ~= "number" then
    _SP.Logger.LogError("s_CSM_SSO_FunSysControll:InitWorldStateListener SystemDisableSource.WorldState is invalid")
    return
  end
  local WorldStateSystem = _SP.WorldStateSystem
  if not WorldStateSystem then
    _SP.Logger.LogError("s_CSM_SSO_FunSysControll:InitWorldStateListener WorldStateSystem is nil")
    return
  end
  self.WorldStateEnterBindID = WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChanged)
  self.WorldStateLeaveBindID = WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnWorldStateChanged)
  if self.WorldStateEnterBindID == InvalidBindID then
    self.WorldStateEnterBindID = nil
  end
  if self.WorldStateLeaveBindID == InvalidBindID then
    self.WorldStateLeaveBindID = nil
  end
  if not self.WorldStateEnterBindID or not self.WorldStateLeaveBindID then
    if self.WorldStateEnterBindID then
      WorldStateSystem:UnRegisterOnWorldStateEnter(self.WorldStateEnterBindID)
    end
    if self.WorldStateLeaveBindID then
      WorldStateSystem:UnRegisterOnWorldStateLeave(self.WorldStateLeaveBindID)
    end
    self.WorldStateEnterBindID = nil
    self.WorldStateLeaveBindID = nil
    _SP.Logger.LogError("s_CSM_SSO_FunSysControll:InitWorldStateListener register WorldState delegate failed")
    return
  end
  self:UpdateWorldStateDisableRules(WorldStateSystem:GetCurrentWorldState())
end

function s_CSM_SSO_FunSysControll:OnWorldStateChanged(FromWorldState, ToWorldState)
  local WorldState = ToWorldState and ToWorldState.EWS or nil
  if type(WorldState) ~= "number" and _SP.WorldStateSystem then
    WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  end
  if type(WorldState) ~= "number" then
    _SP.Logger.LogError("s_CSM_SSO_FunSysControll:OnWorldStateChanged invalid current WorldState")
    return
  end
  self:UpdateWorldStateDisableRules(WorldState, true)
end

function s_CSM_SSO_FunSysControll:UpdateWorldStateDisableRules(WorldState, bLogChange)
  if self.CurrentWorldState == WorldState then
    return
  end
  local NewRules = self.WorldStateRuleMap[WorldState] or {}
  local AffectedFunctionSet = {}
  local DisabledSystemNames = bLogChange and {} or nil
  local RestoredSystemNames = bLogChange and {} or nil
  for SystemFunctionType, OldRule in pairs(self.AppliedWorldStateRuleMap) do
    local NewRule = NewRules[SystemFunctionType]
    if not NewRule then
      _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, SystemDisableSource.WorldState)
      AffectedFunctionSet[SystemFunctionType] = true
      if bLogChange then
        RestoredSystemNames[#RestoredSystemNames + 1] = _SP.SystemFunctionController:GetSystemNameByID(SystemFunctionType)
      end
    elseif OldRule.ID ~= NewRule.ID or OldRule.ToastID ~= NewRule.ToastID then
      _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, SystemDisableSource.WorldState)
      _SP.SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, SystemDisableSource.WorldState, {
        ToastID = NewRule.ToastID
      })
      AffectedFunctionSet[SystemFunctionType] = true
    end
  end
  for SystemFunctionType, NewRule in pairs(NewRules) do
    if not self.AppliedWorldStateRuleMap[SystemFunctionType] then
      _SP.SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, SystemDisableSource.WorldState, {
        ToastID = NewRule.ToastID
      })
      AffectedFunctionSet[SystemFunctionType] = true
      if bLogChange then
        DisabledSystemNames[#DisabledSystemNames + 1] = _SP.SystemFunctionController:GetSystemNameByID(SystemFunctionType)
      end
    end
  end
  self.AppliedWorldStateRuleMap = {}
  for SystemFunctionType, Rule in pairs(NewRules) do
    self.AppliedWorldStateRuleMap[SystemFunctionType] = Rule
  end
  self.CurrentWorldState = WorldState
  for SystemFunctionType in pairs(AffectedFunctionSet) do
    _SP.SystemFunctionController:CheckAndApplyEnableStateChanged(SystemFunctionType)
  end
  if bLogChange and (#DisabledSystemNames > 0 or #RestoredSystemNames > 0) then
    table.sort(DisabledSystemNames)
    table.sort(RestoredSystemNames)
    _SP.Logger.LogWithGFrameNumber("s_CSM_SSO_FunSysControll:OnWorldStateChanged Disabled={%s}, Restored={%s}", table.concat(DisabledSystemNames, ", "), table.concat(RestoredSystemNames, ", "))
  end
end

function s_CSM_SSO_FunSysControll:ClearWorldStateDisableRules()
  if type(SystemDisableSource.WorldState) ~= "number" then
    self.AppliedWorldStateRuleMap = {}
    return
  end
  for SystemFunctionType in pairs(self.AppliedWorldStateRuleMap) do
    _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, SystemDisableSource.WorldState)
    _SP.SystemFunctionController:CheckAndApplyEnableStateChanged(SystemFunctionType)
  end
  self.AppliedWorldStateRuleMap = {}
end

function s_CSM_SSO_FunSysControll:GetDisableToast(SysFuncType)
  local disableInfo = _SP.SystemFunctionController:GetSystemFunctionDisableInfo(SysFuncType)
  if not disableInfo then
    return 0
  end
  for _, disableInfoData in pairs(disableInfo) do
    if disableInfoData.DisableParams then
      local toast = disableInfoData.DisableParams.ToastID
      if toast and 0 ~= toast then
        return toast
      end
    end
  end
  return 0
end

function s_CSM_SSO_FunSysControll:UpdateSystemDisableState()
  for sys_type, disable_infos in pairs(self.DisableControllTable) do
    for _, disable_info in pairs(disable_infos) do
      local toast = disable_info.Toast
      local disable_sources = disable_info.Reason or {}
      for _, disable_source in ipairs(disable_sources) do
        if self.StateCacheTable[disable_source] then
          if not _SP.SystemFunctionController:IsSystemFunctionDisableByReason(sys_type, disable_source) then
            _SP.SystemFunctionController:SetSystemFunctionDisable(sys_type, disable_source, {ToastID = toast})
          end
        elseif _SP.SystemFunctionController:IsSystemFunctionDisableByReason(sys_type, disable_source) then
          _SP.SystemFunctionController:StopSystemFunctionDisable(sys_type, disable_source)
        end
      end
    end
    _SP.SystemFunctionController:CheckAndApplyEnableStateChanged(sys_type)
  end
end

return s_CSM_SSO_FunSysControll
