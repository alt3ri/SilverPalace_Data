local c_UMG_StaminaExchangeUI_Redeem_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StaminaExchangeUI_Redeem_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Stabilizer_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Energy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeQuantity_Num_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._data_system = self:GetSubModuleSystem("Data")
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:OnInitialize PopupModule is nil!")
    return
  end
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:OnUnInitialize()
  self.PopupModule = nil
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1000002012)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1000002001)
  local proxy = self._data_system:GetProxy()
  if nil ~= proxy then
    self._stamina_changed_handle = proxy:RegisterChangedDelegate(self, self._OnStaminaChanged)
    local name = _SP.MultiLanguageManager:GetLanguageTransData(proxy:GetName())
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1890000134, nil, name)
  end
  self.count = 1
  self.maxCount = 1
  self._curitem_delegate = nil
  self._staminaitem_delegate = nil
  self:_UpdateMaxNum()
  self:_InitItem()
  self:_UpdateNum()
  self:_InitSlider()
  self:UpdateCurrencyList()
  self.WidgetBP.UMG_Common_ChangeQuantity.TextNum1:SetText("1")
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:OnHidden()
  local proxy = self._data_system:GetProxy()
  if nil ~= proxy and nil ~= self._stamina_changed_handle then
    proxy:UnRegisterChangedDelegate(self._stamina_changed_handle)
    self._stamina_changed_handle = nil
  end
  self:_UnRegisterEntryList()
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_UnRegisterEntryList()
  if self._curitem_delegate ~= nil then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self._curitem_delegate)
    self._curitem_delegate = nil
  end
  if nil ~= self._staminaitem_delegate then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self._staminaitem_delegate)
    self._staminaitem_delegate = nil
  end
  if nil ~= self._curitem_click_delegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._curitem_click_delegate)
    self._curitem_click_delegate = nil
  end
  if nil ~= self._staminaitem_click_delegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._staminaitem_click_delegate)
    self._staminaitem_click_delegate = nil
  end
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:UpdateCurrencyList()
  local proxy = self._data_system:GetProxy()
  if nil == proxy then
    return
  end
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if not TopInfoController then
    return
  end
  TopInfoController:SetCurrencyInfoList({
    {
      ItemID = proxy:GetItemID(),
      bShowAddButton = false
    }
  })
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_OnStaminaChanged(stamina_current, stamina_before)
  local proxy = self._data_system:GetProxy()
  if nil == proxy then
    return
  end
  local item = {
    item_id = proxy:GetItemID(),
    count = stamina_current - stamina_before
  }
  self:CloseSelfWidget()
  self._data_system:OnShowObtainItem(item)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_InitItem()
  local proxy = self._data_system:GetProxy()
  if nil == proxy then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:_InitItem: proxy nil")
    return
  end
  local entry = self._data_system:GetEntry(self._data_system:GetCurSelectIndex())
  if nil == entry then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:_InitItem: entry nil")
    return
  end
  local stamina_id = proxy:GetItemID()
  if not stamina_id then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:_InitItem: stamina_id nil")
    return
  end
  local controller_id = self.ControllerID
  local tag_group
  self._curitem_delegate = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(controller_id, self.WidgetBP.StabilizerItem, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, entry:GetItemID(), tostring(self.count), tag_group, true)
  self._staminaitem_delegate = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(controller_id, self.WidgetBP.EnergyItem, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, stamina_id, tostring(entry:GetSingleClaimCount() * self.count), tag_group, true)
  self._curitem_click_delegate = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.StabilizerItem.Btn_ClickArea.OnClicked, self, self._OnEntryClicked, 1)
  self._staminaitem_click_delegate = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.EnergyItem.Btn_ClickArea.OnClicked, self, self._OnEntryClicked, 2)
  self:SetWidgetLuaBindingValue("Text_Stabilizer_Text", entry:GetName())
  self:SetWidgetLuaBindingValue("Text_Energy_Text", _SP.MultiLanguageManager:GetLanguageTransData(proxy:GetName()))
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_OnEntryClicked(delegate_id, index)
  local proxy = self._data_system:GetProxy()
  if nil == proxy then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:_OnEntryClicked: proxy nil")
    return
  end
  local entry = self._data_system:GetEntry(self._data_system:GetCurSelectIndex())
  if nil == entry then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:_OnEntryClicked: entry nil")
    return
  end
  local stamina_id = proxy:GetItemID()
  if type(stamina_id) ~= "number" then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:_OnEntryClicked: stamina_id nil")
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:_OnEntryClicked: Popup == nil ")
    return
  end
  local args = {
    ItemListIds = {
      entry:GetItemID(),
      stamina_id
    },
    CurClickIndex = index
  }
  Popup:OnShowPropsTips(args)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_UpdateNum()
  self:SetWidgetLuaBindingLocalizedText("ChangeQuantity_Num_Text_Num_Text", 1010700180, nil, self.count)
  local entry = self._data_system:GetEntry(self._data_system:GetCurSelectIndex())
  if nil == entry then
    return
  end
  self.WidgetBP.StabilizerItem.ItemContent.Txt_Num:SetText(string.format("%d/%d", entry:GetSingleCostCount() * self.count, entry:GetCount()))
  self.WidgetBP.EnergyItem.ItemContent.Txt_Num:SetText(entry:GetSingleClaimCount() * self.count)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_UpdateMaxNum()
  local entry = self._data_system:GetEntry(self._data_system:GetCurSelectIndex())
  if nil == entry then
    return
  end
  local remain_count = entry:GetRemainExchangeCount()
  local cur_count = entry:GetCount()
  if nil == remain_count then
    self.maxCount = cur_count
  else
    self.maxCount = remain_count < cur_count and remain_count or cur_count
  end
  local canUseNum = math.min(math.floor(entry:GetCount() / entry:GetSingleCostCount()), entry:GetSingleExchangeMaxCount() or math.huge)
  self.maxCount = canUseNum <= self.maxCount and canUseNum or self.maxCount
  self:SetWidgetLuaBindingValue("UMG_Common_ChangeQuantity_TextBlock_MaxNum_Text", self.maxCount)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_InitSlider()
  local slider_widget = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount
  _SP.UIUtil.InitSlider(slider_widget, self.maxCount, 1, 1)
  _SP.UIUtil.ChangeSliderValue(slider_widget, 1)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:_UpdateBtnState()
  local maxCount = self.maxCount
  local SliderValue = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount:GetNormalizedValue()
  self.WidgetBP.UMG_Common_ChangeQuantity.Button_Reduce:WBPSetDisable(SliderValue <= 0 or 1 == maxCount)
  self.WidgetBP.UMG_Common_ChangeQuantity.Button_Add:WBPSetDisable(SliderValue >= 1 or 1 == maxCount)
  self.WidgetBP.UMG_Common_ChangeQuantity.Button_Max:WBPSetDisable(SliderValue >= 1 or 1 == maxCount)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:UpdateSliderValue(bAdd)
  local maxCount = self.maxCount
  if 1 == maxCount then
    return
  end
  local slider_widget = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount
  local SliderValue = slider_widget:GetNormalizedValue()
  if bAdd then
    if SliderValue >= 1 then
      return
    end
    self.count = self.count + 1
  else
    if SliderValue <= 0 then
      return
    end
    self.count = self.count - 1
  end
  _SP.UIUtil.ChangeSliderValue(slider_widget, self.count)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Common_ChangeQuantity_Slider_ChangeCount_OnValueChanged()
  local slider_widget = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount
  self:SetWidgetLuaBindingValue("UMG_Common_ChangeQuantity_ProgressBar_ChangeCount_Percent", slider_widget:GetNormalizedValue())
  self.count = math.floor(slider_widget:GetValue())
  self.count = self.count <= 0 and 1 or self.count
  self:_UpdateNum()
  self:_UpdateBtnState()
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local entry = self._data_system:GetEntry(self._data_system:GetCurSelectIndex())
  if nil == entry then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent: Entry not found by index = %s !", tostring(self._data_system:GetCurSelectIndex()))
    return
  end
  local proxy = self._data_system:GetProxy()
  if nil == proxy then
    _SP.Logger.LogError("c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent: proxy nil")
    return
  end
  if self._data_system:CheckLimit(self.count) then
    entry:ExecuteExchange(self.count)
  end
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Common_ChangeQuantity_Button_Max_ButtonClickedEvent()
  _SP.UIUtil.ChangeSliderValue(self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount, self.maxCount)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:CloseSelfWidget()
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseSelfWidget()
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:CloseSelfWidget()
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Common_ChangeQuantity_Button_Reduce_ButtonClickedEvent()
  self:UpdateSliderValue(false)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:BindEvent_UMG_Common_ChangeQuantity_Button_Add_ButtonClickedEvent()
  self:UpdateSliderValue(true)
end

function c_UMG_StaminaExchangeUI_Redeem_Popup:CloseSelfWidget()
  if self._data_system:IsBagEntry() then
    self._data_system:TryExitSystem(self.ParentSubModule.SubModuleConfig.TrackCloseType.ButtonClick)
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

return c_UMG_StaminaExchangeUI_Redeem_Popup
