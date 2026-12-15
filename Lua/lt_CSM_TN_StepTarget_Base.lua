local lt_CSM_TN_StepTarget_Base = {}

function lt_CSM_TN_StepTarget_Base:OnConstruct(ParentSystem, EGameTaskType, StepID, StepTargetUIConfig, TaskID, ...)
  self.ParentSystem = ParentSystem
  self.ParentSubModule = ParentSystem.ParentSubModule
  self.TaskType = EGameTaskType
  self.StepID = StepID
  self.TaskID = TaskID
  self.StepTargetUIConfig = StepTargetUIConfig
  self.StepTargetType = StepTargetUIConfig and StepTargetUIConfig.StepTargetType or _SP.DataManager.DataEnumTypeConfig.EStepTargetType.Default
  self.StyleID = StepTargetUIConfig and StepTargetUIConfig.ID or 0
  self.TargetInfoList = {}
  self.ActionIDToTargetIndexMap = {}
  self:BuildTargetInfoList()
  self:OnConstruct_CallFromBase(StepTargetUIConfig, ...)
end

function lt_CSM_TN_StepTarget_Base:OnDestruct()
  self:OnDestruct_CallFromBase()
end

function lt_CSM_TN_StepTarget_Base:GetOrderedStepActionIDList()
  if not self.StepID or 0 == self.StepID then
    return {}
  end
  local StepConfig = self.ParentSystem:GetStepConfig(self.TaskType, self.StepID)
  if not StepConfig or not StepConfig.actions then
    return {}
  end
  local OrderedActionIDList = {}
  for _, ActionID in ipairs(StepConfig.actions) do
    OrderedActionIDList[#OrderedActionIDList + 1] = ActionID
  end
  if 0 == #OrderedActionIDList then
    for _, ActionID in pairs(StepConfig.actions) do
      OrderedActionIDList[#OrderedActionIDList + 1] = ActionID
    end
  end
  return OrderedActionIDList
end

function lt_CSM_TN_StepTarget_Base:BuildActionDerivedTargetInfoList()
  local DescToGroupIndexMap = {}
  local GroupList = {}
  for _, ActionID in ipairs(self:GetOrderedStepActionIDList()) do
    if self.ParentSystem:IsActionShouldDisplay(self.TaskType, ActionID) then
      local RawUIConfig = self.ParentSystem:GetActionUIConfig(self.TaskType, ActionID)
      local MergeKey = RawUIConfig and RawUIConfig.action_description
      if nil ~= MergeKey then
        local GroupIndex = DescToGroupIndexMap[MergeKey]
        if not GroupIndex then
          GroupIndex = #GroupList + 1
          DescToGroupIndexMap[MergeKey] = GroupIndex
          GroupList[GroupIndex] = {
            ActionIDList = {}
          }
        end
        local Group = GroupList[GroupIndex]
        Group.ActionIDList[#Group.ActionIDList + 1] = ActionID
      end
    end
  end
  for _, Group in ipairs(GroupList) do
    local FirstActionID = Group.ActionIDList[1]
    local DesiredUIConfig, DisplayActionID = self.ParentSystem:GetDesiredActionUIConfig(self.TaskType, FirstActionID)
    DesiredUIConfig = DesiredUIConfig or self.ParentSystem:GetActionUIConfig(self.TaskType, FirstActionID)
    if DesiredUIConfig then
      Group.DisplayActionID = DisplayActionID or FirstActionID
      Group.TransID = DesiredUIConfig.action_description
      Group.bShowDistance = not DesiredUIConfig.bHideDistance
    else
      Group.DisplayActionID = FirstActionID
    end
    Group.CommonDisplayActionID = Group.DisplayActionID
    for ActionIndex = 2, #Group.ActionIDList do
      local OtherActionID = Group.ActionIDList[ActionIndex]
      local _, OtherDisplayActionID = self.ParentSystem:GetDesiredActionUIConfig(self.TaskType, OtherActionID)
      OtherDisplayActionID = OtherDisplayActionID or OtherActionID
      if OtherDisplayActionID ~= Group.DisplayActionID then
        Group.CommonDisplayActionID = nil
        break
      end
    end
  end
  local TargetInfoList = {}
  local DisplayActionIDToTargetIndexMap = {}
  for _, Group in ipairs(GroupList) do
    local CommonDisplayActionID = Group.CommonDisplayActionID
    local TargetIndex = CommonDisplayActionID and DisplayActionIDToTargetIndexMap[CommonDisplayActionID]
    if not TargetIndex then
      TargetIndex = #TargetInfoList + 1
      TargetInfoList[TargetIndex] = {
        TransID = Group.TransID,
        ActionIDList = {},
        TargetIndex = TargetIndex,
        CurProgress = 0,
        MaxProgress = 0,
        bIsFinished = false,
        bHideProgress = false,
        DisplayActionID = Group.DisplayActionID,
        DataActionID = Group.ActionIDList[1],
        bShowDistance = Group.bShowDistance
      }
      if CommonDisplayActionID then
        DisplayActionIDToTargetIndexMap[CommonDisplayActionID] = TargetIndex
      end
    end
    local TargetInfo = TargetInfoList[TargetIndex]
    for _, ActionID in ipairs(Group.ActionIDList) do
      TargetInfo.ActionIDList[#TargetInfo.ActionIDList + 1] = ActionID
      TargetInfo.MaxProgress = TargetInfo.MaxProgress + 1
      if self:IsActionFinished(ActionID) then
        TargetInfo.CurProgress = TargetInfo.CurProgress + 1
      end
    end
  end
  for _, TargetInfo in ipairs(TargetInfoList) do
    TargetInfo.bIsFinished = TargetInfo.CurProgress >= TargetInfo.MaxProgress
    TargetInfo.bHideProgress = self:ShouldHideProgressOutsideArea(TargetInfo)
  end
  return TargetInfoList
end

function lt_CSM_TN_StepTarget_Base:BuildTargetInfoList()
  self:ReplaceActionDerivedTargetInfoList(self:BuildActionDerivedTargetInfoList())
end

function lt_CSM_TN_StepTarget_Base:CollectImplementTargetInfoList()
  local ImplementTargetInfoList = {}
  for _, TargetInfo in ipairs(self.TargetInfoList) do
    if TargetInfo.bFromImplement then
      ImplementTargetInfoList[#ImplementTargetInfoList + 1] = TargetInfo
    end
  end
  return ImplementTargetInfoList
end

function lt_CSM_TN_StepTarget_Base:ReplaceActionDerivedTargetInfoList(ActionTargetInfoList)
  local ImplementTargetInfoList = self:CollectImplementTargetInfoList()
  for Index = #self.TargetInfoList, 1, -1 do
    self.TargetInfoList[Index] = nil
  end
  self.ActionIDToTargetIndexMap = {}
  for _, TargetInfo in ipairs(ActionTargetInfoList or {}) do
    TargetInfo.TargetIndex = #self.TargetInfoList + 1
    self.TargetInfoList[TargetInfo.TargetIndex] = TargetInfo
    for _, ActionID in ipairs(TargetInfo.ActionIDList or {}) do
      self.ActionIDToTargetIndexMap[ActionID] = TargetInfo.TargetIndex
    end
  end
  for _, TargetInfo in ipairs(ImplementTargetInfoList) do
    TargetInfo.TargetIndex = #self.TargetInfoList + 1
    self.TargetInfoList[TargetInfo.TargetIndex] = TargetInfo
  end
end

function lt_CSM_TN_StepTarget_Base:RebuildTargetInfoList()
  local NewActionTargetInfoList = self:BuildActionDerivedTargetInfoList()
  if self:IsActionDerivedTargetInfoListEqual(NewActionTargetInfoList) then
    return false
  end
  self:ReplaceActionDerivedTargetInfoList(NewActionTargetInfoList)
  self:OnTargetInfoListRebuilt_CallFromBase()
  self.ParentSystem:OnTargetInfoReBuild(self.TaskType, self.StepID)
  return true
end

function lt_CSM_TN_StepTarget_Base:IsActionDerivedTargetInfoListEqual(NewActionTargetInfoList)
  local CurActionTargetInfoList = {}
  for _, TargetInfo in ipairs(self.TargetInfoList) do
    if not TargetInfo.bFromImplement then
      CurActionTargetInfoList[#CurActionTargetInfoList + 1] = TargetInfo
    end
  end
  if #CurActionTargetInfoList ~= #NewActionTargetInfoList then
    return false
  end
  for Index, CurTargetInfo in ipairs(CurActionTargetInfoList) do
    if not self:IsSameTargetInfo(CurTargetInfo, NewActionTargetInfoList[Index]) then
      return false
    end
  end
  return true
end

function lt_CSM_TN_StepTarget_Base:IsSameTargetInfo(CurTargetInfo, NewTargetInfo)
  if not CurTargetInfo or not NewTargetInfo then
    return false
  end
  if CurTargetInfo.TransID ~= NewTargetInfo.TransID or CurTargetInfo.DisplayActionID ~= NewTargetInfo.DisplayActionID or CurTargetInfo.bShowDistance ~= NewTargetInfo.bShowDistance or CurTargetInfo.bHideProgress ~= NewTargetInfo.bHideProgress or CurTargetInfo.CurProgress ~= NewTargetInfo.CurProgress or CurTargetInfo.MaxProgress ~= NewTargetInfo.MaxProgress or CurTargetInfo.bIsFinished ~= NewTargetInfo.bIsFinished then
    return false
  end
  local CurActionIDList = CurTargetInfo.ActionIDList or {}
  local NewActionIDList = NewTargetInfo.ActionIDList or {}
  if #CurActionIDList ~= #NewActionIDList then
    return false
  end
  for Index, ActionID in ipairs(CurActionIDList) do
    if NewActionIDList[Index] ~= ActionID then
      return false
    end
  end
  return true
end

function lt_CSM_TN_StepTarget_Base:IsActionFinished(ActionID)
  return self.ParentSystem:IsActionFinished(self.TaskType, ActionID)
end

function lt_CSM_TN_StepTarget_Base:OnActionFinished(ActionID)
  if not ActionID then
    return
  end
  local TargetIndex = self.ActionIDToTargetIndexMap[ActionID]
  if not TargetIndex then
    return
  end
  local TargetInfo = self.TargetInfoList[TargetIndex]
  if not TargetInfo or TargetInfo.bIsFinished then
    return
  end
  local CurProgress = 0
  for _, InActionID in ipairs(TargetInfo.ActionIDList) do
    if self:IsActionFinished(InActionID) then
      CurProgress = CurProgress + 1
    end
  end
  if CurProgress == TargetInfo.CurProgress then
    return
  end
  self:SetTargetProgress(TargetIndex, CurProgress)
end

function lt_CSM_TN_StepTarget_Base:OnValidAreaStateChanged(InstanceID)
  if not self:IsStepAffectedByValidArea(InstanceID) then
    return
  end
  self:RebuildTargetInfoList()
end

function lt_CSM_TN_StepTarget_Base:IsStepAffectedByValidArea(InstanceID)
  if not InstanceID then
    return false
  end
  for ActionID in pairs(self.ActionIDToTargetIndexMap or {}) do
    local ActionUIConfig = self.ParentSystem:GetActionUIConfig(self.TaskType, ActionID)
    if ActionUIConfig and ActionUIConfig.ValidAreaInstanceID == InstanceID and ActionUIConfig.OutAreaUseID then
      return true
    end
  end
  return false
end

function lt_CSM_TN_StepTarget_Base:ShouldHideProgressOutsideArea(TargetInfo)
  if self.TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    return false
  end
  local ActionIDList = TargetInfo and TargetInfo.ActionIDList
  if not ActionIDList or #ActionIDList < 2 then
    return false
  end
  local CommonDisplayActionID
  for _, ActionID in ipairs(ActionIDList) do
    local _, DisplayActionID = self.ParentSystem:GetDesiredActionUIConfig(self.TaskType, ActionID)
    if not DisplayActionID then
      return false
    end
    if nil == CommonDisplayActionID then
      CommonDisplayActionID = DisplayActionID
    elseif CommonDisplayActionID ~= DisplayActionID then
      return false
    end
  end
  return true
end

function lt_CSM_TN_StepTarget_Base:GetTargetInfoList()
  return self.TargetInfoList, self.StepTargetType
end

function lt_CSM_TN_StepTarget_Base:IsTargetFinished(TargetIndex)
  if not self.TargetInfoList[TargetIndex] then
    return false
  end
  return self.TargetInfoList[TargetIndex].bIsFinished
end

function lt_CSM_TN_StepTarget_Base:GetTargetProgress(TargetIndex)
  if not self.TargetInfoList[TargetIndex] then
    return 0, 0
  end
  return self.TargetInfoList[TargetIndex].CurProgress, self.TargetInfoList[TargetIndex].MaxProgress
end

function lt_CSM_TN_StepTarget_Base:GetTargetInfo(TargetIndex)
  if not TargetIndex then
    return nil
  end
  return self.TargetInfoList[TargetIndex]
end

function lt_CSM_TN_StepTarget_Base:GetTargetIndexByTargetInfo(TargetInfo)
  if not TargetInfo then
    return nil
  end
  for Index, Info in ipairs(self.TargetInfoList) do
    if Info == TargetInfo then
      return Index
    end
  end
  return nil
end

function lt_CSM_TN_StepTarget_Base:Reset()
  for _, TargetInfo in ipairs(self.TargetInfoList) do
    if TargetInfo.DataActionID then
      self:OnActionFinished(TargetInfo.DataActionID)
    end
  end
  self:Reset_CallFromBase()
end

function lt_CSM_TN_StepTarget_Base:OnTargetProgressChanged(TargetIndex, CurProgress, MaxProgress)
  if CurProgress < MaxProgress then
    self.ParentSystem:OnProgressChanged(self.TaskType, self.StepID, TargetIndex, CurProgress, MaxProgress)
  end
end

function lt_CSM_TN_StepTarget_Base:OnTargetFinished(TargetIndex, CurProgress, MaxProgress)
  self.ParentSystem:OnTargetFinished(self.TaskType, self.StepID, TargetIndex, CurProgress, MaxProgress)
end

function lt_CSM_TN_StepTarget_Base:GetOtherSubModule(SubModuleName)
  return self.ParentSystem:GetOtherSubModule(SubModuleName)
end

function lt_CSM_TN_StepTarget_Base:GetSubModuleSystem(SubModuleSystemName)
  return self.ParentSubModule:GetSubModuleSystem(SubModuleSystemName)
end

function lt_CSM_TN_StepTarget_Base:AddTargetInfo(TargetInfo)
  if not TargetInfo then
    return 0
  end
  TargetInfo.CurProgress = TargetInfo.CurProgress or 0
  TargetInfo.MaxProgress = TargetInfo.MaxProgress or 1
  if TargetInfo.bIsFinished == nil then
    TargetInfo.bIsFinished = TargetInfo.CurProgress >= TargetInfo.MaxProgress
  end
  TargetInfo.bHideProgress = TargetInfo.bHideProgress or false
  TargetInfo.bFromImplement = true
  self.TargetInfoList[#self.TargetInfoList + 1] = TargetInfo
  return #self.TargetInfoList
end

function lt_CSM_TN_StepTarget_Base:SetTargetProgress(TargetIndex, CurProgress, MaxProgress)
  if not self.TargetInfoList[TargetIndex] then
    return
  end
  MaxProgress = MaxProgress or self.TargetInfoList[TargetIndex].MaxProgress
  if CurProgress == self.TargetInfoList[TargetIndex].CurProgress and MaxProgress == self.TargetInfoList[TargetIndex].MaxProgress then
    return
  end
  self.TargetInfoList[TargetIndex].CurProgress = CurProgress
  self.TargetInfoList[TargetIndex].MaxProgress = MaxProgress
  if self.TargetInfoList[TargetIndex].CurProgress == self.TargetInfoList[TargetIndex].MaxProgress then
    self.TargetInfoList[TargetIndex].bIsFinished = true
    self:OnTargetFinished(TargetIndex, CurProgress, MaxProgress)
  else
    self:OnTargetProgressChanged(TargetIndex, CurProgress, MaxProgress)
  end
end

function lt_CSM_TN_StepTarget_Base:OnConstruct_CallFromBase(...)
end

function lt_CSM_TN_StepTarget_Base:OnDestruct_CallFromBase()
end

function lt_CSM_TN_StepTarget_Base:Reset_CallFromBase()
end

function lt_CSM_TN_StepTarget_Base:OnTargetInfoListRebuilt_CallFromBase()
end

return lt_CSM_TN_StepTarget_Base
