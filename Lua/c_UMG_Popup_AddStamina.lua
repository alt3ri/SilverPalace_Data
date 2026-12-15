local c_UMG_Popup_AddStamina = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_AddStamina:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RecoverStaminaDes = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RecoverStaminaName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaminaRecoverTipTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaminaRecoverTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ItemClickBind = {}
  self.ItemIconBind = {}
  self.itemDataList = {}
  self.itemData = {}
  self.StaminaSystem = self.ParentSubModule:GetSubModuleSystem("PopupStaminaSystem")
  self.EntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ItemList.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ItemList.BP_OnEntryReleased, self, self.OnEntryReleased)
end

function c_UMG_Popup_AddStamina:OnUnInitialize()
  if self.EntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryInitializedHandle)
    self.EntryInitializedHandle = nil
  end
  if self.ReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ReleasedHandle)
    self.ReleasedHandle = nil
  end
end

function c_UMG_Popup_AddStamina:OnShow()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Popup_AddStamina : PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_Popup_AddStamina : ItemTableReader is nil")
    return
  end
  self.BagDataSystem = PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn(" c_UMG_Popup_AddStamina : BagDataSystem is nil")
    return
  end
  self.itemDataList = ItemTableReader:GetAllStaminaRestoreItemData()
  local dataLen = _SP.SPUtil.CountTableNum(self.itemDataList)
  self.WidgetBP.UniFallView_ItemList:BP_SetListItems(dataLen)
  self:SetWidgetLuaBindingLocalizedText("ButtonCancel", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("ButtonConfirm", 1010700007)
  self:SetWidgetLuaBindingLocalizedText("StaminaRecoverTipTitle", 1010700005)
  self:SetWidgetLuaBindingLocalizedText("StaminaRecoverTips", 1010700004)
  local UMG_StaminaCurrency = self.ViewModel:GetWidgetLuaObject("UMG_StaminaCurrency")
  local slot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.CanvasPanel_StaminaCurrency, self.WidgetBP, self.ControllerID, UMG_StaminaCurrency.WidgetBP, UMG_StaminaCurrency.ControllerID)
  local anchor = UE.FAnchors()
  anchor.Minimum = UE.FVector2D(0, 0)
  anchor.Maximum = UE.FVector2D(1, 1)
  slot:SetAnchors(anchor)
  slot:SetOffsets(UE.FMargin(0, 0, 0, 0))
  self.ViewModel:OpenWidget("UMG_StaminaCurrency")
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Popup_AddStamina:OnHidden()
  for k, BindID in pairs(self.ItemClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID.OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID.OnHovered)
  end
  self.ItemClickBind = {}
  for key, value in pairs(self.ItemIconBind) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(value)
  end
  self.ItemIconBind = {}
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  self.InputDeviceChangedHandle = nil
  self.itemData = {}
end

function c_UMG_Popup_AddStamina:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  self.ItemClickBind[Index] = {}
  self.ItemClickBind[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnClicked, self, self.OnClickedButton_OnSele, Index)
  self.ItemClickBind[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnHovered, self, self.OnHoveredButton_OnSele, Index)
  if self.ItemIconBind[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ItemIconBind[Index])
  end
  self.ItemIconBind[Index] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget, self.itemDataList[Index].ItemID, _SP.CommonEnumType.ItemSizeType.Small, {bShowItemNum = true}, true)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Popup_AddStamina : PlayerDetailDataModule is nil")
    return
  end
  local BagData = PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not BagData then
    _SP.Logger.LogWarn("c_UMG_Popup_AddStamina : BagData is nil")
    return
  end
  local Num = 0 == BagData:GetItemNumByID(self.itemDataList[Index].ItemID) and "0" or tostring(BagData:GetItemNumByID(self.itemDataList[Index].ItemID))
  if Widget.TextBlock_ItemNum then
    Widget.TextBlock_ItemNum:SetText(Num)
  end
  if 1 == Index then
    self.itemData = self.itemDataList[Index]
    self.SelectIndex = Index
    self:UpdateSelectItemUI(Index)
    self:OnShowItemData()
    Widget.Image_OnSele:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Image_OnSele:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Popup_AddStamina:OnEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.ItemClickBind[Index] and self.ItemClickBind[Index].OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[Index].OnClicked)
  end
  if self.ItemClickBind[Index] and self.ItemClickBind[Index].OnHovered then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[Index].OnHovered)
  end
  self.ItemClickBind[Index] = nil
end

function c_UMG_Popup_AddStamina:OnCloseClick()
  self.ViewModel:CloseWidget("UMG_StaminaCurrency")
  self.StaminaSystem:TryExitSystem()
end

function c_UMG_Popup_AddStamina:OnClickedButton_OnSele(DelegateID, index)
  if self.itemData == self.itemDataList[index] then
    if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      self:OnItemClicked(index)
    else
      self:Button_Confirm_OnButtonClicked()
    end
  end
  self.itemData = self.itemDataList[index]
  self:UpdateSelectItemUI(index)
  self:OnShowItemData()
end

function c_UMG_Popup_AddStamina:OnHoveredButton_OnSele(DelegateID, index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self.SelectIndex ~= index then
    self:OnClickedButton_OnSele(-1, index)
  end
end

function c_UMG_Popup_AddStamina:UpdateSelectItemUI(index)
  if self.SelectIndex then
    local lastWidget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(self.SelectIndex - 1)
    if lastWidget then
      lastWidget.Image_OnSele:SetVisibility(UE.ESlateVisibility.Collapsed)
      lastWidget.Box_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.SelectIndex = index
  local widget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(index - 1)
  if widget then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      widget.Box_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      widget.Image_OnSele:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_Popup_AddStamina:OnShowItemData()
  local itemDes = _SP.MultiLanguageManager:GetLanguageTransData(self.itemData.Desc)
  local itemName = _SP.MultiLanguageManager:GetLanguageTransData(self.itemData.Name)
  local itemPara = math.floor(self.itemData.Param[1])
  local tips = _SP.LocalizeUtil.FormatText(itemDes, itemPara)
  self:SetWidgetLuaBindingValue("RecoverStaminaName", itemName)
  self:SetWidgetLuaBindingValue("RecoverStaminaDes", tips)
end

function c_UMG_Popup_AddStamina:Button_Cancel_OnButtonClicked()
  self:OnCloseClick()
end

function c_UMG_Popup_AddStamina:Button_Close_OnButtonClicked()
  self:OnCloseClick()
end

function c_UMG_Popup_AddStamina:Button_Confirm_OnButtonClicked()
  if self.BagDataSystem and self.itemData and _SP.SPUtil.CountTableNum(self.itemData) > 0 then
    local itemNum = self.BagDataSystem:GetItemNumByID(self.itemData.ItemID)
    if itemNum > 0 then
      if self.StaminaSystem:GetCanAddStamina() then
        local itemData = self.BagDataSystem:GetItemDataByID(self.itemData.ItemID)
        itemData.item_num = 1
        local popupStaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
        if popupStaSystem then
          popupStaSystem:OnSetIsShowItemWidget(true)
        end
        self.BagDataSystem:UseOneItem(itemData)
      else
        local popupSystem = self:GetSubModuleSystem("PopupSystem")
        if popupSystem then
          popupSystem:ShowToastWidgetByID(1010700119)
        end
      end
    else
      local popupSystem = self:GetSubModuleSystem("PopupSystem")
      if popupSystem then
        popupSystem:ShowToastWidgetByID(1010700008)
      end
    end
  else
    _SP.Logger.LogWarn("c_UMG_Popup_AddStamina_Mobile : itemData is nil")
  end
  self:OnCloseClick()
end

function c_UMG_Popup_AddStamina:OnItemClicked(Index)
  if 0 == #self.itemDataList then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Popup_AddStamina : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local a = {}
  for _, v in pairs(self.itemDataList) do
    a[#a + 1] = v.ItemID
  end
  local args = {ItemListIds = a, CurClickIndex = Index}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_Popup_AddStamina:OnInputDeviceChanged(deviceType)
  if self.SelectIndex then
    if 2 == deviceType then
      _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_ItemList, self.SelectIndex - 1)
    end
    self:UpdateSelectItemUI(self.SelectIndex)
  end
end

function c_UMG_Popup_AddStamina:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:OnCloseClick()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up then
      if self.SelectIndex then
        self:OnItemClicked(self.SelectIndex)
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
      local UMG_StaminaCurrency = self.ViewModel:GetWidgetLuaObject("UMG_StaminaCurrency")
      if UMG_StaminaCurrency then
        UMG_StaminaCurrency:Button_ShowStaminaTips_OnButtonClicked()
      end
      return true
    end
  end
  return false
end

return c_UMG_Popup_AddStamina
