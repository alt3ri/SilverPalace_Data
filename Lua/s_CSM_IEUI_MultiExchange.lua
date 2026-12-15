local s_CSM_IEUI_MultiExchange = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IEUI_MultiExchange:OnConstruct(waitingList)
  self._item_exchange_entries = nil
  self._display_data = nil
end

function s_CSM_IEUI_MultiExchange:OnInitialize(waitingList)
end

function s_CSM_IEUI_MultiExchange:OnInitializeNetworkData(waitingList)
end

function s_CSM_IEUI_MultiExchange:OnActive()
end

function s_CSM_IEUI_MultiExchange:OnClear(waitingList)
  self._item_exchange_entries = nil
  self._display_data = nil
end

function s_CSM_IEUI_MultiExchange:OnUnInitialize()
  self._item_exchange_entries = nil
  self._display_data = nil
end

function s_CSM_IEUI_MultiExchange:OnSystemFunctionActive(Params)
  local ParamData = Params and Params.ActiveParams and Params.ActiveParams.Multi or nil
  if nil == ParamData then
    self._item_exchange_entries = {}
    self._display_data = {}
    _SP.Logger.LogWarn("s_CSM_IEUI_MultiExchange:OnSystemFunctionActive: ItemExchangeEntries is empty")
    self.ParentSubModule:OnSystemFunctionActiveFinish()
    self.ParentSubModule:TryExitSystem()
    return
  end
  self._item_exchange_entries = ParamData.ItemExchangeEntries
  self._display_data = self:_BuildShowTypeDisplayData(self._item_exchange_entries)
  _SP.Logger.LogWithGFrameNumber("s_CSM_IEUI_MultiExchange:OnSystemFunctionActive: Multi widget asset is not ready")
  local controller = self.ParentSubModule:GetWidgetLuaObject("UMG_ItemExchangeUI_Popup")
  if nil == controller then
    _SP.Logger.LogError("s_CSM_IEUI_SingleExchange:OnSystemFunctionActive: widget is nil")
    self.ParentSubModule:OnSystemFunctionActiveFinish()
    self.ParentSubModule:TryExitSystem()
    return
  end
  controller:InitData(self._display_data, ParamData.CanExchange, ParamData.LuaObj, ParamData.LuaFunc)
  self.ParentSubModule:OnSystemFunctionActiveFinish()
end

function s_CSM_IEUI_MultiExchange:OnSystemFunctionDeActive()
  self.ParentSubModule:CloseWidget("UMG_ItemExchangeUI_Popup")
end

function s_CSM_IEUI_MultiExchange.ShowTypeSorter(left, right)
  return left < right
end

function s_CSM_IEUI_MultiExchange:_GetCurrentItemCount(item_id, current_count_map)
  local current_count = current_count_map[item_id]
  if nil == current_count then
    local player_detail_data_module = self.ParentSubModule.PlayerDetailDataModule
    current_count = player_detail_data_module and player_detail_data_module:GetItemCount(item_id) or 0
    current_count_map[item_id] = current_count
  end
  return current_count
end

function s_CSM_IEUI_MultiExchange:_AppendDisplayItemData(item_data_list, item_id, current_count, required_count)
  for _, item_data in ipairs(item_data_list) do
    if item_data.ItemID == item_id then
      item_data.RequiredCount = item_data.RequiredCount + required_count
      return
    end
  end
  item_data_list[#item_data_list + 1] = {
    ItemID = item_id,
    CurrentCount = current_count,
    RequiredCount = required_count
  }
end

function s_CSM_IEUI_MultiExchange:_BuildShowTypeDisplayData(entries)
  local display_row_map = {}
  local show_type_list = {}
  if type(entries) ~= "table" then
    return {}
  end
  local item_table_reader = self.ParentSubModule.ItemTableReaderModule
  local current_count_map = {}
  for _, entry in ipairs(entries) do
    local item_data = item_table_reader and item_table_reader:GetItemInfoById(entry.TargetItemID) or nil
    local show_type = tonumber(item_data and item_data.ShowType) or 0
    local display_row = display_row_map[show_type]
    if nil == display_row then
      display_row = {
        SourceItemDataList = {},
        TargetItemDataList = {}
      }
      display_row_map[show_type] = display_row
      show_type_list[#show_type_list + 1] = show_type
    end
    local source_current_count = self:_GetCurrentItemCount(entry.SourceItemID, current_count_map)
    local target_current_count = self:_GetCurrentItemCount(entry.TargetItemID, current_count_map)
    self:_AppendDisplayItemData(display_row.SourceItemDataList, entry.SourceItemID, source_current_count, entry.SourceItemCount)
    self:_AppendDisplayItemData(display_row.TargetItemDataList, entry.TargetItemID, target_current_count, entry.TargetItemCount)
  end
  table.sort(show_type_list, s_CSM_IEUI_MultiExchange.ShowTypeSorter)
  local display_data = {}
  for _, show_type in ipairs(show_type_list) do
    display_data[#display_data + 1] = display_row_map[show_type]
  end
  return display_data
end

function s_CSM_IEUI_MultiExchange:GetDisplayData()
  return self._display_data
end

function s_CSM_IEUI_MultiExchange:OnConfirm()
  if self._item_exchange_entries == nil then
    _SP.Logger.LogError("s_CSM_IEUI_MultiExchange:OnConfirm: Item exchange entries not found !")
    return false
  end
  if nil == self.ParentSubModule.ItemExchangeModule then
    _SP.Logger.LogError("s_CSM_IEUI_MultiExchange:OnConfirm: Item exchange module not found !")
    return false
  end
  return self.ParentSubModule.ItemExchangeModule:ExecuteItemExchangePlan(self._item_exchange_entries)
end

function s_CSM_IEUI_MultiExchange:OnCancel()
  return self.ParentSubModule:TryExitSystem()
end

return s_CSM_IEUI_MultiExchange
