local c_UMG_Common_TopInfo_Group = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_TopInfo_Group:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPNamedSlot_Custom3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPNamedSlot_Custom2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPNamedSlot_Custom1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("HorizontalBox_Info_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("SPNamedSlot_Custom1_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("SPNamedSlot_Custom2_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("SPNamedSlot_Custom3_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Rule_Cell_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UniFallView_Currency_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Key_Console_WBPText", "")
  self.AloneContextIdMap = {
    UMG_Common_Rule_Cell = 3,
    UniFallView_Currency = 4,
    SPNamedSlot_Custom1 = 5,
    SPNamedSlot_Custom2 = 6,
    SPNamedSlot_Custom3 = 7
  }
  self.SPNameSlotList = {
    SPNamedSlot_Custom1 = true,
    SPNamedSlot_Custom2 = true,
    SPNamedSlot_Custom3 = true
  }
  self.TagConfig = {}
  local C_CurrencyListTagConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CurrencyListTagConfig)
  if C_CurrencyListTagConfig then
    for _, Config in pairs(C_CurrencyListTagConfig) do
      if Config.TagName then
        local CopyConfig = _SP.DeepCopyTable(Config, {})
        if CopyConfig.EnableNavigation then
          CopyConfig.DefaultContextID = CopyConfig.DefaultContextID or 0
          CopyConfig.DirectOpenContextID = CopyConfig.DirectOpenContextID or 0
        end
        self.TagConfig[Config.TagName] = CopyConfig
      end
    end
  end
  self.FeatureKey = nil
  self.CurrencyInfoList = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.StaminaExchangeModule = self:GetOtherSubModule("StaminaExchange")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.ItemTableReaderModule = self:GetOtherSubModule("ItemTableReader")
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2)
  self.CurNavigationContextId = 2
end

function c_UMG_Common_TopInfo_Group:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
  end
  local NameSlotNameList = {
    "SPNamedSlot_Custom1",
    "SPNamedSlot_Custom2",
    "SPNamedSlot_Custom3"
  }
  for _, NameSlotName in pairs(NameSlotNameList) do
    self:UnRegisterSlotAllHandle(NameSlotName)
  end
end

function c_UMG_Common_TopInfo_Group:SetFeatureKey(FeatureKey)
  self.FeatureKey = FeatureKey
  if not FeatureKey then
    self:SetWidgetLuaBindingValue("UMG_Common_Rule_Cell_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Rule_Cell_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:UpdateKeyPrompt()
end

function c_UMG_Common_TopInfo_Group:SetCurrencyInfoList(CurrencyInfoList)
  if not CurrencyInfoList or 0 == #CurrencyInfoList then
    self.CurrencyInfoList = {}
    self:SetWidgetLuaBindingValue("UniFallView_Currency_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self.CurrencyInfoList = CurrencyInfoList
    self:SetWidgetLuaBindingValue("UniFallView_Currency_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP.UniFallView_Currency:BP_ResetItems(#self.CurrencyInfoList)
  self:UpdateKeyPrompt()
end

function c_UMG_Common_TopInfo_Group:SetTag_SPNamedSlot_Custom1(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("SPNamedSlot_Custom1", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_TopInfo_Group:SetTag_SPNamedSlot_Custom2(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("SPNamedSlot_Custom2", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_TopInfo_Group:SetTag_SPNamedSlot_Custom3(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("SPNamedSlot_Custom3", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_TopInfo_Group:GetNameSlotActiveWidget(NameSlotWidgetName)
  if not self.WidgetBP then
    return
  end
  if not self.WidgetBP[NameSlotWidgetName] or not self.WidgetBP[NameSlotWidgetName].GetActiveChildWidget then
    _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group:GetNameSlotActiveWidget() - Could not find NameSlotWidgetName %s", tostring(NameSlotWidgetName))
    return
  end
  return self.WidgetBP[NameSlotWidgetName]:GetActiveChildWidget()
end

function c_UMG_Common_TopInfo_Group:OnShow()
end

function c_UMG_Common_TopInfo_Group:OnHidden()
end

function c_UMG_Common_TopInfo_Group:SetNavigationContextId(ContextId)
  if ContextId ~= self.CurNavigationContextId then
    self.CurNavigationContextId = ContextId
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, false, false, false, true, true)
  end
end

function c_UMG_Common_TopInfo_Group:UpdateKeyPrompt()
  if self.WidgetBinding.UMG_Common_Rule_Cell_Visibility == UE.ESlateVisibility.Collapsed and self.WidgetBinding.UniFallView_Currency_Visibility == UE.ESlateVisibility.Collapsed and self.WidgetBinding.SPNamedSlot_Custom1_Visibility == UE.ESlateVisibility.Collapsed and self.WidgetBinding.SPNamedSlot_Custom2_Visibility == UE.ESlateVisibility.Collapsed and self.WidgetBinding.SPNamedSlot_Custom3_Visibility == UE.ESlateVisibility.Collapsed then
    self:SetWidgetLuaBindingValue("HorizontalBox_Info_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_Info_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local ContextId = self:GetDesireNavigationContextId()
  if -1 == ContextId then
    self:SetWidgetLuaBindingValue("Key_Console_WBPText", "")
    self:SetNavigationContextId(8)
  else
    self:SetWidgetLuaBindingLocalizedText("Key_Console_WBPText", 1000001026)
    self:SetNavigationContextId(ContextId)
  end
end

function c_UMG_Common_TopInfo_Group:GetDesireNavigationContextId()
  local bShouldCheckHasNavigationWidget = not self.FeatureKey and 0 == #self.CurrencyInfoList
  local VisibleWidgetCount = 0
  local DisableNavigationWidgetCount = 0
  local AloneVMName
  for VMName, ContextId in pairs(self.AloneContextIdMap) do
    if self.WidgetBinding[VMName .. "_Visibility"] == UE.ESlateVisibility.SelfHitTestInvisible then
      if AloneVMName then
        AloneVMName = ""
      else
        AloneVMName = VMName
      end
      if bShouldCheckHasNavigationWidget then
        VisibleWidgetCount = VisibleWidgetCount + 1
        local TagName = self["TagName_" .. VMName]
        local TagConfig = self.TagConfig[TagName]
        if TagConfig and not TagConfig.EnableNavigation then
          DisableNavigationWidgetCount = DisableNavigationWidgetCount + 1
        end
      end
    end
  end
  if bShouldCheckHasNavigationWidget and VisibleWidgetCount == DisableNavigationWidgetCount and VisibleWidgetCount > 0 then
    return -1
  end
  if "UniFallView_Currency" == AloneVMName and 1 ~= #self.CurrencyInfoList then
    return 2
  end
  if AloneVMName and "" ~= AloneVMName then
    if self.SPNameSlotList[AloneVMName] then
      local Widget = self:GetNameSlotActiveWidget(AloneVMName)
      local TagConfig = self.TagConfig[self["TagName_" .. AloneVMName]]
      if Widget and TagConfig and TagConfig.EnableNavigation then
        _SP.UIManager:SetNavigationContextId(Widget, TagConfig.DirectOpenContextID)
      end
    end
    return self.AloneContextIdMap[AloneVMName]
  else
    for NameSlotName, _ in pairs(self.SPNameSlotList) do
      local Widget = self:GetNameSlotActiveWidget(NameSlotName)
      local TagConfig = self.TagConfig[self["TagName_" .. NameSlotName]]
      if Widget and TagConfig and TagConfig.EnableNavigation then
        _SP.UIManager:SetNavigationContextId(Widget, TagConfig.DefaultContextID)
      end
    end
    return 2
  end
end

function c_UMG_Common_TopInfo_Group:_SetSPNameSlotTagName(NameSlotWidgetName, TagName, ...)
  if not self.WidgetBP then
    return false
  end
  if not self.WidgetBP[NameSlotWidgetName] or not self.WidgetBP[NameSlotWidgetName].SetActiveByTag then
    _SP.Logger.LogWarn("c_UMG_Common_Item_Base:_SetSPNameSlotTagName() - Could not find NameSlotWidgetName %s or not SPNameSlot", tostring(NameSlotWidgetName))
    return false
  end
  TagName = TagName or "None"
  if "None" == TagName then
    self:SetWidgetLuaBindingValue(NameSlotWidgetName .. "_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue(NameSlotWidgetName .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:UnRegisterSlotAllHandle(NameSlotWidgetName)
  self.WidgetBP[NameSlotWidgetName]:SetActiveByTag(TagName)
  local Widget = self.WidgetBP[NameSlotWidgetName]:GetActiveChildWidget()
  local HandleList = self["HandleList_" .. NameSlotWidgetName]
  if Widget then
    local TagConfig = self.TagConfig[TagName]
    if TagConfig then
      local TagFunctionName = TagConfig.ParseTagFunctionName
      if TagFunctionName and type(self[TagFunctionName]) == "function" then
        self[TagFunctionName](self, Widget, HandleList, NameSlotWidgetName, ...)
      end
    end
    self["TagName_" .. NameSlotWidgetName] = TagName
  elseif "None" ~= TagName then
    _SP.Logger.LogWarn("c_UMG_Common_Item_Base:_SetSPNameSlotTagName() - Could not find Active Child Widget for NameSlotWidgetName %s,TagName %s", tostring(NameSlotWidgetName), tostring(TagName))
  else
    self["TagName_" .. NameSlotWidgetName] = TagName
  end
  self:UpdateKeyPrompt()
  return true, Widget
end

function c_UMG_Common_TopInfo_Group:UnRegisterSlotAllHandle(NameSlotWidgetName)
  if not NameSlotWidgetName then
    return
  end
  local HandleListName = "HandleList_" .. tostring(NameSlotWidgetName)
  if not self[HandleListName] then
    self[HandleListName] = {}
  end
  local HandleList = self[HandleListName]
  for _, Handle in pairs(HandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self[HandleListName] = {}
end

function c_UMG_Common_TopInfo_Group:BindEvent_UMG_Common_Rule_Cell_ButtonClickedEvent()
  if not self.FeatureKey then
    return
  end
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo(self.FeatureKey)
  end
end

function c_UMG_Common_TopInfo_Group:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  self:BindEvent_UMG_Common_Rule_Cell_ButtonClickedEvent()
end

function c_UMG_Common_TopInfo_Group:OnClickedCurrencyItem_Normal(ItemID)
  if not self.PopupModule then
    return
  end
  local ItemIDList = {}
  local ClickIndex = -1
  for index, CurrencyInfo in pairs(self.CurrencyInfoList) do
    if CurrencyInfo.ItemID == ItemID then
      ClickIndex = index
    end
    ItemIDList[#ItemIDList + 1] = CurrencyInfo.ItemID
  end
  if -1 == ClickIndex then
    return
  end
  self.PopupModule:OnShowPropsTips({ItemListIds = ItemIDList, CurClickIndex = ClickIndex})
end

function c_UMG_Common_TopInfo_Group:OnClickedBindDiamondAdd()
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    return
  end
  if not self.PopupModule or not self.PopupModule.ShowCommonItemExchangePopup then
    return
  end
  self.PopupModule:ShowCommonItemExchangePopup({
    SourceItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond),
    TargetItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond),
    OnExchangeFail = self.OnRMBToBindExchangeFail,
    LuaObject = self
  })
end

function c_UMG_Common_TopInfo_Group:GetDefaultShowAddButton(ItemID)
  if not ItemID then
    return false
  end
  local ParentSubModuleName = ""
  if self.ViewModel.ParentSubModule and self.ViewModel.ParentSubModule.SubModuleName then
    ParentSubModuleName = self.ViewModel.ParentSubModule.SubModuleName
  end
  if self.ItemTableReaderModule and ItemID == self.ItemTableReaderModule:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond) then
    if "ItemExchangeUI" ~= ParentSubModuleName then
      return true
    end
  elseif self.StaminaExchangeModule and self.StaminaExchangeModule:GetStaminaTypeByItemID(ItemID, true) and "StaminaExchangeUI" ~= ParentSubModuleName then
    return true
  end
  return false
end

function c_UMG_Common_TopInfo_Group:BindEvent_UniFallView_Currency_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    return
  end
  Index = Index + 1
  local CurrencyInfo = self.CurrencyInfoList[Index]
  if not CurrencyInfo then
    return
  end
  EntryController:InitView()
  local ItemID = CurrencyInfo.ItemID
  local bShowAddButton = CurrencyInfo.bShowAddButton
  local bNeedThousandSep = CurrencyInfo.bNeedThousandSep
  if nil == bShowAddButton then
    bShowAddButton = self:GetDefaultShowAddButton(ItemID)
  end
  local bStamina = EntryController:SetItemID(ItemID, bShowAddButton, bNeedThousandSep)
  if not bStamina then
    if self.ItemTableReaderModule and ItemID == self.ItemTableReaderModule:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond) and bShowAddButton then
      EntryController:BindClickEvent_Btn_ClickArea(self, self.OnClickedBindDiamondAdd)
    else
      EntryController:BindClickEvent_Btn_ClickArea(self, self.OnClickedCurrencyItem_Normal, ItemID)
    end
  elseif bStamina and not bShowAddButton then
    EntryController:BindClickEvent_Btn_ClickArea(self, self.OnClickedCurrencyItem_Normal, ItemID)
  end
  local LuaObject = CurrencyInfo.LuaObject
  if LuaObject and type(CurrencyInfo.ButtonCallback) == "function" then
    local ParamList = CurrencyInfo.ButtonCallbackParam or {}
    EntryController:BindClickEvent_Btn_ClickArea(LuaObject, CurrencyInfo.ButtonCallback, table.unpack(ParamList))
  end
end

function c_UMG_Common_TopInfo_Group:BindEvent_UniFallView_Currency_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  if Widget and Widget.Focus then
    Widget.Focus:StopAllAnimations()
    Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_TopInfo_Group:OnIconLoaded(Texture, Image)
  if not Texture or not Image then
    return
  end
  Image:SetBrushFromTexture(Texture)
end

function c_UMG_Common_TopInfo_Group:ParseTagParams_SetUp(Widget, HandleList, NameSlotName, IconPath, TransID, LuaObject, Callback, ...)
  if Widget.Button_Click and LuaObject and type(Callback) == "function" then
    HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, LuaObject, Callback, ...)
  end
  if Widget.UMG_InputPrompt then
    Widget.UMG_InputPrompt:WBPSetText("")
  end
  if Widget.SPTextBlock_Info then
    if type(TransID) == "number" then
      Widget.SPTextBlock_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TransID))
    else
      Widget.SPTextBlock_Info:SetText(TransID)
    end
  end
  if IconPath and Widget.Img_Icon then
    self.IconLoader:LoadIcon(IconPath, self, self.OnIconLoaded, Widget.Img_Icon)
  end
end

function c_UMG_Common_TopInfo_Group:ParseTagParams_Summary_Cell(Widget, HandleList, NameSlotName, TransID, bIsActive, LuaObject, Callback, ...)
  bIsActive = bIsActive or false
  local InfoName = NameSlotName .. "_Summary_Cell"
  self[InfoName] = {
    Widget = Widget,
    bIsActive = bIsActive,
    LuaObject = LuaObject,
    Callback = Callback,
    CallbackParam = {
      ...
    }
  }
  if Widget.Text_Summary then
    TransID = TransID or -1
    Widget.Text_Summary:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TransID))
  end
  if Widget.Btn_Switch then
    local Btn_Switch = Widget.Btn_Switch
    Btn_Switch:NativeSetPlayAnimation(false)
    Btn_Switch:WBPSetActive(bIsActive)
    Btn_Switch:NativeSetPlayAnimation(true)
  end
  if Widget.Btn_Click then
    Widget.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
    HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnSummaryCell_ButtonClicked, InfoName)
  end
end

function c_UMG_Common_TopInfo_Group:OnSummaryCell_ButtonClicked(DelegateID, InfoName)
  local Info = self[InfoName]
  if not Info then
    return
  end
  Info.bIsActive = not Info.bIsActive
  if Info.Widget and Info.Widget.Btn_Switch then
    Info.Widget.Btn_Switch:WBPSetActive(Info.bIsActive)
  end
  if Info.LuaObject and type(Info.Callback) == "function" then
    Info.Callback(Info.LuaObject, Info.bIsActive, table.unpack(Info.CallbackParam))
  end
end

function c_UMG_Common_TopInfo_Group:ParseTagParams_Text_Cell(Widget, HandleList, NameSlotName, Text)
  if Widget.TextBlock_CurrencyNum then
    Widget.TextBlock_CurrencyNum:SetText(Text)
  end
end

function c_UMG_Common_TopInfo_Group:ParseTagParams_Element_Cell(Widget, HandleList, NameSlotName)
end

function c_UMG_Common_TopInfo_Group:ParseTagParams_CaseSwitch_Cell(Widget, HandleList, NameSlotName, IconPath, TransID, LuaObject, Callback, ...)
  if not Widget then
    return
  end
  if Widget.Txt_SwitchCase and nil ~= TransID then
    if type(TransID) == "number" then
      Widget.Txt_SwitchCase:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TransID))
    else
      Widget.Txt_SwitchCase:SetText(TransID)
    end
  end
  if Widget.Img_SwitchIcon and nil ~= IconPath then
    if "" ~= IconPath then
      Widget.Img_SwitchIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(IconPath, self, self.OnIconLoaded, Widget.Img_SwitchIcon)
    else
      Widget.Img_SwitchIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if Widget.Img_Switch_Hover then
    Widget.Img_Switch_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Widget.Btn_ClickArea then
    if LuaObject and type(Callback) == "function" then
      HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, LuaObject, Callback, ...)
    end
    HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnCaseSwitchCellHovered, Widget, true)
    HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnCaseSwitchCellHovered, Widget, false)
  end
end

function c_UMG_Common_TopInfo_Group:OnCaseSwitchCellHovered(DelegateID, Widget, bHovered)
  if not Widget or not Widget.Img_Switch_Hover then
    return
  end
  Widget.Img_Switch_Hover:SetVisibility(bHovered and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Common_TopInfo_Group:OnRMBToBindExchangeFail()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:OnRMBToBindExchangeFail Popup is nil")
    return
  end
  local SourceItemName = ""
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if ItemTableReader then
    local SourceItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond)
    local SourceItemData = ItemTableReader:GetItemInfoById(SourceItemID)
    if SourceItemData then
      local NameID = SourceItemData.NameID or SourceItemData.Name
      if NameID then
        SourceItemName = _SP.MultiLanguageManager:GetLanguageTransData(NameID)
      end
    end
  end
  local args = {
    title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(1010700230, nil, SourceItemName),
    confirmCallBack = self.OnGoToRecharge,
    cancelCallBack = function()
    end,
    luaObject = self
  }
  Popup:OnOpenDialog(args)
end

function c_UMG_Common_TopInfo_Group:OnGoToRecharge()
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
    _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
    nil
  }, false)
end

return c_UMG_Common_TopInfo_Group
