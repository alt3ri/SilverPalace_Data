local lt_SystemFunctionControllerGroupSwitcherObject = {}

function lt_SystemFunctionControllerGroupSwitcherObject:OnConstruct(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, SwitcherHandle, OverrideConfig)
  self.SystemFunctionGroup = SystemFunctionGroup
  self.SystemFunctionGroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  self.CurrentActiveSystemList = _SP.CopyTable(self.SystemFunctionGroupConfig.EnterSystemTypeList, {})
  self.SwitchToReason = SwitchReason
  self.SwitchFromReason = _SP.SystemFunctionController.Config.SwitchReason.GroupManagement
  self.ActiveReason = SystemReason
  self.ActiveParams = SystemParams
  self.ExtraActiveParams = nil
  self.DeActiveReason = SystemReason
  self.DeActiveParams = SystemParams
  self.JumpInputAction = nil
  self.OverrideConfig = OverrideConfig
  self.CurrentOwnerGroup = nil
  self.AttachedDependentGroups = nil
  self.TrackState = 0
  self.TrackActionID = 0
  self.TrackActiveTimestamp = 0
  self.TrackActiveParams = nil
  self.TrackDeActiveTimestamp = 0
  self.TrackDeActiveParams = nil
  if nil ~= SwitcherHandle then
    SwitcherHandle.Context = _SP.SPUtil.MakeConst(self)
    self.SwitcherHandle = SwitcherHandle
  end
end

function lt_SystemFunctionControllerGroupSwitcherObject:Get(Key, DefaultValue)
  if self.OverrideConfig ~= nil and self.OverrideConfig[Key] ~= nil then
    return self.OverrideConfig[Key]
  elseif nil ~= self.SystemFunctionGroupConfig and nil ~= self.SystemFunctionGroupConfig[Key] then
    return self.SystemFunctionGroupConfig[Key]
  elseif nil ~= DefaultValue then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionControllerGroupSwitcherObject:Get: %s not found in SystemFunctionGroupConfig !", Key)
    return DefaultValue
  else
    return nil
  end
end

function lt_SystemFunctionControllerGroupSwitcherObject:Set(Key, Value)
  if self.OverrideConfig == nil then
    self.OverrideConfig = {}
  end
  self.OverrideConfig[Key] = Value
end

function lt_SystemFunctionControllerGroupSwitcherObject:SetJumpInputAction(InputAction)
  self.JumpInputAction = InputAction
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetJumpInputAction()
  return self.JumpInputAction
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsValid()
  if type(self.SystemFunctionGroupConfig) ~= "table" then
    return false, string.format("SystemFunctionGroupConfig not found by SystemFunctionGroup = %s", tostring(self.SystemFunctionGroup))
  end
  local IsValid, Message = self.SystemFunctionGroupConfig:IsValid()
  if not IsValid then
    return false, string.format("<%s>: %s", self.SystemFunctionGroup, Message)
  end
  if _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitchReason, self.SwitchToReason) == nil then
    return false, string.format("<%s>: Invalid switch to reason = %s", self.SystemFunctionGroup, tostring(self.SwitchToReason))
  end
  if nil == _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitchReason, self.SwitchFromReason) then
    return false, string.format("<%s>: Invalid switch from reason = %s", self.SystemFunctionGroup, tostring(self.SwitchFromReason))
  end
  if "string" ~= type(self.ActiveReason) then
    return false, string.format("<%s>: Invalid active reason = %s", self.SystemFunctionGroup, tostring(self.ActiveReason))
  end
  if "string" ~= type(self.DeActiveReason) then
    return false, string.format("<%s>: Invalid deactive reason = %s", self.SystemFunctionGroup, tostring(self.DeActiveReason))
  end
  if nil == self.SwitcherHandle then
    return false, string.format("<%s>: Switcher handle can't be nil", self.SystemFunctionGroup)
  end
  return true
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsBackground()
  return self.SystemFunctionGroupConfig ~= nil and self.SystemFunctionGroupConfig.Category == _SP.SystemFunctionController.Config.GroupCategory.Background
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsMutex()
  return self.SystemFunctionGroupConfig ~= nil and self.SystemFunctionGroupConfig.Category == _SP.SystemFunctionController.Config.GroupCategory.Mutex
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsDependent()
  return self.SystemFunctionGroupConfig ~= nil and self.SystemFunctionGroupConfig.Category == _SP.SystemFunctionController.Config.GroupCategory.Dependent
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetCurrentOwnerGroup()
  return self.CurrentOwnerGroup
end

function lt_SystemFunctionControllerGroupSwitcherObject:HasDependentGroupConfig()
  local DependentGroups = self:Get("DependentGroups")
  return nil ~= DependentGroups and #DependentGroups > 0
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsDependentGroup(SystemFunctionGroup, Exactly)
  if not self:IsDependent() then
    return false
  end
  local DependentGroups = self:Get("DependentGroups")
  local NoDependentGroup = true
  if nil ~= DependentGroups then
    for _, DependentSystemFunctionGroup in pairs(DependentGroups) do
      if DependentSystemFunctionGroup == SystemFunctionGroup then
        return true
      end
      NoDependentGroup = false
    end
  end
  return not Exactly and NoDependentGroup
end

function lt_SystemFunctionControllerGroupSwitcherObject:BuildDependentGroupConfigMap()
  local DependentGroupMap = {}
  local DependentGroups = self:Get("DependentGroups")
  if nil ~= DependentGroups then
    for _, DependentSystemFunctionGroup in pairs(DependentGroups) do
      DependentGroupMap[DependentSystemFunctionGroup] = true
    end
  end
  return DependentGroupMap
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsFloating()
  return self.SystemFunctionGroupConfig ~= nil and self.SystemFunctionGroupConfig.Category == _SP.SystemFunctionController.Config.GroupCategory.Floating
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsMutexOrBackground()
  return self:IsMutex() or self:IsBackground()
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsSwitchByUserOperation()
  return self.SwitchToReason == _SP.SystemFunctionController.Config.SwitchReason.UserOperation
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsSwitchBySystemLogic()
  return self.SwitchToReason == _SP.SystemFunctionController.Config.SwitchReason.SystemLogic
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsSwitchByGroupManagement()
  return self.SwitchToReason == _SP.SystemFunctionController.Config.SwitchReason.GroupManagement
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsNoQueue()
  return self:IsFloating() or self:IsDependent()
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsCritical()
  return self:Get("IsCritical", false)
end

function lt_SystemFunctionControllerGroupSwitcherObject:Irreversible()
  return self:Get("Irreversible", false)
end

function lt_SystemFunctionControllerGroupSwitcherObject:PlayFade()
  return self:Get("PlayFade", false)
end

function lt_SystemFunctionControllerGroupSwitcherObject:TransitionStyleID()
  return self:Get("TransitionStyleID", 1)
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsNeedBlur()
  return self:Get("IsNeedBlur", false)
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsExclusive()
  return self:Get("IsExclusive", false)
end

function lt_SystemFunctionControllerGroupSwitcherObject:CloseOnDisconnect()
  return self:Get("CloseOnDisconnect", false)
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetSwitchSource()
  return self:Get("SwitchSource") or _SP.SystemFunctionController.Config.SwitchSource.SwitchContext
end

function lt_SystemFunctionControllerGroupSwitcherObject:CanSwitchDuringWorldState(WorldState)
  local SystemFunctionGroupConfig = self.SystemFunctionGroupConfig
  if SystemFunctionGroupConfig.TargetWorldState == WorldState then
    return true
  end
  if SystemFunctionGroupConfig.RequireWorldStates ~= nil then
    for _, RequireWorldState in pairs(SystemFunctionGroupConfig.RequireWorldStates) do
      if RequireWorldState == WorldState then
        return true
      end
    end
    return false
  end
  if nil ~= SystemFunctionGroupConfig.RejectWorldStates then
    for _, RejectWorldState in pairs(SystemFunctionGroupConfig.RejectWorldStates) do
      if RejectWorldState == WorldState then
        return false
      end
    end
  end
  return true
end

function lt_SystemFunctionControllerGroupSwitcherObject:HasSystem(SystemFunctionType)
  for _, ExistingSystemFunctionType in pairs(self.SystemFunctionGroupConfig.SystemTypeList) do
    if ExistingSystemFunctionType == SystemFunctionType then
      return true
    end
  end
  return false
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetSystemFunctionType(SubModuleName)
  local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig
  if nil == SystemFunctionConfig then
    return nil
  end
  for _, SystemFunctionType in pairs(self.SystemFunctionGroupConfig.SystemTypeList) do
    local Config = SystemFunctionConfig[SystemFunctionType]
    if nil ~= Config and Config.SubModuleName == SubModuleName then
      return SystemFunctionType
    end
  end
  return nil
end

function lt_SystemFunctionControllerGroupSwitcherObject:HasSubModule(SubModuleName)
  local SystemFunctionType = self:GetSystemFunctionType(SubModuleName)
  return nil ~= SystemFunctionType, SystemFunctionType
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsCurrentActiveSystem(SystemFunctionType)
  for _, CurrentActiveSystemFunctionType in pairs(self.CurrentActiveSystemList) do
    if CurrentActiveSystemFunctionType == SystemFunctionType then
      return true
    end
  end
  return false
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsCurrentActiveSubModule(SubModuleName)
  local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig
  if nil == SystemFunctionConfig then
    return false
  end
  for _, CurrentActiveSystemFunctionType in pairs(self.CurrentActiveSystemList) do
    local Config = SystemFunctionConfig[CurrentActiveSystemFunctionType]
    if nil ~= Config and Config.SubModuleName == SubModuleName then
      return true
    end
  end
  return false
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetSubModuleLoadSource()
  return string.format("SystemGroup(%s)", self.SystemFunctionGroup)
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetExtraActiveParams()
  return self.ExtraActiveParams
end

function lt_SystemFunctionControllerGroupSwitcherObject:HasExtraActiveParams()
  return self.ExtraActiveParams ~= nil
end

function lt_SystemFunctionControllerGroupSwitcherObject:EnqueueExtraActiveParams(ActiveReason, ActiveParams)
  if type(ActiveReason) ~= "string" then
    return
  end
  if self.ExtraActiveParams == nil then
    self.ExtraActiveParams = {}
  end
  self.ExtraActiveParams[#self.ExtraActiveParams + 1] = {ActiveReason = ActiveReason, ActiveParams = ActiveParams}
end

function lt_SystemFunctionControllerGroupSwitcherObject:DequeueExtraActiveParams()
  local ExtraActiveParams
  if self.ExtraActiveParams ~= nil then
    ExtraActiveParams = table.remove(self.ExtraActiveParams, 1)
    if #self.ExtraActiveParams < 1 then
      self.ExtraActiveParams = nil
    end
  end
  return ExtraActiveParams
end

function lt_SystemFunctionControllerGroupSwitcherObject:ClearExtraActiveParams()
  self.ExtraActiveParams = nil
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetAttachedDependentGroups()
  return self.AttachedDependentGroups
end

function lt_SystemFunctionControllerGroupSwitcherObject:HasAttachedDependentGroup(DependentContext)
  return nil ~= DependentContext and nil ~= self.AttachedDependentGroups and self.AttachedDependentGroups[DependentContext.SystemFunctionGroup] == DependentContext
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetAttachedDependentGroup(SystemFunctionGroup)
  return self.AttachedDependentGroups ~= nil and self.AttachedDependentGroups[SystemFunctionGroup] or nil
end

function lt_SystemFunctionControllerGroupSwitcherObject:AttachDependentGroup(DependentContext)
  if nil == DependentContext or not DependentContext:IsValid() then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionControllerGroupSwitcherObject:AttachDependentGroup: Invalid parameter DependentContext !")
    return false
  end
  if not DependentContext:IsDependent() then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionControllerGroupSwitcherObject:AttachDependentGroup: %s isn't dependent group !", DependentContext.SystemFunctionGroup)
    return false
  end
  if not self:IsMutexOrBackground() then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionControllerGroupSwitcherObject:AttachDependentGroup: Attempt to attach dependent group %s to %s, a %s group !", DependentContext.SystemFunctionGroup, self.SystemFunctionGroup, self:IsFloating() and "floating" or "dependent")
    return false
  end
  if nil == self.AttachedDependentGroups then
    self.AttachedDependentGroups = {}
  end
  self.AttachedDependentGroups[DependentContext.SystemFunctionGroup] = DependentContext
  return true
end

function lt_SystemFunctionControllerGroupSwitcherObject:DetachDependentGroup(SystemFunctionGroup)
  if self.AttachedDependentGroups == nil then
    return
  end
  self.AttachedDependentGroups[SystemFunctionGroup] = nil
  if nil == next(self.AttachedDependentGroups) then
    self.AttachedDependentGroups = nil
  end
end

function lt_SystemFunctionControllerGroupSwitcherObject:DetachAllDependentGroup()
  self.AttachedDependentGroups = nil
end

function lt_SystemFunctionControllerGroupSwitcherObject:IsForceNotToWaitDeActiveFinish()
  return self:Get("ForceNotToWaitDeActiveFinish", false)
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetPauseGameReason()
  local ReasonName = self:Get("PauseGameReason", nil)
  return nil ~= ReasonName and _SP.CommonDefine.PauseGameReason[ReasonName] or nil
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetPauseType()
  local PauseType = self:Get("PauseType", nil)
  if nil == PauseType then
    return nil
  end
  local PauseTypeEnum = UE.ESPGameSystemPauseType[PauseType]
  if nil == PauseTypeEnum or PauseTypeEnum <= UE.ESPGameSystemPauseType.None or PauseTypeEnum >= UE.ESPGameSystemPauseType.MAX then
    return nil
  end
  return PauseTypeEnum
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetSystemParams(SystemFunctionType, OutSystemParams)
  if type(OutSystemParams) ~= "table" then
    OutSystemParams = {}
  end
  OutSystemParams.ActiveParams = {
    [self.ActiveReason] = self.ActiveParams
  }
  OutSystemParams.DeActiveParams = {
    [self.DeActiveReason] = self.DeActiveParams
  }
  OutSystemParams.SwitcherHandle = self.SwitcherHandle
  OutSystemParams.SwitcherParams = self.SwitcherHandle.SwitcherParams[SystemFunctionType]
  local ObserverHandle = _SP.SystemFunctionController:FindSystemObserverHandle(SystemFunctionType)
  if nil ~= ObserverHandle then
    OutSystemParams.ObserverParams = ObserverHandle:GetAllObserverParams()
  end
  return OutSystemParams
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetSystemParamsBySubModuleName(SubModuleName, OutSystemParams)
  local SystemFunctionType = self:GetSystemFunctionType(SubModuleName)
  return nil ~= SystemFunctionType and self:GetSystemParams(SystemFunctionType, OutSystemParams) or nil
end

function lt_SystemFunctionControllerGroupSwitcherObject:PreTrackActive()
  if 0 ~= self.TrackState then
    return
  end
  local _, now = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == now then
    _SP.Logger.LogWarn("lt_SystemFunctionControllerGroupSwitcherObject:OnTrackActive: _SP.GameTimeClockSystem:GetGameServerTimeInSeconds returns nil !")
    return
  end
  self.TrackDeActiveTimestamp = 0
  self.TrackActiveTimestamp = math.floor(now * 1000)
  self.TrackActionID = self.TrackActiveTimestamp
  self.TrackState = 1
end

function lt_SystemFunctionControllerGroupSwitcherObject:PostTrackActive()
  if 1 ~= self.TrackState then
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self.TrackActionID
  event_data.system_name = self.SystemFunctionGroup
  if self:IsDependent() then
    event_data.source = self.CurrentOwnerGroup ~= nil and self.CurrentOwnerGroup.SystemFunctionGroup or "None"
  else
    event_data.source = _SP.SystemFunctionController:GetAnotherSwitchingGroup(self.SystemFunctionGroup) or "None"
  end
  event_data.red_dot = 0
  for _, system_type in pairs(self.SystemFunctionGroupConfig.SystemTypeList) do
    if _SP.UIManager.UIRedDotManager:IsAnyRedDotActiveBySystemFunctionType(system_type) then
      event_data.red_dot = 1
      break
    end
  end
  if nil ~= self.TrackActiveParams then
    for key, value in pairs(self.TrackActiveParams) do
      if nil == event_data[key] then
        event_data[key] = value
      end
    end
    self.TrackActiveParams = nil
  end
  local outer_track_active_params = self:Get("TrackActiveParams")
  if nil ~= outer_track_active_params then
    for key, value in pairs(outer_track_active_params) do
      if nil == event_data[key] then
        event_data[key] = value
      end
    end
    self:Set("TrackActiveParams", nil)
  end
  local module = _SP.SystemFunctionController:GetModule()
  if nil ~= module and module:IsVerboseLog() then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] Track(EventID: %s, Category: %s, SubCategory: %s): %s", _SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.System, _SP.TrackSystem.Config.SubCategoryType.SystemEnter, _SP.TableToString(event_data, 1))
  end
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.System, _SP.TrackSystem.Config.SubCategoryType.SystemEnter, event_data)
  self.TrackState = 2
end

function lt_SystemFunctionControllerGroupSwitcherObject:OnTrackDeActive()
  if 2 ~= self.TrackState then
    return
  end
  local _, now = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == now then
    _SP.Logger.LogWarn("lt_SystemFunctionControllerGroupSwitcherObject:OnTrackActive: _SP.GameTimeClockSystem:GetGameServerTimeInSeconds returns nil !")
    return
  end
  self.TrackDeActiveTimestamp = math.floor(now * 1000)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self.TrackActionID
  event_data.system_name = self.SystemFunctionGroup
  event_data.play_time = self.TrackDeActiveTimestamp - self.TrackActiveTimestamp
  if nil ~= self.TrackDeActiveParams then
    for key, value in pairs(self.TrackDeActiveParams) do
      if nil == event_data[key] then
        event_data[key] = value
      end
    end
    self.TrackDeActiveParams = nil
  end
  local outer_track_deactive_params = self:Get("TrackDeActiveParams")
  if nil ~= outer_track_deactive_params then
    for key, value in pairs(outer_track_deactive_params) do
      if nil == event_data[key] then
        event_data[key] = value
      end
    end
    self:Set("TrackDeActiveParams", nil)
  end
  local module = _SP.SystemFunctionController:GetModule()
  if nil ~= module and module:IsVerboseLog() then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] Track(EventID: %s, Category: %s, SubCategory: %s): %s", _SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.System, _SP.TrackSystem.Config.SubCategoryType.SystemLeave, _SP.TableToString(event_data, 1))
  end
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.System, _SP.TrackSystem.Config.SubCategoryType.SystemLeave, event_data)
  self.TrackState = 0
  self.TrackActionID = 0
  self.TrackActiveTimestamp = 0
end

function lt_SystemFunctionControllerGroupSwitcherObject:GetTrackActionID()
  return self.TrackActionID
end

function lt_SystemFunctionControllerGroupSwitcherObject:SetTrackActiveParams(track_active_params)
  if nil ~= track_active_params and type(track_active_params) ~= "table" then
    _SP.Logger.LogError("lt_SystemFunctionControllerGroupSwitcherObject:SetTrackActiveParams: track_active_params = %s, should be table !", tostring(track_active_params))
    return
  end
  self.TrackActiveParams = track_active_params
end

function lt_SystemFunctionControllerGroupSwitcherObject:AppendTrackActiveParams(key, value)
  if self.TrackActiveParams == nil then
    self.TrackActiveParams = {}
  end
  self.TrackActiveParams[key] = value
end

function lt_SystemFunctionControllerGroupSwitcherObject:SetTrackDeActiveParams(track_deactive_params)
  if nil ~= track_deactive_params and type(track_deactive_params) ~= "table" then
    _SP.Logger.LogError("lt_SystemFunctionControllerGroupSwitcherObject:SetTrackDeActiveParams: track_deactive_params = %s, should be table !", tostring(track_deactive_params))
    return
  end
  self.TrackDeActiveParams = track_deactive_params
end

function lt_SystemFunctionControllerGroupSwitcherObject:AppendTrackDeActiveParams(key, value)
  if self.TrackDeActiveParams == nil then
    self.TrackDeActiveParams = {}
  end
  self.TrackDeActiveParams[key] = value
end

function lt_SystemFunctionControllerGroupSwitcherObject:ToString(Indent, Verbose)
  if type(Indent) ~= "number" then
    Indent = 0
  end
  local IndentSectionList = {}
  for _ = 1, Indent do
    IndentSectionList[#IndentSectionList + 1] = "\t"
  end
  local IndentStr = table.concat(IndentSectionList)
  if not self:IsValid() then
    return IndentStr .. "Invalid system function group switch context"
  end
  local SectionList = {}
  SectionList[#SectionList + 1] = string.format("%s%s {", IndentStr, self.SystemFunctionGroup)
  SectionList[#SectionList + 1] = string.format("%s", self.SystemFunctionGroupConfig:ToString(Indent + 1))
  SectionList[#SectionList + 1] = string.format("SwitchToReason: %s", tostring(_SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitchReason, self.SwitchToReason)))
  SectionList[#SectionList + 1] = string.format("SwitchFromReason: %s", tostring(_SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitchReason, self.SwitchFromReason)))
  SectionList[#SectionList + 1] = string.format("ActiveReason: %s", self.ActiveReason)
  if Verbose and self.ActiveParams ~= nil then
    SectionList[#SectionList + 1] = string.format("ActiveParams: %s", "table" == type(self.ActiveParams) and _SP.TableToString(self.ActiveParams, 2) or tostring(self.ActiveParams))
  end
  if Verbose and "table" == type(self.ExtraActiveParams) and #self.ExtraActiveParams > 0 then
    SectionList[#SectionList + 1] = "ExtraActiveParams: {"
    for _, Info in ipairs(self.ExtraActiveParams) do
      SectionList[#SectionList + 1] = "\t{"
      SectionList[#SectionList + 1] = string.format("\t\tReason: %s", Info.ActiveReason)
      SectionList[#SectionList + 1] = string.format("\t\tParams: %s", _SP.TableToString(Info.ActiveParams, 2))
      SectionList[#SectionList + 1] = "\t}"
    end
    SectionList[#SectionList + 1] = "}"
  end
  SectionList[#SectionList + 1] = string.format("DeActiveReason: %s", self.DeActiveReason)
  if Verbose and "table" == type(self.DeActiveParams) then
    SectionList[#SectionList + 1] = string.format("DeActiveParams: %s", _SP.TableToString(self.DeActiveParams, 2))
  end
  SectionList[#SectionList + 1] = string.format("IsCritical: %q", self:IsCritical())
  if Verbose then
    local DependentGroups = self:Get("DependentGroups")
    if nil ~= DependentGroups and #DependentGroups > 0 then
      SectionList[#SectionList + 1] = string.format("Dependent: { %s }", table.concat(DependentGroups, ", "))
    end
  end
  if Verbose and nil ~= self.AttachedDependentGroups then
    SectionList[#SectionList + 1] = "AttachedDependentGroups: {"
    for _, AttachedDependentGroup in pairs(self.AttachedDependentGroups) do
      SectionList[#SectionList + 1] = AttachedDependentGroup:ToString(Indent + 1, Verbose)
    end
    SectionList[#SectionList + 1] = "}"
  end
  return table.concat(SectionList, "\r\n\t" .. IndentStr) .. "\r\n" .. IndentStr .. "}"
end

return lt_SystemFunctionControllerGroupSwitcherObject
