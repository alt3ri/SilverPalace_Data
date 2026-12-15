local s_CSM_GM_InteractingObjectPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_GM_InteractingObjectPanel.SystemNameList = {
  "All",
  "Navigation",
  "Puzzle",
  "FunctionNPC",
  "CollectionObject",
  "SpecialMove",
  "Evidence",
  "MindPalace",
  "Unknown"
}

function s_CSM_GM_InteractingObjectPanel:OnConstruct()
end

function s_CSM_GM_InteractingObjectPanel:OnInitialize()
  self.InteractingInstanceID = -1
  local SystemNameTable = {}
  for i, name in ipairs(self.SystemNameList) do
    table.insert(SystemNameTable, name)
  end
  table.sort(SystemNameTable)
  self.CurrentSystemBlackList = {}
  local ComboboxData2 = {type = "combobox", elements = SystemNameTable}
  local SpawnTable1 = {
    "InteractingObject",
    "SetSystemToBlackList",
    self,
    self.OnInteractingSetSystemToBlackList,
    {ComboboxData2}
  }
  local SpawnTable2 = {
    "InteractingObject",
    "ClearSystemToBlackList",
    self,
    self.OnInteractingClearSystemToBlackList,
    {ComboboxData2}
  }
  local InteractingInstanceIDInputData = {
    type = "input",
    hinttext = "InteractingInstanceID",
    width = 500
  }
  local SpawnTable3 = {
    "InteractingObject",
    "ShowObjectDebugInfo",
    self,
    self.OnShowObjectDebugInfo,
    {InteractingInstanceIDInputData}
  }
  self:UpdateSystemBlackListText()
  self:UpdateObjectDebugInfoText("Input InteractingInstanceID")
end

function s_CSM_GM_InteractingObjectPanel:OnUnInitialize()
  self.InteractingInstanceID = -1
end

function s_CSM_GM_InteractingObjectPanel:OnClear()
  self.CurrentSystemBlackList = {}
end

function s_CSM_GM_InteractingObjectPanel:OnCoreTick(DeltaTime)
  if self.InteractingInstanceID < 0 then
    return
  end
  local DebugInfo = self:GetObjectDebugInfo(self.InteractingInstanceID)
  self:UpdateObjectDebugInfoText(DebugInfo)
end

function s_CSM_GM_InteractingObjectPanel:OnInteractingSetSystemToBlackList(element)
  if "All" == element then
    for i, name in ipairs(self.SystemNameList) do
      if 0 ~= i then
        self.CurrentSystemBlackList[name] = 1
      end
    end
  else
    self.CurrentSystemBlackList[element] = 1
  end
  self:UpdateSystemBlackListText()
  self:UpdateSystemBlackListToSystem()
end

function s_CSM_GM_InteractingObjectPanel:OnInteractingClearSystemToBlackList(element)
  if "All" == element then
    self.CurrentSystemBlackList = {}
  else
    self.CurrentSystemBlackList[element] = nil
  end
  self:UpdateSystemBlackListText()
  self:UpdateSystemBlackListToSystem()
end

function s_CSM_GM_InteractingObjectPanel:UpdateSystemBlackListText()
  local Values = {}
  for SystenName, v in pairs(self.CurrentSystemBlackList) do
    table.insert(Values, SystenName)
  end
  table.sort(Values)
  local BlackSystemListStr = table.concat(Values, "\n")
end

function s_CSM_GM_InteractingObjectPanel:OnShowObjectDebugInfo(InteractingInstanceIDStr)
  local InteractingInstanceID = tonumber(InteractingInstanceIDStr) or -1
  local DebugInfo = self:GetObjectDebugInfo(InteractingInstanceID)
  self:UpdateObjectDebugInfoText(DebugInfo)
end

function s_CSM_GM_InteractingObjectPanel:GetObjectDebugInfo(InteractingInstanceID)
  if InteractingInstanceID < 0 then
    self.InteractingInstanceID = -1
    return "Invalid InteractingInstanceID"
  end
  local InteractingObjectSubModule = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule
  if nil == InteractingObjectSubModule then
    self.InteractingInstanceID = -1
    return "InteractingObjectSubModule is nil"
  end
  local StateFlowSystem = InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
  if nil == StateFlowSystem then
    self.InteractingInstanceID = -1
    return "StateFlowSystem is nil"
  end
  local StateFlowItem = StateFlowSystem:GetStateFlowItem(InteractingInstanceID)
  if nil == StateFlowItem then
    self.InteractingInstanceID = -1
    return string.format("InteractingInstanceID:%s not found", tostring(InteractingInstanceID))
  end
  self.InteractingInstanceID = InteractingInstanceID
  local IsHidden = "Unknown"
  if nil ~= StateFlowItem.InteractingObjectActor then
    if type(StateFlowItem.InteractingObjectActor.IsHidden) == "function" then
      IsHidden = tostring(StateFlowItem.InteractingObjectActor:IsHidden())
    elseif nil ~= StateFlowItem.InteractingObjectActor.bHidden then
      IsHidden = tostring(StateFlowItem.InteractingObjectActor.bHidden)
    elseif nil ~= StateFlowItem.InteractingObjectActor.bHiddenInGame then
      IsHidden = tostring(StateFlowItem.InteractingObjectActor.bHiddenInGame)
    end
  end
  local Lines = {}
  table.insert(Lines, string.format("SystemName:%s", tostring(StateFlowItem.ModuleName)))
  table.insert(Lines, string.format("InteractingInstanceID:%s", tostring(InteractingInstanceID)))
  table.insert(Lines, string.format("TypeID:%s", tostring(StateFlowItem.InteractingObjectTypeID)))
  table.insert(Lines, string.format("CurrentState:%s", tostring(StateFlowItem:GetInteractingState())))
  table.insert(Lines, string.format("BIsActive:%s", tostring(StateFlowItem.BIsActive)))
  table.insert(Lines, string.format("IsHidden:%s", IsHidden))
  table.insert(Lines, string.format("ConditionTick:%s", self:GetConditionTickDebugText(StateFlowItem)))
  table.insert(Lines, "ConditionList:")
  table.insert(Lines, self:GetConditionListDebugText(StateFlowItem))
  return table.concat(Lines, "\n")
end

function s_CSM_GM_InteractingObjectPanel:GetConditionListDebugText(StateFlowItem)
  local Lines = {}
  local ConditionStateNameMap = self:GetConditionStateNameMap(StateFlowItem)
  if StateFlowItem.CurrentConditionList == nil or nil == next(StateFlowItem.CurrentConditionList) then
    return "  Empty"
  end
  local ConfigIndexList = {}
  for ConfigIndex, _ in pairs(StateFlowItem.CurrentConditionList) do
    table.insert(ConfigIndexList, ConfigIndex)
  end
  table.sort(ConfigIndexList)
  for _, ConfigIndex in ipairs(ConfigIndexList) do
    local Group = StateFlowItem.CurrentConditionList[ConfigIndex]
    local ConditionTypeList = {}
    for ConditionType, _ in pairs(Group) do
      table.insert(ConditionTypeList, ConditionType)
    end
    table.sort(ConditionTypeList)
    for _, ConditionType in ipairs(ConditionTypeList) do
      local ConditionObject = Group[ConditionType]
      local TickType = self:GetConditionTickType(StateFlowItem, ConfigIndex, ConditionObject)
      local ConditionName = StateFlowItem:GetConditionName(ConditionObject.ConditionType)
      local ConditionStateName = ConditionStateNameMap[ConditionObject.ConditionState] or tostring(ConditionObject.ConditionState)
      table.insert(Lines, string.format("  ConfigIndex:%s Type:%s Name:%s State:%s Tick:%s", tostring(ConfigIndex), tostring(ConditionObject.ConditionType), tostring(ConditionName), tostring(ConditionStateName), tostring(TickType)))
    end
  end
  if 0 == #Lines then
    return "  Empty"
  end
  return table.concat(Lines, "\n")
end

function s_CSM_GM_InteractingObjectPanel:GetConditionStateNameMap(StateFlowItem)
  local ConditionStateNameMap = {}
  local ConditionState = StateFlowItem.ParentSubModule.SubModuleConfig.ConditionState
  for Name, Value in pairs(ConditionState) do
    ConditionStateNameMap[Value] = Name
  end
  return ConditionStateNameMap
end

function s_CSM_GM_InteractingObjectPanel:GetConditionTickType(StateFlowItem, ConfigIndex, ConditionObject)
  local GroupPolicy = StateFlowItem.CurrentConditionTickPolicy and StateFlowItem.CurrentConditionTickPolicy[ConfigIndex] or nil
  if nil == GroupPolicy then
    if ConditionObject:NeedTick() then
      return "NeedTick(NoPolicy)"
    end
    return "NoTick"
  end
  for _, TickConditionObject in ipairs(GroupPolicy.ActiveTickList or {}) do
    if TickConditionObject == ConditionObject then
      return "ActiveTick"
    end
  end
  for _, TickConditionObject in ipairs(GroupPolicy.SpatialTickList or {}) do
    if TickConditionObject == ConditionObject then
      return "DistanceFieldTick"
    end
  end
  if ConditionObject:NeedTick() then
    return "NeedTick(NoPolicy)"
  end
  return "NoTick"
end

function s_CSM_GM_InteractingObjectPanel:GetConditionTickDebugText(StateFlowItem)
  local IsActiveTickActive = false
  local IsSpatialActive = false
  local IsSpatialBlocked = false
  if StateFlowItem.CurrentConditionTickPolicy ~= nil then
    for _, GroupPolicy in pairs(StateFlowItem.CurrentConditionTickPolicy) do
      local ActiveTickList = GroupPolicy.ActiveTickList or {}
      for _, ConditionObject in ipairs(ActiveTickList) do
        if ConditionObject.ConditionState == StateFlowItem.ParentSubModule.SubModuleConfig.ConditionState.Active then
          IsActiveTickActive = true
        end
      end
      local SpatialTickList = GroupPolicy.SpatialTickList or {}
      for _, ConditionObject in ipairs(SpatialTickList) do
        if ConditionObject.ConditionState == StateFlowItem.ParentSubModule.SubModuleConfig.ConditionState.Active then
          IsSpatialActive = true
        end
      end
      if #SpatialTickList > 0 and GroupPolicy.HasLeaveRangeSpatialCondition ~= true and GroupPolicy.MaxSpatialTickDistance > 0 then
        local CurrentDistance = StateFlowItem:GetTickDistanceToPlayer()
        if CurrentDistance >= 0 and CurrentDistance > GroupPolicy.MaxSpatialTickDistance * 2 then
          IsSpatialBlocked = true
        end
      end
    end
  end
  return string.format("Active:%s DistanceFieldActive:%s DistanceFieldBlocked:%s", tostring(IsActiveTickActive), tostring(IsSpatialActive), tostring(IsSpatialBlocked))
end

function s_CSM_GM_InteractingObjectPanel:UpdateObjectDebugInfoText(DebugInfo)
end

function s_CSM_GM_InteractingObjectPanel:UpdateSystemBlackListToSystem()
  local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
  if nil == InteractingObjectManager then
    _SP.Logger.Log(string.format("s_CSM_GM_InteractingObjectDebugPanel UInteractingObjectManager is nil"))
    return
  end
  InteractingObjectManager:ClearSystemBlackList()
  for SystenName, v in pairs(self.CurrentSystemBlackList) do
    InteractingObjectManager:SetSystemBlackList(SystenName, true)
  end
end

return s_CSM_GM_InteractingObjectPanel
