local SystemFunctionGroupConfig = {}

function SystemFunctionGroupConfig:OnConstruct(Category, SystemFunctionType, OverrideConfig)
  local SystemFunctionGroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
  self:Set("Name", nil, OverrideConfig)
  self:Set("Category", Category, OverrideConfig)
  self:Set("SystemTypeList", {SystemFunctionType}, OverrideConfig)
  self:Set("EnterSystemTypeList", {SystemFunctionType}, OverrideConfig)
  self:Set("DependentGroups", nil, OverrideConfig)
  self:Set("Irreversible", false, OverrideConfig)
  self:Set("TransitionStyleID", 1, OverrideConfig)
  self:Set("SwitcherType", _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitcherType.UI_Normal, OverrideConfig)
  self:Set("IsCritical", false, OverrideConfig)
  self:Set("TargetWorldState", not (Category ~= SystemFunctionGroupCategory.Mutex or nil ~= OverrideConfig and OverrideConfig.NotChangeWorldState) and UE.EWorldState.EWS_UISystem or nil, OverrideConfig)
  self:Set("RequireWorldStates", nil, OverrideConfig)
  self:Set("RejectWorldStates", nil, OverrideConfig)
  self:Set("PlayFade", Category == SystemFunctionGroupCategory.Mutex, OverrideConfig)
  self:Set("ActiveTimeoutSeconds", 3, OverrideConfig)
  self:Set("DeActiveTimeoutSeconds", 3, OverrideConfig)
  self:Set("ForceNotToWaitDeActiveFinish", false, OverrideConfig)
  self:Set("PauseGameReason", nil, OverrideConfig)
  self:Set("PauseType", nil, OverrideConfig)
  self:Set("IsNeedBlur", false, OverrideConfig)
  self:Set("IsExclusive", false)
  self:Set("CloseOnDisconnect", false, OverrideConfig)
  if self.TargetWorldState ~= nil and nil ~= self.RequireWorldStates and nil == _SP.FindValueKeyInTbl(self.RequireWorldStates, self.TargetWorldState) then
    self.RequireWorldStates[#self.RequireWorldStates + 1] = self.TargetWorldState
  end
end

function SystemFunctionGroupConfig:Set(Key, Value, OverrideTable)
  if nil ~= OverrideTable and (nil == Value or type(OverrideTable[Key]) == type(Value)) then
    Value = OverrideTable[Key]
  end
  self[Key] = Value
end

function SystemFunctionGroupConfig:IsValid()
  if _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.GroupCategory, self.Category) == nil then
    return false, string.format("Invalid category = %s", tostring(self.Category))
  end
  if type(self.SystemTypeList) ~= "table" or #self.SystemTypeList < 1 then
    return false, "SystemTypeList can't be nil or empty"
  end
  local SystemTypeMap = {}
  for _, SystemType in pairs(self.SystemTypeList) do
    if nil == SystemTypeMap[SystemType] then
      SystemTypeMap[SystemType] = true
    else
      return false, string.format("Duplicated system type = %s", tostring(SystemType))
    end
  end
  if "table" ~= type(self.EnterSystemTypeList) or #self.EnterSystemTypeList < 1 then
    return false, "EnterSystemTypeList can't be nil or empty"
  end
  local EnterSystemTypeMap = {}
  for _, EnterSystemType in pairs(self.EnterSystemTypeList) do
    if nil == SystemTypeMap[EnterSystemType] then
      return false, string.format("Enter system type = %s not found in SystemTypeList", tostring(EnterSystemType))
    end
    if nil == EnterSystemTypeMap[EnterSystemType] then
      EnterSystemTypeMap[EnterSystemType] = true
    else
      return false, string.format("Duplicated enter system type = %s", tostring(EnterSystemType))
    end
  end
  if self.Category == _SP.SystemFunctionController.Config.GroupCategory.Dependent and ("table" ~= type(self.DependentGroups) or #self.DependentGroups < 1) then
    return false, "Dependent group should have at least one mutex or background group to dependent !"
  end
  if nil ~= self.RejectWorldStates and nil ~= self.RequireWorldStates then
    for _, RejectWorldState in pairs(self.RejectWorldStates) do
      for _, RequireWorldState in pairs(self.RequireWorldStates) do
        if RejectWorldState == RequireWorldState then
          return false, string.format("World state %q can't be both require world state and reject world state at the same time !", RequireWorldState)
        end
      end
    end
  elseif nil ~= self.RejectWorldStates and nil ~= self.TargetWorldState then
    for _, RejectWorldState in pairs(self.RejectWorldStates) do
      if RejectWorldState == self.TargetWorldState then
        return false, string.format("World state %q can't be both target world state and reject world state at the same time !", self.TargetWorldState)
      end
    end
  end
  if nil == _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitcherType, self.SwitcherType) then
    return false, string.format("Invalid switcher type = %s", tostring(self.SwitcherType))
  end
  if self.PlayFade and self.Category == _SP.SystemFunctionController.Config.GroupCategory.Floating then
    return false, "Floating group can't play fade !"
  end
  return true
end

function SystemFunctionGroupConfig:BuildDependentGroupMap()
  local DependentGroupMap = {}
  if self.DependentGroups ~= nil then
    for _, DependentSystemFunctionGroup in pairs(self.DependentGroups) do
      DependentGroupMap[DependentSystemFunctionGroup] = true
    end
  end
  return DependentGroupMap
end

function SystemFunctionGroupConfig:ToString(Indent)
  if type(Indent) ~= "number" then
    Indent = 0
  end
  local IndentSectionList = {}
  for _ = 1, Indent do
    IndentSectionList[#IndentSectionList + 1] = "\t"
  end
  local IndentStr = table.concat(IndentSectionList)
  if not self:IsValid() then
    return IndentStr .. "Invalid system function group config"
  end
  local SectionList = {
    IndentStr .. "SystemFunctionGroupConfig {"
  }
  SectionList[#SectionList + 1] = string.format("Category: %s", tostring(_SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.GroupCategory, self.Category)))
  if "table" == type(self.SystemTypeList) and #self.SystemTypeList > 0 then
    local TypeSectionList = {}
    for _, SystemFunctionType in ipairs(self.SystemTypeList) do
      local SystemFunctionName = _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SystemFunctionType, SystemFunctionType)
      if nil ~= SystemFunctionName then
        TypeSectionList[#TypeSectionList + 1] = SystemFunctionName
      end
    end
    SectionList[#SectionList + 1] = "SystemTypeList: { " .. table.concat(TypeSectionList, ", ") .. " }"
  end
  if "table" == type(self.EnterSystemTypeList) and #self.EnterSystemTypeList > 0 then
    local TypeSectionList = {}
    for _, SystemFunctionType in ipairs(self.EnterSystemTypeList) do
      local SystemFunctionName = _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SystemFunctionType, SystemFunctionType)
      if nil ~= SystemFunctionName then
        TypeSectionList[#TypeSectionList + 1] = SystemFunctionName
      end
    end
    SectionList[#SectionList + 1] = "EnterSystemTypeList: { " .. table.concat(TypeSectionList, ", ") .. " }"
  end
  if "table" == type(self.DependentGroups) and #self.DependentGroups > 0 then
    SectionList[#SectionList + 1] = "DependentGroups: { " .. table.concat(self.DependentGroups, ", ") .. " }"
  end
  SectionList[#SectionList + 1] = string.format("IsCritical: %q", self.IsCritical)
  SectionList[#SectionList + 1] = string.format("TargetWorldState: %q", self.TargetWorldState)
  if "table" == type(self.RequireWorldStates) and #self.RequireWorldStates > 0 then
    local StateSectionList = {}
    for _, WorldState in ipairs(self.RequireWorldStates) do
      StateSectionList[#StateSectionList + 1] = tostring(WorldState)
    end
    SectionList[#SectionList + 1] = "RequireWorldStates: { " .. table.concat(StateSectionList, ", ") .. " }"
  end
  if "table" == type(self.RejectWorldStates) and #self.RejectWorldStates > 0 then
    local StateSectionList = {}
    for _, WorldState in ipairs(self.RejectWorldStates) do
      StateSectionList[#StateSectionList + 1] = tostring(WorldState)
    end
    SectionList[#SectionList + 1] = "RejectWorldStates: { " .. table.concat(StateSectionList, ", ") .. " }"
  end
  SectionList[#SectionList + 1] = string.format("SwitcherType: %q", self.SwitcherType)
  SectionList[#SectionList + 1] = string.format("PlayFade: %q", self.PlayFade)
  SectionList[#SectionList + 1] = string.format("TransitionStyleID: %q", self.TransitionStyleID)
  return table.concat(SectionList, "\r\n\t" .. IndentStr) .. "\r\n" .. IndentStr .. "}"
end

return _SP.LuaClass(SystemFunctionGroupConfig)
