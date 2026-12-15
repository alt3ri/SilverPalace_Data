local s_CSM_CUI_CompendiumUIInformationSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CUI_CompendiumUIInformationSystem:OnConstruct(waitingList)
end

function s_CSM_CUI_CompendiumUIInformationSystem:OnInitialize(waitingList)
  self.InformationDataList = {}
  self.TabItemDataList = {}
  self.PrevSelectedItemIndex = -1
  self.CurrSelectedItemIndex = -1
  self.TitleTabFoldStateRecord = {}
  self.PriorityCompendiumID = nil
  self.P_MapData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  _SP.Logger.LogFormat("s_CSM_CUI_CompendiumUIInformationSystem>>>OnInitialize")
end

function s_CSM_CUI_CompendiumUIInformationSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CUI_CompendiumUIInformationSystem:OnActive()
  _SP.Logger.LogFormat("s_CSM_CUI_CompendiumUIInformationSystem>>>OnActive")
  self:BuildInformationDataList()
end

function s_CSM_CUI_CompendiumUIInformationSystem:OnClear(waitingList)
end

function s_CSM_CUI_CompendiumUIInformationSystem:OnUnInitialize()
end

function s_CSM_CUI_CompendiumUIInformationSystem:BuildInformationDataList()
  local CompendiumDataModule = self:GetOtherSubModule("Compendium")
  local InformationDataList, TabItemDataList, SourceIndex = {}, {}, 0
  if CompendiumDataModule then
    local CompendiumGroupList = CompendiumDataModule:GetCompendiumGroupIds(_SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation) or {}
    for index, groupID in ipairs(CompendiumGroupList) do
      local InformationData = {}
      local EntryDataList = CompendiumDataModule:GetCompendiumDataListByTypeAndGroupId(_SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation, groupID)
      local C_Region = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, groupID) or {}
      local PrevInformationData = InformationDataList[index - 1]
      if PrevInformationData then
        SourceIndex = SourceIndex + 1 + _SP.SPUtil.CountTableNum(PrevInformationData.CollectDataList)
      end
      InformationData.RegionID = groupID
      InformationData.ItemIndex = SourceIndex + 1
      InformationData.TabType = self.SubModuleConfig.ETabType.Title
      InformationData.NameID = C_Region.NameID
      local CollectDataList, CollectionItemIndex, UnlockCount = {}, SourceIndex + 1, 0
      TabItemDataList[#TabItemDataList + 1] = {
        RegionID = groupID,
        ItemIndex = SourceIndex + 1,
        TabType = self.SubModuleConfig.ETabType.Title,
        NameID = C_Region.NameID,
        GroupIndex = index
      }
      self.TitleTabFoldStateRecord[index] = false
      for i, entryData in ipairs(EntryDataList) do
        local CollectionID, ContentParams = nil, entryData.ContentIds
        if type(ContentParams) == "table" then
          CollectionID = ContentParams[1]
        elseif type(ContentParams) == "number" then
          CollectionID = ContentParams
        end
        if CollectionID then
          local C_ObserveBoard = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ObserveboardTable, CollectionID) or {}
          local P_ObserveCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable, CollectionID) or {}
          C_Region = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, P_ObserveCollection.RegionID or 0) or {}
          local C_SubRegion = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, P_ObserveCollection.SubregionID or 0) or {}
          local CollectData = {
            UnlockedTitle1 = C_ObserveBoard.UnlockedTitle1,
            RegionID = P_ObserveCollection.RegionID,
            SubRegionID = P_ObserveCollection.SubregionID,
            CompendiumID = entryData.CompendiumID,
            Order = entryData.Order,
            State = entryData.State,
            UnlockedContent = C_ObserveBoard.UnlockedContent,
            ItemIndex = CollectionItemIndex + 1,
            TabType = self.SubModuleConfig.ETabType.Content,
            RegionNameID = C_Region.NameID,
            SubRegionNameID = C_SubRegion.NameID,
            WorldID = self:GetRegionWorldID(P_ObserveCollection.SubregionID),
            InformationIndex = InformationData.ItemIndex,
            LockedContent = C_ObserveBoard.LockedContent,
            IsPriority = self.PriorityCompendiumID == entryData.CompendiumID
          }
          CollectDataList[#CollectDataList + 1] = CollectData
          TabItemDataList[#TabItemDataList + 1] = CollectData
          CollectionItemIndex = CollectionItemIndex + 1
          if CollectData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
            UnlockCount = UnlockCount + 1
          end
        end
      end
      InformationData.CollectDataList = CollectDataList
      InformationDataList[index] = InformationData
      TabItemDataList[SourceIndex + 1].CollectLen = _SP.SPUtil.CountTableNum(CollectDataList)
      TabItemDataList[SourceIndex + 1].UnlockCount = UnlockCount
    end
  end
  self.InformationDataList = InformationDataList
  self.TabItemDataList = TabItemDataList
end

function s_CSM_CUI_CompendiumUIInformationSystem:GetInformationDataList(ItemIndex)
  return self.InformationDataList
end

function s_CSM_CUI_CompendiumUIInformationSystem:GetTabItemDataList()
  return self.TabItemDataList
end

function s_CSM_CUI_CompendiumUIInformationSystem:GetTabItemDataListByIndex(ItemIndex)
  return self.TabItemDataList[ItemIndex]
end

function s_CSM_CUI_CompendiumUIInformationSystem:GetCurrSelectedItemIndex()
  return self.PrevSelectedItemIndex, self.CurrSelectedItemIndex
end

function s_CSM_CUI_CompendiumUIInformationSystem:SetCurrSelectedItemIndex(ItemIndex)
  self.PrevSelectedItemIndex = self.CurrSelectedItemIndex
  self.CurrSelectedItemIndex = ItemIndex
end

function s_CSM_CUI_CompendiumUIInformationSystem:ClearSelectedItemIndex()
  self.PrevSelectedItemIndex = nil
  self.CurrSelectedItemIndex = nil
end

function s_CSM_CUI_CompendiumUIInformationSystem:SetTitleTabItemFoldState(TitleItemIndex)
  self.TitleTabFoldStateRecord[TitleItemIndex] = not self.TitleTabFoldStateRecord[TitleItemIndex]
end

function s_CSM_CUI_CompendiumUIInformationSystem:GetTitleTabItemFoldState(TitleItemIndex)
  return self.TitleTabFoldStateRecord[TitleItemIndex]
end

function s_CSM_CUI_CompendiumUIInformationSystem:GetRegionWorldID(MapID)
  local WorldID = 100
  if self.P_MapData ~= nil then
    local MapData = self.P_MapData[MapID]
    WorldID = MapData and MapData.WorldID
  end
  return WorldID
end

function s_CSM_CUI_CompendiumUIInformationSystem:SetPriorityCompendiumID(CompendiumID)
  self.PriorityCompendiumID = CompendiumID
end

function s_CSM_CUI_CompendiumUIInformationSystem:GetPriorityCompendiumID()
  return self.PriorityCompendiumID
end

return s_CSM_CUI_CompendiumUIInformationSystem
