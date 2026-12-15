local c_UMG_StaminaExchangeUI_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StaminaExchangeUI_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Deailt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Deailt_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Deailt_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Current_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_NextTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_FullyTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EnergyFull_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._data_system = self:GetSubModuleSystem("Data")
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Popup:OnInitialize PopupModule is nil!")
    return
  end
end

function c_UMG_StaminaExchangeUI_Popup:OnUnInitialize()
  self.PopupModule = nil
  self._stamina_icon_texture = nil
end

function c_UMG_StaminaExchangeUI_Popup:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1000002012)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1000002001)
  local proxy = self._data_system:GetProxy()
  if nil ~= proxy then
    self._stamina_changed_handle = proxy:RegisterChangedDelegate(self, self._OnStaminaChanged)
    local name = _SP.MultiLanguageManager:GetLanguageTransData(proxy:GetName())
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1890000134, nil, name)
    self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1890000135, nil, name)
  end
  self:_RegisterEntryList()
  self:_SelectEntry(1)
  self:_StartCountdown()
  self:UpdateCurrencyList()
end

function c_UMG_StaminaExchangeUI_Popup:OnHidden()
  local proxy = self._data_system:GetProxy()
  if nil ~= proxy and nil ~= self._stamina_changed_handle then
    proxy:UnRegisterChangedDelegate(self._stamina_changed_handle)
    self._stamina_changed_handle = nil
  end
  self:_StopCountdown()
  self:_UnRegisterEntryList()
end

function c_UMG_StaminaExchangeUI_Popup:UpdateCurrencyList()
  local moneylist = self._data_system:GetCurrencyList()
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if not TopInfoController then
    return
  end
  TopInfoController:SetCurrencyInfoList(moneylist)
end

function c_UMG_StaminaExchangeUI_Popup:_OnStaminaChanged(stamina_current, stamina_before)
  self:_UpdateEntrySelection(self._data_system:GetCurSelectIndex())
  self:_UpdateCountdown()
  if self._data_system:IsMoneyExchangeStamina() then
    local proxy = self._data_system:GetProxy()
    if nil == proxy then
      return
    end
    local item = {
      item_id = proxy:GetItemID(),
      count = stamina_current - stamina_before
    }
    self._data_system:OnShowObtainItem(item)
  end
end

function c_UMG_StaminaExchangeUI_Popup:_RegisterEntryList()
  if self._entry_initialized_delegate_id == nil then
    self._entry_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self._OnEntryInitialized)
  end
  if nil == self._entry_released_delegate_id then
    self._entry_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self._OnEntryReleased)
  end
  if nil == self._entry_click_delegate_map then
    self._entry_click_delegate_map = {}
  end
  if nil == self._entry_item_delegate_map then
    self._entry_item_delegate_map = {}
  end
  if nil == self._entry_item_changed_delegate_map then
    self._entry_item_changed_delegate_map = {}
  end
end

function c_UMG_StaminaExchangeUI_Popup:_SelectEntry(index)
  if nil == index or index < 1 or index > self._data_system:GetEntryCount() or self._data_system:GetCurSelectIndex() == index then
    return
  end
  local old_index = self._data_system:GetCurSelectIndex()
  self._data_system:SetCurSelectIndex(index)
  if nil == old_index then
    self:_UpdateEntryList()
  else
    self:_UpdateEntrySelection(old_index)
    self:_UpdateEntrySelection(index)
  end
  self:_UpdateBtnDisable(index)
end

function c_UMG_StaminaExchangeUI_Popup:_UpdateBtnDisable(index)
  local entry = self._data_system:GetEntry(index)
  if nil == entry then
    return
  end
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisable(entry:GetCount() < entry:GetSingleCostCount())
end

function c_UMG_StaminaExchangeUI_Popup:_UpdateEntryItem(index)
  local widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(index - 1)
  if nil == widget then
    return
  end
  local entry = self._data_system:GetEntry(index)
  if nil == entry then
    return
  end
  if nil ~= self._entry_item_delegate_map[index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self._entry_item_delegate_map[index])
  end
  local controller_id = self.ControllerID
  local tag_group
  local Count = entry:GetCount()
  self._entry_item_delegate_map[index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(controller_id, widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, entry:GetItemID(), tostring(Count), tag_group, true)
  local ItemText = ""
  if Count >= entry:GetSingleCostCount() then
    ItemText = tostring(Count)
  else
    ItemText = "<CommonItemSmallWarn>" .. tostring(Count) .. "</>"
  end
  widget.ItemContent.Txt_Num:SetText(ItemText)
  self:_UpdateBtnDisable(self._data_system:GetCurSelectIndex())
end

function c_UMG_StaminaExchangeUI_Popup:_UpdateEntrySelection(index)
  local widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(index - 1)
  if nil == widget then
    return
  end
  local entry = self._data_system:GetEntry(index)
  if nil == entry then
    return
  end
  local proxy = self._data_system:GetProxy()
  if nil ~= proxy and self._data_system:GetCurSelectIndex() == index then
    local count = 1
    self:SetWidgetLuaBindingLocalizedText("Text_Deailt_Text", 1890000136, nil, entry:GetSingleCostCount() * count, entry:GetName(), entry:GetSingleClaimCount() * count, _SP.MultiLanguageManager:GetLanguageTransData(proxy:GetName()))
    self:SetWidgetLuaBindingValue("Text_Deailt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local remain_count = entry:GetRemainExchangeCount()
    if nil ~= remain_count then
      self:SetWidgetLuaBindingLocalizedText("Text_Deailt_1_Text", 1890000137, nil, remain_count)
      self:SetWidgetLuaBindingValue("Text_Deailt_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("Text_Deailt_1_Visibility", UE.ESlateVisibility.Collapsed)
    end
    widget:WBPSetSElect(true)
  else
    widget:WBPSetSElect(false)
  end
end

function c_UMG_StaminaExchangeUI_Popup:_UpdateEntryList()
  self.WidgetBP.UniFallView_Item:BP_ResetItems(self._data_system:GetEntryCount())
end

function c_UMG_StaminaExchangeUI_Popup:_UnRegisterEntryList()
  if self._entry_initialized_delegate_id ~= nil then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._entry_initialized_delegate_id)
    self._entry_initialized_delegate_id = nil
  end
  if nil ~= self._entry_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._entry_released_delegate_id)
    self._entry_released_delegate_id = nil
  end
  if nil ~= self._entry_click_delegate_map then
    for _, delegate_id in pairs(self._entry_click_delegate_map) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegate_id)
    end
    self._entry_click_delegate_map = nil
  end
  if nil ~= self._entry_item_delegate_map then
    for _, delegate_id in pairs(self._entry_item_delegate_map) do
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(delegate_id)
    end
    self._entry_item_delegate_map = nil
  end
  if nil ~= self._entry_item_changed_delegate_map then
    local entry_list = self._data_system:GetEntryList()
    for index, entry in ipairs(entry_list) do
      local bind_id = self._entry_item_changed_delegate_map[index]
      if nil ~= bind_id then
        entry:UnRegisterCountChangedDelegate(bind_id)
      end
    end
    self._entry_item_changed_delegate_map = nil
  end
end

function c_UMG_StaminaExchangeUI_Popup:_OnEntryInitialized(delegate_id, index, widget)
  index = index + 1
  local entry = self._data_system:GetEntry(index)
  if nil == entry then
    return
  end
  if nil ~= self._entry_click_delegate_map[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._entry_click_delegate_map[index])
  end
  self._entry_click_delegate_map[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_ClickArea.OnClicked, self, self._OnEntryClicked, index)
  if nil == self._entry_item_changed_delegate_map[index] then
    self._entry_item_changed_delegate_map[index] = entry:RegisterCountChangedDelegate(self, self._UpdateEntryItem, index)
  end
  self:_UpdateEntryItem(index)
  self:_UpdateEntrySelection(index)
end

function c_UMG_StaminaExchangeUI_Popup:_OnEntryClicked(delegate_id, index)
  self:_SelectEntry(index)
end

function c_UMG_StaminaExchangeUI_Popup:_OnEntryReleased(delegate_id, index, widget)
  index = index + 1
  if self._entry_click_delegate_map[index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._entry_click_delegate_map[index])
    self._entry_click_delegate_map[index] = nil
  end
  if nil ~= self._entry_item_delegate_map[index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self._entry_item_delegate_map[index])
    self._entry_item_delegate_map[index] = nil
  end
  if nil ~= self._entry_item_changed_delegate_map[index] then
    local entry = self._data_system:GetEntry(index)
    if nil ~= entry then
      entry:UnRegisterCountChangedDelegate(self._entry_item_changed_delegate_map[index])
    end
    self._entry_item_changed_delegate_map[index] = nil
  end
end

function c_UMG_StaminaExchangeUI_Popup:_StartCountdown()
  if self._countdown_timer == nil then
    self._countdown_timer = _SP.DeclarationUtil:LuaTimerEvent()
    self._countdown_timer:Bind(self, self._UpdateCountdown)
  end
  if self._countdown_timer ~= nil then
    self._countdown_timer:Start(true, 1)
  end
  if nil == self._countdown_tick_handle then
    self._countdown_tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._TickCountdown)
  end
  self:_UpdateCountdown()
end

function c_UMG_StaminaExchangeUI_Popup:_StopCountdown()
  if self._countdown_timer ~= nil then
    self._countdown_timer:Reset()
  end
  if nil ~= self._countdown_tick_handle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._countdown_tick_handle)
    self._countdown_tick_handle = nil
  end
end

function c_UMG_StaminaExchangeUI_Popup:_TickCountdown(delta_time)
  self._countdown_timer:TickEvent(delta_time)
end

function c_UMG_StaminaExchangeUI_Popup:_FormatCountdown(secs)
  secs = math.floor(secs)
  local h = math.floor(secs / 3600)
  local m = math.floor(secs % 3600 / 60)
  local s = secs % 60
  return string.format("%02d:%02d:%02d", h, m, s)
end

function c_UMG_StaminaExchangeUI_Popup:_UpdateCountdown()
  local proxy = self._data_system:GetProxy()
  if nil == proxy then
    return
  end
  local count = proxy:GetCurrentCount()
  local recover_capacity = proxy:GetRecoverCapacity()
  if count >= recover_capacity then
    self:SetWidgetLuaBindingValue("Text_EnergyFull_Text", _SP.MultiLanguageManager:GetLanguageTransData(1010700179))
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Current_ActiveWidgetIndex", 1)
    return
  end
  local now_secs = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local recover_secs = proxy:GetRecoverSeconds()
  local recover_full_timestamp = proxy:GetRecoverFullTimestamp()
  if nil == now_secs or 0 == recover_secs or recover_secs == math.huge or 0 == recover_full_timestamp or recover_full_timestamp == math.huge or now_secs >= recover_full_timestamp then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Current_ActiveWidgetIndex", 1)
    return
  end
  local full_secs = recover_full_timestamp - now_secs
  local next_secs = full_secs % recover_secs
  self:SetWidgetLuaBindingValue("Text_Time_Text", _SP.MultiLanguageManager:GetLanguageTransData(1010700002))
  self:SetWidgetLuaBindingValue("Text_NextTime_Text", self:_FormatCountdown(next_secs))
  self:SetWidgetLuaBindingValue("Text_Time_1_Text", _SP.MultiLanguageManager:GetLanguageTransData(1010700003))
  self:SetWidgetLuaBindingValue("Text_FullyTime_Text", self:_FormatCountdown(full_secs))
  if 0 ~= self.WidgetBP.WidgetSwitcher_Current:GetActiveWidgetIndex() then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Current_ActiveWidgetIndex", 0)
  end
end

function c_UMG_StaminaExchangeUI_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local entry = self._data_system:GetEntry(self._data_system:GetCurSelectIndex())
  if nil == entry then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent: Entry not found by index = %s !", tostring(self._data_system:GetCurSelectIndex()))
    return
  end
  local proxy = self._data_system:GetProxy()
  if nil == proxy then
    _SP.Logger.LogWarn("c_UMG_StaminaExchangeUI_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent: proxy is nil!")
    return
  end
  if self._data_system:CheckLimit(1) then
    if self._data_system:IsMoneyExchangeStamina() then
      local count = 1
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182)
      args.content = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1890000136), entry:GetSingleCostCount() * count, entry:GetName(), entry:GetSingleClaimCount() * count, _SP.MultiLanguageManager:GetLanguageTransData(proxy:GetName()))
      
      function args.confirmCallBack()
        entry:ExecuteExchange(count)
      end
      
      function args.cancelCallBack()
      end
      
      args.luaObject = self
      self.PopupModule:OnOpenDialog(args)
    else
      self.ViewModel:OpenWidget("UMG_StaminaExchangeUI_Redeem_Popup")
    end
  end
end

function c_UMG_StaminaExchangeUI_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self._data_system:TryExitSystem(self.ParentSubModule.SubModuleConfig.TrackCloseType.ButtonClick)
end

function c_UMG_StaminaExchangeUI_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self._data_system:TryExitSystem(self.ParentSubModule.SubModuleConfig.TrackCloseType.ButtonClick)
end

function c_UMG_StaminaExchangeUI_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self._data_system:TryExitSystem(self.ParentSubModule.SubModuleConfig.TrackCloseType.ButtonClick)
end

return c_UMG_StaminaExchangeUI_Popup
