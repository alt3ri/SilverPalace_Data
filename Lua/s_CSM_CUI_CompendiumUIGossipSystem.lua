local s_CSM_CUI_CompendiumUIGossipSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CUI_CompendiumUIGossipSystem:OnInitialize(waitingList)
  self.PriorityIndex = nil
  self.TabItemDataList = {}
  self.EntryLayoutList = {}
  self.PrevSelectedItemIndex = -1
  self.CurrSelectedItemIndex = -1
  self.CurrSelectedTitleIndex = -1
  self.TitleTabFoldStateRecord = {}
  self.PriorityCompendiumID = nil
end

function s_CSM_CUI_CompendiumUIGossipSystem:OnClear(waitingList)
  self:ClearSelectedItemIndex()
end

function s_CSM_CUI_CompendiumUIGossipSystem:OnUnInitialize()
  self.TabItemDataList = {}
  self.TitleTabFoldStateRecord = {}
  self.PriorityCompendiumID = nil
  self:ClearSelectedItemIndex()
end

function s_CSM_CUI_CompendiumUIGossipSystem:BuildGossipViewDataList()
  local TabItemDataList = {}
  local TitleTabFoldStateRecord = {}
  local Title2CollectIndexMap = {}
  local CompendiumDataModule = self:GetOtherSubModule("Compendium")
  local GossipType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip
  if CompendiumDataModule and GossipType then
    local RegionIDList = CompendiumDataModule:GetCompendiumGroupIds(GossipType) or {}
    for GroupIndex, RegionID in ipairs(RegionIDList) do
      local RegionRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, RegionID) or {}
      local TitleItemData = {
        RegionID = RegionID,
        TabType = self.SubModuleConfig.ETabType.Title,
        NameID = RegionRow.NameID,
        GroupIndex = GroupIndex,
        CollectLen = 0,
        UnlockCount = 0
      }
      TabItemDataList[#TabItemDataList + 1] = TitleItemData
      Title2CollectIndexMap[GroupIndex] = {}
      TitleTabFoldStateRecord[GroupIndex] = false
      local EntryDataList = CompendiumDataModule:GetCompendiumDataListByTypeAndGroupId(GossipType, RegionID) or {}
      for _, EntryData in ipairs(EntryDataList) do
        local GossipID = EntryData.ContentIds and EntryData.ContentIds[1]
        if GossipID then
          local GossipRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GossipTable, GossipID)
          if GossipRow then
            local SubRegionRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, GossipRow.SubRegionID or 0) or {}
            local CollectData = {
              TitleID = GossipRow.TitleID,
              RegionID = RegionID,
              CompendiumID = EntryData.CompendiumID,
              State = EntryData.State,
              Content = GossipRow.Content,
              LockedContent = GossipRow.LockedContent,
              IconPath = self:GetBackgroundIconPath(GossipRow.SubRegionID),
              TabType = self.SubModuleConfig.ETabType.Content,
              RegionNameID = RegionRow.NameID,
              SubRegionNameID = SubRegionRow.NameID,
              LockedTitleID = self.SubModuleConfig.LocID.LOCKED_TITLE,
              LockedRegionID = self.SubModuleConfig.LocID.LOCKED_REGION
            }
            TabItemDataList[#TabItemDataList + 1] = CollectData
            TitleItemData.CollectLen = TitleItemData.CollectLen + 1
            if CollectData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
              TitleItemData.UnlockCount = TitleItemData.UnlockCount + 1
            end
          else
            _SP.Logger.LogCfgError("C_GossipTable", GossipID, nil, "s_CSM_CUI_CompendiumUIGossipSystem GossipRow not found, CompendiumID=%s", tostring(EntryData.CompendiumID))
          end
        end
      end
    end
  end
  self.TabItemDataList = TabItemDataList
  self.TitleTabFoldStateRecord = TitleTabFoldStateRecord
  self.PrevSelectedItemIndex = -1
  self.CurrSelectedItemIndex = -1
  self:CalcEntryLayoutList()
end

function s_CSM_CUI_CompendiumUIGossipSystem:CalcEntryLayoutList()
  local EntryLayoutList = {}
  for Index, ItemData in pairs(self.TabItemDataList) do
    if ItemData.TabType == self.SubModuleConfig.ETabType.Title then
      EntryLayoutList[#EntryLayoutList + 1] = 0
    elseif ItemData.TabType == self.SubModuleConfig.ETabType.Content then
      EntryLayoutList[#EntryLayoutList + 1] = 1
    end
    if ItemData.CompendiumID and ItemData.CompendiumID == self.PriorityCompendiumID then
      self.PriorityIndex = Index
    end
  end
  self.EntryLayoutList = EntryLayoutList
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetTabItemDataList()
  return self.TabItemDataList
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetTabItemDataListByIndex(ItemIndex)
  if not ItemIndex then
    return nil
  end
  return self.TabItemDataList[ItemIndex]
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetCurrSelectedItemIndex()
  return self.PrevSelectedItemIndex, self.CurrSelectedItemIndex
end

function s_CSM_CUI_CompendiumUIGossipSystem:SetCurrSelectedItemIndex(ItemIndex)
  self.PrevSelectedItemIndex = self.CurrSelectedItemIndex
  self.CurrSelectedItemIndex = ItemIndex
end

function s_CSM_CUI_CompendiumUIGossipSystem:ClearSelectedItemIndex()
  self.PrevSelectedItemIndex = nil
  self.CurrSelectedItemIndex = nil
end

function s_CSM_CUI_CompendiumUIGossipSystem:SetTitleTabItemFoldState(GroupIndex)
  self.TitleTabFoldStateRecord[GroupIndex] = not self.TitleTabFoldStateRecord[GroupIndex]
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetTitleTabItemFoldState(GroupIndex)
  return self.TitleTabFoldStateRecord[GroupIndex]
end

function s_CSM_CUI_CompendiumUIGossipSystem:SetPriorityCompendiumID(CompendiumID)
  self.PriorityCompendiumID = CompendiumID
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetPriorityCompendiumID()
  return self.PriorityCompendiumID
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetPriorityCompendiumIndex()
  return self.PriorityIndex
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetEntryLayoutList()
  return self.EntryLayoutList
end

function s_CSM_CUI_CompendiumUIGossipSystem:GetBackgroundIconPath(SubRegionID)
  local BackgroundIconPath
  local CompendiumUIInformationTable = self:_GetCompendiumUIInformationTable()
  if CompendiumUIInformationTable then
    for _, CompendiumUIInformation in pairs(CompendiumUIInformationTable) do
      if CompendiumUIInformation.SubRegionID == SubRegionID then
        BackgroundIconPath = CompendiumUIInformation.IconPath
        break
      end
    end
  end
  return BackgroundIconPath
end

function s_CSM_CUI_CompendiumUIGossipSystem:_GetCompendiumUIInformationTable()
  if not self.CompendiumUIInformationTable then
    self.CompendiumUIInformationTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CompendiumUIInformation)
  end
  return self.CompendiumUIInformationTable
end

return s_CSM_CUI_CompendiumUIGossipSystem
