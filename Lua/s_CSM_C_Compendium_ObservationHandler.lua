local s_CSM_C_Compendium_ObservationHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/s_CSM_C_Handler_Base")

function s_CSM_C_Compendium_ObservationHandler:OnConstruct()
  self.RegionIDToCompendiumIds = {}
  self.RegionIDToDirtyState = {}
  self.RegionIDs = {}
end

function s_CSM_C_Compendium_ObservationHandler:OnInitialize()
end

function s_CSM_C_Compendium_ObservationHandler:OnUnInitialize()
  self.RegionIDToCompendiumIds = {}
  self.RegionIDToDirtyState = {}
  self.RegionIDs = {}
end

function s_CSM_C_Compendium_ObservationHandler:InitCompendiumDataList(CompendiumDataList)
  for _, CompendiumData in ipairs(CompendiumDataList) do
    local CompendiumID = CompendiumData.CompendiumID
    local RegionID = self:FindGroupIdByCompendiumData(CompendiumData)
    local CompendiumIds = self.RegionIDToCompendiumIds[RegionID] or {}
    CompendiumIds[#CompendiumIds + 1] = CompendiumID
    self.RegionIDToCompendiumIds[RegionID] = CompendiumIds
    if not self.RegionIDToDirtyState[RegionID] then
      self.RegionIDs[#self.RegionIDs + 1] = RegionID
      self.RegionIDToDirtyState[RegionID] = true
    end
  end
  self.RegionIDToDirtyState = {}
  table.sort(self.RegionIDs)
end

function s_CSM_C_Compendium_ObservationHandler:OnCompendiumStateUpdate(CompendiumIds)
  for _, CompendiumId in ipairs(CompendiumIds) do
    local RegionId = self:FindGroupIdByCompendiumId(CompendiumId)
    if RegionId then
      self.RegionIDToDirtyState[RegionId] = true
    end
  end
end

function s_CSM_C_Compendium_ObservationHandler:GetCompendiumIdsByGroupId(RegionId)
  if self.RegionIDToDirtyState[RegionId] == true then
    self:ReorderCompendiumIdsByRegionId(RegionId)
    self.RegionIDToDirtyState[RegionId] = nil
  end
  return self.RegionIDToCompendiumIds[RegionId] or {}
end

function s_CSM_C_Compendium_ObservationHandler:GetAllCompendiumIds()
  local AllCompendiumIds = {}
  for RegionId, CompendiumIds in pairs(self.RegionIDToCompendiumIds) do
    if self.RegionIDToDirtyState[RegionId] == true then
      self:ReorderCompendiumIdsByRegionId(RegionId)
      self.RegionIDToDirtyState[RegionId] = nil
    end
    for _, CompendiumId in ipairs(CompendiumIds) do
      AllCompendiumIds[#AllCompendiumIds + 1] = CompendiumId
    end
  end
  return AllCompendiumIds
end

function s_CSM_C_Compendium_ObservationHandler:HasGroup()
  return true
end

function s_CSM_C_Compendium_ObservationHandler:GetGroupIds()
  return self.RegionIDs
end

function s_CSM_C_Compendium_ObservationHandler:FindGroupIdByCompendiumId(CompendiumId)
  local CompendiumData = self.ParentSubModule:FindCompendiumEntryData(CompendiumId)
  if not CompendiumData then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_ObservationHandler:GetGroupIdByCompendiumId CompendiumData is nil, CompendiumId = " .. CompendiumId)
    return
  end
  return self:FindGroupIdByCompendiumData(CompendiumData)
end

function s_CSM_C_Compendium_ObservationHandler:FindGroupIdByCompendiumData(CompendiumData)
  if not CompendiumData.ContentIds or 1 ~= #CompendiumData.ContentIds then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_ObservationHandler:FindGroupIdByCompendiumData CompendiumData.ContentIds is nil or error, Please check P_CompendiumContentTable. CompendiumID = " .. CompendiumData.CompendiumID)
    return
  end
  local ObservationID = CompendiumData.ContentIds[1]
  local ObserveCollectionRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable, ObservationID)
  if not ObserveCollectionRow then
    _SP.Logger.LogCfgError("P_ObserveCollectionTable", ObservationID, nil, "s_CSM_C_Compendium_ObservationHandler:FindGroupIdByCompendiumData ObserveCollectionRow not found, Please check P_CompendiumContentTable or P_ObserveCollectionTable. ObservationID=%s CompendiumID=%s", tostring(ObservationID), tostring(CompendiumData.CompendiumID))
    return
  end
  return ObserveCollectionRow.RegionID
end

function s_CSM_C_Compendium_ObservationHandler:ReorderCompendiumIdsByRegionId(RegionId)
  if self.RegionIDToCompendiumIds[RegionId] then
    self.ParentSubModule:SortCompendiumIdsByStateAndOrder(self.RegionIDToCompendiumIds[RegionId])
  end
end

return s_CSM_C_Compendium_ObservationHandler
