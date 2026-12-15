local s_BW_UMBUI_UrbanMemoryViewSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_UMBUI_UrbanMemoryViewSystem:OnConstruct(waitingList)
end

function s_BW_UMBUI_UrbanMemoryViewSystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI,
    AudioID = 0,
    WidgetName = "UMG_UrbanMemoryUI_View_Main"
  })
  self:ReadBookTableData()
  self.UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if self.UrbanMemoryModule then
    self.BindBookID = self.UrbanMemoryModule:Register_Delegate_RefreshBookCollectionUI(self, self.OnDealWithBookReadEnd)
  end
  self.CurBookUIID = nil
end

function s_BW_UMBUI_UrbanMemoryViewSystem:OnUnInitialize()
  self.BookConfigMap = nil
  self.ItemIDToBookIDMap = nil
  if self.BindBookID then
    self.UrbanMemoryModule:UnRegister_Delegate_RefreshBookCollectionUI(self.BindBookID)
    self.BindBookID = nil
  end
  self.CurBookUIID = nil
  self.PlayerName = nil
end

function s_BW_UMBUI_UrbanMemoryViewSystem:HandleProxyIsValid()
  if self.SysFunctionActive then
    return true
  else
    return false
  end
end

function s_BW_UMBUI_UrbanMemoryViewSystem:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_BW_UMBUI_UrbanMemoryViewSystem:OnSystemFunctionActive(Params)
  if self.HandleProxy then
    self.HandleProxy:OnSystemFunctionActiveFinish()
  end
  local BooUIID = Params.ActiveParams.BookCollectionContentUI.BookUIID
  if nil ~= BooUIID then
    self.CurBookUIID = BooUIID
  else
    local ItemID = Params.ActiveParams.BookCollectionContentUI.ItemID
    if ItemID and self.ItemIDToBookIDMap[ItemID] and self.ItemIDToBookIDMap[ItemID][1] then
      self.CurBookUIID = self.ItemIDToBookIDMap[ItemID][1]
    end
    self:TrackDataReport_BookCollectionRead()
  end
  self.SysFunctionActive = true
  local UMG_UrbanMemoryUI_View_Main = self.ViewModel:GetWidgetLuaObject("UMG_UrbanMemoryUI_View_Main")
  if UMG_UrbanMemoryUI_View_Main then
    UMG_UrbanMemoryUI_View_Main:InitView(true)
  end
  if self.UrbanMemoryModule then
    self.UrbanMemoryModule:Send_CS_URBAN_MEMORY_READ_BOOK_REQUEST_Req(self.CurBookUIID)
  end
end

function s_BW_UMBUI_UrbanMemoryViewSystem:OnSystemFunctionDeActive(Params)
  self.SysFunctionActive = false
  self.CurBookUIID = nil
  self.ViewModel:CloseWidget("UMG_UrbanMemoryUI_View_Main")
end

function s_BW_UMBUI_UrbanMemoryViewSystem:ExitUI()
  self.SysFunctionActive = false
  self.CurBookUIID = nil
  self.ViewModel:CloseWidget("UMG_UrbanMemoryUI_View_Main")
end

function s_BW_UMBUI_UrbanMemoryViewSystem:OnDealWithBookReadEnd(book_item_id)
  _SP.Logger.LogFormat("s_BW_UMBUI_UrbanMemoryViewSystem:OnDealWithBookReadEnd book_item_id: %d", book_item_id)
end

function s_BW_UMBUI_UrbanMemoryViewSystem:GetCurBookUIConfig()
  if not self.CurBookUIID then
    _SP.Logger.LogError("s_BW_UMBUI_UrbanMemoryViewSystem:GetCurBookUIConfig CurBookUIID is nil")
    return nil
  end
  return self.BookConfigMap[self.CurBookUIID]
end

function s_BW_UMBUI_UrbanMemoryViewSystem:ReadBookTableData()
  local BookContextTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookContentTable)
  local BookImageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookImageGroupTable)
  local BookTextGroup = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookTextGroupTable)
  if not BookContextTable then
    _SP.Logger.LogCfgError("C_CollectionBookTextGroupTable", nil, nil, "s_BW_UMBUI_UrbanMemoryViewSystem:ReadBookTableData BookContextTable is nil")
    return
  end
  if not BookImageTable then
    _SP.Logger.LogWarn("s_BW_UMBUI_UrbanMemoryViewSystem:ReadBookTableData BookImageTable is nil")
    return
  end
  if not BookTextGroup then
    _SP.Logger.LogWarn("s_BW_UMBUI_UrbanMemoryViewSystem:ReadBookTableData BookTextGroup is nil")
    return
  end
  self.BookConfigMap = {}
  self.ItemIDToBookIDMap = {}
  for ID, BookInfo in pairs(BookContextTable) do
    self.BookConfigMap[ID] = {}
    self.BookConfigMap[ID].BookUIID = ID
    self.BookConfigMap[ID].BookUIType = BookInfo.BookUIType
    self.BookConfigMap[ID].BookTextGroup = {}
    for _, TextID in pairs(BookInfo.BookTextGroup) do
      if BookTextGroup[TextID] then
        local Position = BookTextGroup[TextID].BookTextPositionID
        self.BookConfigMap[ID].BookTextGroup[Position] = BookTextGroup[TextID].BookTextID
      end
    end
    self.BookConfigMap[ID].BookImageGroup = {}
    for _, ImageID in pairs(BookInfo.BookPictureGroup) do
      if BookImageTable[ImageID] then
        table.insert(self.BookConfigMap[ID].BookImageGroup, BookImageTable[ImageID])
      end
    end
    if BookInfo.ItemID then
      local ItemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, BookInfo.ItemID)
      local ItemType
      if ItemConfig then
        self.BookConfigMap[ID].Quality = ItemConfig.Rare or _SP.DataManager.DataEnumTypeConfig.ItemRare.White
        local ItemTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTypeTable, ItemConfig.ShowType)
        if ItemTypeConfig then
          ItemType = ItemTypeConfig.ItemType
        end
      else
        self.BookConfigMap[ID].Quality = _SP.DataManager.DataEnumTypeConfig.ItemRare.White
      end
      self.ItemIDToBookIDMap[BookInfo.ItemID] = {ID, ItemType}
    else
      self.BookConfigMap[ID].Quality = _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple
    end
  end
end

function s_BW_UMBUI_UrbanMemoryViewSystem:OpenBookUIByBookUIID(InBookUIID)
  if nil ~= InBookUIID then
    if self.UrbanMemoryModule then
      _SP.Logger.LogFormat("s_BW_UMBUI_UrbanMemoryViewSystem:OpenBookUIByBookUIID self.CurBookUIID: %d", InBookUIID)
      self.CurBookUIID = InBookUIID
      local UMG_UrbanMemoryUI_View_Main = self.ViewModel:GetWidgetLuaObject("UMG_UrbanMemoryUI_View_Main")
      if UMG_UrbanMemoryUI_View_Main then
        UMG_UrbanMemoryUI_View_Main:InitView(false)
        self.UrbanMemoryModule:Send_CS_URBAN_MEMORY_READ_BOOK_REQUEST_Req(self.CurBookUIID)
        return true
      else
        return false
      end
    else
      return false
    end
  else
    return false
  end
end

function s_BW_UMBUI_UrbanMemoryViewSystem:GetPlayerName()
  if not self.PlayerName then
    local PlayerInfo = _SP.NetWork:GetPlayerInfo()
    self.PlayerName = PlayerInfo and PlayerInfo.role_name or "Player"
  end
  return self.PlayerName
end

function s_BW_UMBUI_UrbanMemoryViewSystem:TrackDataReport_BookCollectionRead()
  if not self.CurBookUIID then
    _SP.Logger.LogWarn("s_BW_UMBUI_UrbanMemoryViewSystem:TrackDataReport_BookCollectionRead - self.CurBookUIID is nil ")
    return
  end
  local BookContextTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookContentTable)
  if BookContextTable and BookContextTable[self.CurBookUIID] then
    local ItemID = BookContextTable[self.CurBookUIID].ItemID
    if ItemID then
      local event_data = {}
      event_data.book_ui_id = tonumber(self.CurBookUIID)
      event_data.item_id = tonumber(ItemID)
      local config = _SP.TrackSystem.Config
      _SP.Logger.LogFormat("s_BW_UM_ObserveCollection:TrackDataReport_BookCollectionRead - item_id: %d - book_ui_id: %d", event_data.item_id, event_data.book_ui_id)
      _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.UrbanMemory, config.SubCategoryType.Book_Collection_Read, event_data)
    else
      _SP.Logger.LogWarn("s_BW_UMBUI_UrbanMemoryViewSystem:TrackDataReport_BookCollectionRead - ItemID is nil - CurBookUIID: %d ", self.CurBookUIID)
    end
  else
    _SP.Logger.LogWarn("s_BW_UMBUI_UrbanMemoryViewSystem:TrackDataReport_BookCollectionRead - C_CollectionBookContentTable is nil - CurBookUIID: %d ", self.CurBookUIID)
  end
end

return s_BW_UMBUI_UrbanMemoryViewSystem
