local s_CSM_CUI_CompendiumUIBookSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CUI_CompendiumUIBookSystem:OnConstruct(waitingList)
end

function s_CSM_CUI_CompendiumUIBookSystem:OnInitialize(waitingList)
  self.BookDataList = {}
  self.CompendiumID2BookIndex = {}
  self.C_CollectionBookContent = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookContentTable)
  self.C_CollectionBookImageGroup = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookImageGroupTable)
  self.C_CollectionBookTextGroup = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookTextGroupTable)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  end
  self.CompendiumModule = self:GetOtherSubModule("Compendium")
  self.PrevSelectedBookIndex = -1
  self.CurrSelectedBookIndex = -1
  self.MaxTextGroupLen = 3
  self:BuildBookDataList()
end

function s_CSM_CUI_CompendiumUIBookSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CUI_CompendiumUIBookSystem:OnActive()
end

function s_CSM_CUI_CompendiumUIBookSystem:OnClear(waitingList)
end

function s_CSM_CUI_CompendiumUIBookSystem:OnUnInitialize()
end

function s_CSM_CUI_CompendiumUIBookSystem:BuildBookDataList()
  local BookDataList = {}
  local CompendiumID2BookIndex = {}
  if self.CompendiumModule then
    local EntryDataList = self.CompendiumModule:GetCompendiumDataListByType(_SP.DataManager.DataEnumTypeConfig.CompendiumType.Book)
    for index, entryData in pairs(EntryDataList) do
      local BookCollectionContent = self:GetBookCollectionContentByItemID(entryData.ContentIds[1])
      if _SP.SPUtil.CountTableNum(BookCollectionContent) > 0 then
        self:AddBookImagePath(BookCollectionContent)
        self:AddBookTextPosition2IDMap(BookCollectionContent)
        self:AddBookItemTitle(BookCollectionContent)
        self:AddRelatedCompendiumEntryData(entryData.RelatedCompendiumIDs, BookCollectionContent)
        BookDataList[index] = BookCollectionContent
        BookDataList[index].EntryData = entryData
        CompendiumID2BookIndex[entryData.CompendiumID] = index
      end
    end
  end
  self.BookDataList = BookDataList
  self.CompendiumID2BookIndex = CompendiumID2BookIndex
end

function s_CSM_CUI_CompendiumUIBookSystem:GetBookDataList()
  return self.BookDataList
end

function s_CSM_CUI_CompendiumUIBookSystem:GetCurrentBookData()
  return self.BookDataList[self.CurrSelectedBookIndex]
end

function s_CSM_CUI_CompendiumUIBookSystem:GetCompendiumID2BookIndex()
  return self.CompendiumID2BookIndex
end

function s_CSM_CUI_CompendiumUIBookSystem:AddBookTextPosition2IDMap(BookCollectionContent)
  for _, id in pairs(BookCollectionContent.BookTextGroup) do
    local TextGroupTableRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CollectionBookTextGroupTable, id)
    if TextGroupTableRowData then
      local TextPosition = self.SubModuleConfig.TextPositionMap[TextGroupTableRowData.BookTextPositionID]
      if TextPosition then
        BookCollectionContent[TextPosition] = TextGroupTableRowData.BookTextID
      end
    end
  end
end

function s_CSM_CUI_CompendiumUIBookSystem:AddBookItemTitle(BookCollectionContent)
  local ItemTitle = BookCollectionContent.Title
  if not BookCollectionContent.Title then
    local ItemTableReader = self:GetItemTableReader()
    if ItemTableReader then
      local ItemData = ItemTableReader:GetItemInfoById(BookCollectionContent.ItemID)
      if ItemData and ItemData.Name then
        ItemTitle = ItemData.Name
      end
    end
  end
  BookCollectionContent.ItemTitle = ItemTitle
end

function s_CSM_CUI_CompendiumUIBookSystem:AddRelatedCompendiumEntryData(RelatedCompendiumIDs, BookCollectionContent)
  BookCollectionContent.RelatedEntryDataList = {}
  for index, relatedID in pairs(RelatedCompendiumIDs) do
    local RelatedEntryData = _SP.SPUtil.clone(self.CompendiumModule:FindCompendiumEntryData(relatedID))
    local RelatedCompendiumType = RelatedEntryData.CompendiumType
    if RelatedCompendiumType == _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book then
      local TableData = _SP.SPUtil.clone(self:GetBookCollectionContentByItemID(RelatedEntryData.ContentIds[1]))
      if TableData then
        self:AddBookTextPosition2IDMap(TableData)
        self:AddBookItemTitle(TableData)
      end
      RelatedEntryData.TableData = TableData
    elseif RelatedCompendiumType == _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation then
      local C_ObserveBoard = _SP.SPUtil.clone(_SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ObserveboardTable, RelatedEntryData.ContentIds[1])) or {}
      RelatedEntryData.TableData = C_ObserveBoard
    end
    table.insert(BookCollectionContent.RelatedEntryDataList, index, RelatedEntryData)
  end
end

function s_CSM_CUI_CompendiumUIBookSystem:AddBookImagePath(BookCollectionContent)
  for _, id in pairs(BookCollectionContent.BookPictureGroup) do
    local ImageGroupTableRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CollectionBookImageGroupTable, id)
    BookCollectionContent.ImagePath = ImageGroupTableRowData.BookImagePath
  end
end

function s_CSM_CUI_CompendiumUIBookSystem:GetBookCollectionContentByItemID(ItemID)
  local BookCollectContent
  if self.C_CollectionBookContent and ItemID then
    for _, data in pairs(self.C_CollectionBookContent) do
      if data.ItemID == ItemID then
        BookCollectContent = _SP.DeepCopyTable(data, {})
        break
      end
    end
  end
  return BookCollectContent
end

function s_CSM_CUI_CompendiumUIBookSystem:SetSelectedBookIndex(Index)
  self.PrevSelectedBookIndex = self.CurrSelectedBookIndex
  self.CurrSelectedBookIndex = Index
end

function s_CSM_CUI_CompendiumUIBookSystem:GetSelectedBookIndex()
  return self.PrevSelectedBookIndex, self.CurrSelectedBookIndex
end

function s_CSM_CUI_CompendiumUIBookSystem:ClearSelectedBookIndex()
  self.PrevSelectedBookIndex = -1
  self.CurrSelectedBookIndex = -1
end

function s_CSM_CUI_CompendiumUIBookSystem:GetItemTableReader()
  if not self.ItemTableReader then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    end
  end
  return self.ItemTableReader
end

function s_CSM_CUI_CompendiumUIBookSystem:JumpToRelatedCompendium(CompendiumID, CompendiumType)
  local SystemFunctionTypeList = self.SubModuleConfig.SystemTypeList[CompendiumType] and {
    self.SubModuleConfig.SystemTypeList[CompendiumType]
  } or nil
  if SystemFunctionTypeList then
  end
end

return s_CSM_CUI_CompendiumUIBookSystem
