local StaminaExchangeItemEntry = require("Module/CommonSubModule/SubModule_StaminaExchangeUI/Entry/StaminaExchangeItemEntry")
local StaminaExchangeMoneyEntry = require("Module/CommonSubModule/SubModule_StaminaExchangeUI/Entry/StaminaExchangeMoneyEntry")
local json = require("Util/Json/dkjson")
local s_CSM_SEUI_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SEUI_Data:OnConstruct()
  self._proxy = nil
  self._entry_list = {}
  self._const_entry_list = _SP.SPUtil.MakeConst(self._entry_list)
  self._money_item_set = {}
  self._current_index = nil
end

function s_CSM_SEUI_Data:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CommonStamina,
    WidgetName = "UMG_StaminaExchangeUI_Popup"
  })
end

function s_CSM_SEUI_Data:OnUnInitialize()
  for _, entry in ipairs(self._entry_list) do
    entry:OnDestroy()
  end
  _SP.SPUtil.ResetTable(self._entry_list)
  _SP.SPUtil.ResetTable(self._money_item_set)
  self._current_index = nil
  self._proxy = nil
end

function s_CSM_SEUI_Data:OnSystemFunctionActive(Params, SystemFunctionType)
  if self:Parse(Params.ActiveParams.StaminaExchangeUI) then
    if self.bBagEntry then
      self.ParentSubModule:OpenWidget("UMG_StaminaExchangeUI_Redeem_Popup")
    else
      self.ParentSubModule:OpenWidget("UMG_StaminaExchangeUI_Popup")
    end
    if self.ParentSubModule.StaminaExchange ~= nil and nil ~= self.HandleProxy and nil ~= self._proxy then
      local buy_times_remain = {}
      local exchange_id_list = self._proxy:GetMoneyExchangeIDList()
      for _, exchange_id in ipairs(exchange_id_list) do
        local item_id = self.ParentSubModule.StaminaExchange:GetExchangeMoneyItemID(exchange_id)
        local remain_times = self.ParentSubModule.StaminaExchange:GetRemainExchangeCount(exchange_id)
        if nil ~= item_id and nil ~= remain_times then
          buy_times_remain[#buy_times_remain + 1] = {item_id = item_id, remain_times = remain_times}
        end
      end
      self.HandleProxy:SetTrackActiveParams({
        stamina_current = self._proxy:GetCurrentCount(),
        stamina_max = self._proxy:GetRecoverCapacity(),
        item_json = json.encode(buy_times_remain)
      })
    end
  else
    _SP.Logger.LogWarn("s_CSM_SEUI_Data:OnSystemFunctionActive: Parse params failed ! %s", _SP.TableToString(Params.ActiveParams, 3))
    self:ManualActiveFinish()
    self:TryExitSystem()
  end
end

function s_CSM_SEUI_Data:Parse(params)
  if nil == params then
    return false
  end
  local stamina_type = params.StaminaType
  if nil == stamina_type and type(params.IntArgs) == "table" then
    stamina_type = params.IntArgs[1]
  end
  if nil == stamina_type then
    _SP.Logger.LogWarn("s_CSM_SEUI_Data:Parse: StaminaType is nil")
    return false
  end
  local se = self.ParentSubModule:GetOtherSubModule("StaminaExchange")
  if nil == se then
    _SP.Logger.LogError("s_CSM_SEUI_Data:Parse: SubModule StaminaExchange not found")
    return false
  end
  local proxy = se:GetStaminaProxy(stamina_type)
  if nil == proxy then
    _SP.Logger.LogWarn("s_CSM_SEUI_Data:Parse: GetStaminaProxy failed for StaminaType = %s", tostring(stamina_type))
    return false
  end
  self._proxy = proxy
  _SP.SPUtil.ResetTable(self._entry_list)
  self.bBagEntry = not not params.BagEntry
  if self.bBagEntry then
    self._entry_list[#self._entry_list + 1] = StaminaExchangeItemEntry.New(self, params.ItemId)
    self._current_index = 1
    return true
  end
  local item_id_list = params.ItemIDList
  if nil == item_id_list then
    item_id_list = proxy:GetDisplayableRestoreItemIDList()
  end
  local exchange_id_list = params.ExchangeIDList
  if nil == exchange_id_list then
    exchange_id_list = proxy:GetMoneyExchangeIDList()
  end
  for _, item_id in ipairs(item_id_list) do
    self._entry_list[#self._entry_list + 1] = StaminaExchangeItemEntry.New(self, item_id)
  end
  for _, exchange_id in ipairs(exchange_id_list) do
    local MoneyEntry = StaminaExchangeMoneyEntry.New(self, exchange_id)
    self._entry_list[#self._entry_list + 1] = MoneyEntry
    local MoneyID = MoneyEntry:GetItemID()
    if not self._money_item_set[MoneyID] then
      self._money_item_set[MoneyID] = true
    end
  end
  return true
end

function s_CSM_SEUI_Data:ManualActiveFinish()
  if self.HandleProxy ~= nil then
    if nil ~= self.HandleProxy.SystemFunctionHandle then
      self.HandleProxy.SystemFunctionHandle:OnSystemFunctionActiveFinish()
    else
      _SP.Logger.LogError("s_CSM_SEUI_Data:ManualActiveFinish: self.HandleProxy.SystemFunctionHandle is nil !")
    end
  else
    _SP.Logger.LogError("s_CSM_SEUI_Data:ManualActiveFinish: self.HandleProxy is nil !")
  end
end

function s_CSM_SEUI_Data:TryExitSystem(track_close_type)
  self._track_close_type = track_close_type
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  else
    _SP.Logger.LogError("s_CSM_SEUI_Data:TryExitSystem: self.HandleProxy is nil !")
  end
end

function s_CSM_SEUI_Data:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy ~= nil then
    self.HandleProxy:SetTrackDeActiveParams({
      close_type = self._track_close_type or self.SubModuleConfig.TrackCloseType.ExitKey,
      selected_tab = self:IsMoneyExchangeStamina() and self.SubModuleConfig.TrackSelectedTab.Money or self.SubModuleConfig.TrackSelectedTab.Item
    })
  end
  if self.bBagEntry then
    self.ParentSubModule:CloseWidget("UMG_StaminaExchangeUI_Redeem_Popup")
  else
    self.ParentSubModule:CloseWidget("UMG_StaminaExchangeUI_Popup")
  end
end

function s_CSM_SEUI_Data:GetProxy()
  return self._proxy
end

function s_CSM_SEUI_Data:GetEntryList()
  return self._const_entry_list
end

function s_CSM_SEUI_Data:GetEntryCount()
  return #self._entry_list
end

function s_CSM_SEUI_Data:GetEntry(index)
  return self._const_entry_list[index]
end

function s_CSM_SEUI_Data:GetMoneyItemSet()
  return self._money_item_set
end

function s_CSM_SEUI_Data:SetCurSelectIndex(index)
  self._current_index = index
end

function s_CSM_SEUI_Data:GetCurSelectIndex()
  return self._current_index
end

function s_CSM_SEUI_Data:OnShowObtainItem(item)
  if item then
    local itemList = {}
    table.insert(itemList, {
      id = item.item_id,
      num = item.count
    })
    if #itemList > 0 then
      local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
      if nil ~= SystemFunctionController then
        SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", itemList, "ObtainItemsUI")
      end
    end
  end
end

function s_CSM_SEUI_Data:IsBagEntry()
  return self.bBagEntry
end

function s_CSM_SEUI_Data:CheckLimit(count)
  local proxy = self:GetProxy()
  if nil == proxy then
    _SP.Logger.LogError("s_CSM_SEUI_Data:CheckLimit: Proxy not found !")
    return false
  end
  local entry = self:GetEntry(self:GetCurSelectIndex())
  if nil == entry then
    _SP.Logger.LogError("s_CSM_SEUI_Data:CheckLimit: Entry not found by index = %s !", tostring(self:GetCurSelectIndex()))
    return false
  end
  local name = _SP.MultiLanguageManager:GetLanguageTransData(proxy:GetName())
  local max_count = entry:GetSingleExchangeMaxCount()
  if nil ~= max_count and count > max_count then
    return false
  end
  local remain_count = entry:GetRemainExchangeCount()
  if nil ~= remain_count and count > remain_count then
    self.ParentSubModule:ShowToastWidgetByID(1890000140)
    return false
  end
  local money_item_set = self:GetMoneyItemSet()
  if entry:GetCount() < entry:GetSingleCostCount() * count then
    if money_item_set[entry:GetItemID()] then
    end
    self.ParentSubModule:ShowToastWidgetByID(1890000139, nil, entry:GetName(), name)
    return false
  end
  if proxy:GetCurrentCount() + entry:GetSingleClaimCount() * count > proxy:GetMaxCount() then
    self.ParentSubModule:ShowToastWidgetByID(1890000138, nil, name)
    return false
  end
  return true
end

function s_CSM_SEUI_Data:IsMoneyExchangeStamina()
  local entry = self:GetEntry(self:GetCurSelectIndex())
  if nil == entry then
    _SP.Logger.LogError("s_CSM_SEUI_Data:IsMoneyExchangeStamina: Entry not found by index = %s !", tostring(self:GetCurSelectIndex()))
    return false
  end
  local money_item_set = self:GetMoneyItemSet()
  return money_item_set[entry:GetItemID()]
end

function s_CSM_SEUI_Data:GetCurrencyList()
  local resource_item_list = {}
  local proxy = self:GetProxy()
  if nil == proxy then
    return {}
  end
  table.insert(resource_item_list, {
    ItemID = proxy:GetItemID(),
    bShowAddButton = false
  })
  for i, v in pairs(self:GetMoneyItemSet()) do
    table.insert(resource_item_list, {ItemID = i, bShowAddButton = false})
  end
  return resource_item_list
end

return s_CSM_SEUI_Data
