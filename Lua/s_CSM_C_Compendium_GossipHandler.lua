local s_CSM_C_Compendium_GossipHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/s_CSM_C_Handler_Base")

function s_CSM_C_Compendium_GossipHandler:_ResetIndexes()
  self.RegionIDs = {}
  self.RegionIDToDirtyState = {}
  self.RegionIDToCompendiumIds = {}
  self.CompendiumIDToRegionID = {}
end

function s_CSM_C_Compendium_GossipHandler:OnConstruct()
  self.CompendiumEntryDetailedChangedBindID = nil
  self:_ResetIndexes()
end

function s_CSM_C_Compendium_GossipHandler:OnInitialize()
  self.CompendiumEntryDetailedChangedBindID = self.ParentSubModule:RegisterCompendiumEntryDetailedChangedEvent(self, self.OnCompendiumEntriesDetailedChanged)
end

function s_CSM_C_Compendium_GossipHandler:OnUnInitialize()
  if self.CompendiumEntryDetailedChangedBindID then
    self.ParentSubModule:UnRegisterCompendiumEntryDetailedChangedEvent(self.CompendiumEntryDetailedChangedBindID)
    self.CompendiumEntryDetailedChangedBindID = nil
  end
  self:_ResetIndexes()
end

function s_CSM_C_Compendium_GossipHandler:InitCompendiumDataList(CompendiumDataList)
  self:_ResetIndexes()
  for _, CompendiumData in ipairs(CompendiumDataList or {}) do
    local RegionID = self:_FindGroupIdByCompendiumData(CompendiumData)
    if RegionID then
      local CompendiumIds = self.RegionIDToCompendiumIds[RegionID]
      if not CompendiumIds then
        CompendiumIds = {}
        self.RegionIDToCompendiumIds[RegionID] = CompendiumIds
        self.RegionIDs[#self.RegionIDs + 1] = RegionID
      end
      local CompendiumID = CompendiumData.CompendiumID
      CompendiumIds[#CompendiumIds + 1] = CompendiumID
      self.CompendiumIDToRegionID[CompendiumID] = RegionID
      self.RegionIDToDirtyState[RegionID] = true
    end
  end
  table.sort(self.RegionIDs)
end

function s_CSM_C_Compendium_GossipHandler:OnCompendiumStateUpdate(CompendiumIds)
  for _, CompendiumID in ipairs(CompendiumIds or {}) do
    local RegionID = self.CompendiumIDToRegionID[CompendiumID]
    if RegionID then
      self.RegionIDToDirtyState[RegionID] = true
    end
  end
end

function s_CSM_C_Compendium_GossipHandler:OnCompendiumEntriesDetailedChanged(EntryChanges)
  local GossipType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip
  local UnlockedState = _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED
  for _, EntryChange in ipairs(EntryChanges or {}) do
    if EntryChange.CompendiumType == GossipType and EntryChange.NewState == UnlockedState then
      self:_ShowGossipUnlockNotice(EntryChange.CompendiumID)
    end
  end
end

function s_CSM_C_Compendium_GossipHandler:GetCompendiumIdsByGroupId(RegionID)
  local CompendiumIds = self.RegionIDToCompendiumIds[RegionID]
  if not CompendiumIds then
    return {}
  end
  if self.RegionIDToDirtyState[RegionID] then
    self.ParentSubModule:SortCompendiumIdsByStateAndOrder(CompendiumIds)
    self.RegionIDToDirtyState[RegionID] = nil
  end
  return CompendiumIds
end

function s_CSM_C_Compendium_GossipHandler:GetAllCompendiumIds()
  local AllCompendiumIds = {}
  for _, RegionID in ipairs(self.RegionIDs) do
    for _, CompendiumID in ipairs(self:GetCompendiumIdsByGroupId(RegionID)) do
      AllCompendiumIds[#AllCompendiumIds + 1] = CompendiumID
    end
  end
  return AllCompendiumIds
end

function s_CSM_C_Compendium_GossipHandler:HasGroup()
  return true
end

function s_CSM_C_Compendium_GossipHandler:GetGroupIds()
  return self.RegionIDs
end

function s_CSM_C_Compendium_GossipHandler:FindGroupIdByCompendiumId(CompendiumID)
  return self.CompendiumIDToRegionID[CompendiumID]
end

function s_CSM_C_Compendium_GossipHandler:_FindGroupIdByCompendiumData(CompendiumData)
  local GossipType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip
  if CompendiumData.CompendiumType ~= GossipType then
    _SP.Logger.LogCfgError("P_CompendiumContentTable", CompendiumData.CompendiumID, "CompendiumTypeId", "s_CSM_C_Compendium_GossipHandler expected CompendiumType=%s, actual=%s", tostring(GossipType), tostring(CompendiumData.CompendiumType))
    return nil
  end
  if not CompendiumData.ContentIds or 1 ~= #CompendiumData.ContentIds then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_GossipHandler:_FindGroupIdByCompendiumData ContentIds is invalid, CompendiumID=%s", tostring(CompendiumData.CompendiumID))
    return nil
  end
  local GossipID = CompendiumData.ContentIds[1]
  local GossipRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GossipTable, GossipID)
  if not GossipRow then
    _SP.Logger.LogCfgError("C_GossipTable", GossipID, nil, "s_CSM_C_Compendium_GossipHandler:_FindGroupIdByCompendiumData GossipRow not found, CompendiumID=%s", tostring(CompendiumData.CompendiumID))
    return nil
  end
  return GossipRow.RegionID
end

function s_CSM_C_Compendium_GossipHandler:_ShowGossipUnlockNotice(CompendiumID)
  local EntryData = self.ParentSubModule:FindCompendiumEntryData(CompendiumID)
  local GossipID = EntryData and EntryData.ContentIds and EntryData.ContentIds[1] or nil
  local GossipRow = GossipID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GossipTable, GossipID) or nil
  if not GossipRow then
    _SP.Logger.LogCfgError("C_GossipTable", GossipID, nil, "s_CSM_C_Compendium_GossipHandler GossipRow not found, CompendiumID=%s", tostring(CompendiumID))
    return
  end
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  if not ItemsidePanelModule then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_GossipHandler:_ShowGossipUnlockNotice ItemsidePanel is nil")
    return
  end
  local TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.Gossip
  if not TipType then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_GossipHandler:_ShowGossipUnlockNotice Gossip TipType is nil")
    return
  end
  ItemsidePanelModule:PushNewSideTip({
    {
      id = GossipID,
      CompendiumID = CompendiumID,
      IconID = GossipRow.IconID,
      TipType = TipType,
      bIsNew = true
    }
  })
end

return s_CSM_C_Compendium_GossipHandler
