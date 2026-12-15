local c_UMG_Common_Popup_ItemExchange = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Popup_ItemExchange:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Item01_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Item02_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeQuantity_Num_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._quantity_controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_ChangeQuantity)
  if not self._quantity_controller then
    _SP.Logger.LogError("c_UMG_Common_Popup_ItemExchange:OnInitialize _quantity_controller is nil")
  end
end

function c_UMG_Common_Popup_ItemExchange:OnUnInitialize()
  self:_UnRegisterCompleteDelegate()
  self:_UnRegisterItemLoad()
  self:_UnBindQuantityChangeEvent()
  self.SwitcherHandle = nil
end

function c_UMG_Common_Popup_ItemExchange:OnShow()
  if self.Params then
    self:_InitExchange()
  end
  self:_BindQuantityChangeEvent()
end

function c_UMG_Common_Popup_ItemExchange:OnHidden()
  self:_UnRegisterCompleteDelegate()
  self:_UnRegisterItemLoad()
  self:_UnBindQuantityChangeEvent()
end

function c_UMG_Common_Popup_ItemExchange:InitData(args)
  self.SwitcherHandle = args.SwitcherHandle
  local Params = {}
  if self.SwitcherHandle then
    Params = args.ActiveParams.ItemExchange
  else
    Params = args
  end
  self.Params = Params
  self:_InitExchange()
end

function c_UMG_Common_Popup_ItemExchange:_InitExchange()
  if not self.Params then
    _SP.Logger.LogError("c_UMG_Common_Popup_ItemExchange:_InitExchange Params is nil")
    return
  end
  self._source_item_id = self.Params.SourceItemID
  self._target_item_id = self.Params.TargetItemID
  local ok, ExchangeData = self.ParentSubModule.ItemExchangeModule:GetExchangeItemCost(self._target_item_id)
  if not ok or not ExchangeData then
    _SP.Logger.LogError("c_UMG_Common_Popup_ItemExchange:_InitExchange no exchange config for TargetItemID=%d", tostring(self._target_item_id))
    self:CloseSelfWidget()
    return
  end
  self._exchange_data = ExchangeData
  self._source_item_data = self.ParentSubModule.ItemTableReaderModule:GetItemInfoById(self._source_item_id)
  self._target_item_data = self.ParentSubModule.ItemTableReaderModule:GetItemInfoById(self._target_item_id)
  if not self._source_item_data or not self._target_item_data then
    _SP.Logger.LogError("c_UMG_Common_Popup_ItemExchange:_InitExchange item data nil, SourceItemID=%d, TargetItemID=%d", tostring(self._source_item_id), tostring(self._target_item_id))
    self:CloseSelfWidget()
    return
  end
  self._source_count = self.ParentSubModule.PlayerDetailDataModule:GetItemCount(self._source_item_id)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1000002012)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1000002001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700231, nil, self:_GetItemName(self._target_item_data))
  self.count = 1
  self.maxCount = 1
  self:_UpdateMaxNum()
  self:_InitItem()
  self:_InitSlider()
  self:_UpdateNum()
  self:_RegisterCompleteDelegate()
  self:UpdateCurrencyList()
end

function c_UMG_Common_Popup_ItemExchange:UpdateCurrencyList()
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if not TopInfoController then
    return
  end
  TopInfoController:SetCurrencyInfoList({
    {
      ItemID = self._source_item_id,
      bShowAddButton = false
    },
    {
      ItemID = self._target_item_id,
      bShowAddButton = false
    }
  })
end

function c_UMG_Common_Popup_ItemExchange:_CalcMaxCount()
  local ExchangeData = self._exchange_data
  local base = self.Params.MaxCount
  base = base or math.floor(self._source_count / ExchangeData.CostItemCount)
  local source_item_data = self._source_item_data
  local useLimit = source_item_data.UseLimit or 0
  if useLimit > 0 then
    local limitNum = math.floor(useLimit / ExchangeData.TargetItemCount)
    base = math.min(base, limitNum)
  end
  return math.max(base, 1)
end

function c_UMG_Common_Popup_ItemExchange:_InitItem()
  local ExchangeData = self._exchange_data
  self._stabilizeritem = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.StabilizerItem)
  if self._stabilizeritem then
    self._stabilizeritem:InitView()
    self._stabilizeritem:SetItemID(self._source_item_id, tostring(ExchangeData.CostItemCount))
    self._stabilizeritem:BindClickedEvent_Btn_ClickArea(self, self._OnItemClicked, 1)
  end
  self._energyitem = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.EnergyItem)
  if self._energyitem then
    self._energyitem:InitView()
    self._energyitem:SetItemID(self._target_item_id, tostring(ExchangeData.TargetItemCount))
    self._energyitem:BindClickedEvent_Btn_ClickArea(self, self._OnItemClicked, 2)
  end
  self:SetWidgetLuaBindingValue("TextBlock_Item01_Text", self:_GetItemName(self._source_item_data))
  self:SetWidgetLuaBindingValue("TextBlock_Item02_Text", self:_GetItemName(self._target_item_data))
end

function c_UMG_Common_Popup_ItemExchange:_OnItemClicked(index)
  local popup_module = self.ParentSubModule.PopupModule
  if not popup_module then
    _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange:_OnItemClicked Popup is nil")
    return
  end
  local args = {
    ItemListIds = {
      self._source_item_id,
      self._target_item_id
    },
    CurClickIndex = index
  }
  popup_module:OnShowPropsTips(args)
end

function c_UMG_Common_Popup_ItemExchange:_GetItemName(item_data)
  if not item_data then
    return ""
  end
  local NameID = item_data.NameID or item_data.Name
  if NameID then
    return _SP.MultiLanguageManager:GetLanguageTransData(NameID)
  end
  return ""
end

function c_UMG_Common_Popup_ItemExchange:_UnRegisterItemLoad()
  if self._stabilizeritem then
    self._stabilizeritem:UnBindClickedEvent_Btn_ClickArea()
    self._stabilizeritem = nil
  end
  if self._energyitem then
    self._energyitem:UnBindClickedEvent_Btn_ClickArea()
    self._energyitem = nil
  end
end

function c_UMG_Common_Popup_ItemExchange:_UpdateNum()
  self:SetWidgetLuaBindingLocalizedText("ChangeQuantity_Num_Text_Num_Text", 1010700232, nil, self.count)
  local ExchangeData = self._exchange_data
  if not ExchangeData then
    return
  end
  if self._stabilizeritem then
    local costCount = ExchangeData.CostItemCount * self.count
    if costCount > self._source_count then
      self._stabilizeritem:SetItemCountText(string.format("<S_Red20>%d</>", costCount))
    else
      self._stabilizeritem:SetItemCountText(tostring(costCount))
    end
  end
  if self._energyitem then
    self._energyitem:SetItemCountText(tostring(ExchangeData.TargetItemCount * self.count))
  end
end

function c_UMG_Common_Popup_ItemExchange:_UpdateMaxNum()
  self.maxCount = self:_CalcMaxCount()
end

function c_UMG_Common_Popup_ItemExchange:_InitSlider()
  if not self._quantity_controller then
    _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange:_InitSlider _quantity_controller is nil")
    return
  end
  local count = self.Params.DefaultCount or 1
  count = math.max(1, math.min(count, self.maxCount))
  self.count = count
  self._quantity_controller:SetParams({
    CurCount = self.count,
    MaxCount = self.maxCount,
    MinCount = 1
  })
end

function c_UMG_Common_Popup_ItemExchange:_RegisterCompleteDelegate()
  if self._complete_bind then
    return
  end
  self._complete_bind = self.ParentSubModule.ItemExchangeModule:RegisterOnItemExchangeCompleteDelegate(self, self._OnExchangeComplete)
end

function c_UMG_Common_Popup_ItemExchange:_UnRegisterCompleteDelegate()
  if self._complete_bind then
    self.ParentSubModule.ItemExchangeModule:UnRegisterOnItemExchangeCompleteDelegate(self._complete_bind)
    self._complete_bind = nil
  end
end

function c_UMG_Common_Popup_ItemExchange:_TriggerExchangeFail()
  self:CloseSelfWidget()
  if self.Params and self.Params.OnExchangeFail and self.Params.LuaObject then
    self.Params.OnExchangeFail(self.Params.LuaObject)
  else
    self.ParentSubModule.PopupModule:ShowToastWidgetByID(1010700179)
  end
end

function c_UMG_Common_Popup_ItemExchange:_OnExchangeComplete(result, src_item_id, src_item_count, des_item_id, des_item_count)
  if 0 ~= result then
    self:_TriggerExchangeFail()
    return
  end
  self:CloseSelfWidget()
  if _SP.SystemFunctionController then
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", {
      {id = des_item_id, num = des_item_count}
    }, "ObtainItemsUI")
  end
end

function c_UMG_Common_Popup_ItemExchange:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local ExchangeData = self._exchange_data
  if not ExchangeData then
    _SP.Logger.LogError("c_UMG_Common_Popup_ItemExchange:Btn_1 ExchangeData is nil")
    return
  end
  local need_source_count = ExchangeData.CostItemCount * self.count
  if need_source_count > self._source_count then
    _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange:Btn_1 source not enough need=%d have=%d", need_source_count, self._source_count)
    self:_TriggerExchangeFail()
    return
  end
  self.ParentSubModule.ItemExchangeModule:TryExchangeItem(self._target_item_id, ExchangeData.TargetItemCount * self.count, self._source_item_id, true)
end

function c_UMG_Common_Popup_ItemExchange:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:CloseSelfWidget()
end

function c_UMG_Common_Popup_ItemExchange:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseSelfWidget()
end

function c_UMG_Common_Popup_ItemExchange:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:CloseSelfWidget()
end

function c_UMG_Common_Popup_ItemExchange:_BindQuantityChangeEvent()
  if self._quantity_controller then
    self._quantity_controller:BindChangeValueEvent(self, self._OnChangeValue)
  end
end

function c_UMG_Common_Popup_ItemExchange:_UnBindQuantityChangeEvent()
  if self._quantity_controller then
    self._quantity_controller:UnBindChangeValueEvent()
  end
end

function c_UMG_Common_Popup_ItemExchange:_OnChangeValue(Value)
  self.count = Value
  self:_UpdateNum()
end

function c_UMG_Common_Popup_ItemExchange:CloseSelfWidget()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
    return
  end
  if nil ~= self.ParentSubModule then
    self.ParentSubModule:TryExitSystem()
    return
  end
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange:CloseSelfWidget: ItemExchangeUI submodule is nil")
end

return c_UMG_Common_Popup_ItemExchange
