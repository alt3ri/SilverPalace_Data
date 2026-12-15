local s_CSM_C_Compendium_TypeHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/s_CSM_C_Handler_Base")

function s_CSM_C_Compendium_TypeHandler:_ResetIndexes()
  self.CompendiumIds = {}
  self.GroupIds = {}
  self.GroupIdToCompendiumIds = {}
  self.CompendiumIdToGroupId = {}
  self.GroupIdToDirtyState = {}
  self.bAllCompendiumIdsDirty = false
end

function s_CSM_C_Compendium_TypeHandler:OnConstruct()
  self:_ResetIndexes()
end

function s_CSM_C_Compendium_TypeHandler:OnUnInitialize()
  self:_ResetIndexes()
end

function s_CSM_C_Compendium_TypeHandler:InitCompendiumDataList(CompendiumDataList)
  self:_ResetIndexes()
  local GroupIdSet = {}
  for _, CompendiumData in ipairs(CompendiumDataList or {}) do
    local CompendiumId = CompendiumData.CompendiumID
    local GroupId = CompendiumData.CompendiumTypeId
    self.CompendiumIds[#self.CompendiumIds + 1] = CompendiumId
    if GroupId then
      local GroupCompendiumIds = self.GroupIdToCompendiumIds[GroupId]
      if not GroupCompendiumIds then
        GroupCompendiumIds = {}
        self.GroupIdToCompendiumIds[GroupId] = GroupCompendiumIds
      end
      GroupCompendiumIds[#GroupCompendiumIds + 1] = CompendiumId
      self.CompendiumIdToGroupId[CompendiumId] = GroupId
      self.GroupIdToDirtyState[GroupId] = true
      if not GroupIdSet[GroupId] then
        GroupIdSet[GroupId] = true
        self.GroupIds[#self.GroupIds + 1] = GroupId
      end
    end
  end
  table.sort(self.GroupIds)
  self.bAllCompendiumIdsDirty = true
end

function s_CSM_C_Compendium_TypeHandler:GetAllCompendiumIds()
  if self.bAllCompendiumIdsDirty then
    self.ParentSubModule:SortCompendiumIdsByStateAndOrder(self.CompendiumIds)
    self.bAllCompendiumIdsDirty = false
  end
  return self.CompendiumIds
end

function s_CSM_C_Compendium_TypeHandler:OnCompendiumStateUpdate(CompendiumIds)
  self.bAllCompendiumIdsDirty = true
  for _, CompendiumId in ipairs(CompendiumIds or {}) do
    local GroupId = self.CompendiumIdToGroupId[CompendiumId]
    if GroupId then
      self.GroupIdToDirtyState[GroupId] = true
    end
  end
end

function s_CSM_C_Compendium_TypeHandler:HasGroup()
  return true
end

function s_CSM_C_Compendium_TypeHandler:GetCompendiumIdsByGroupId(GroupId)
  local CompendiumIds = self.GroupIdToCompendiumIds[GroupId]
  if not CompendiumIds then
    return {}
  end
  if self.GroupIdToDirtyState[GroupId] then
    self.ParentSubModule:SortCompendiumIdsByStateAndOrder(CompendiumIds)
    self.GroupIdToDirtyState[GroupId] = nil
  end
  return CompendiumIds
end

function s_CSM_C_Compendium_TypeHandler:GetGroupIds()
  return self.GroupIds
end

function s_CSM_C_Compendium_TypeHandler:FindGroupIdByCompendiumId(CompendiumId)
  return self.CompendiumIdToGroupId[CompendiumId]
end

return s_CSM_C_Compendium_TypeHandler
