local c_UMG_Dungeon_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Double_ButtonText_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Double_ButtonText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Double_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Single_ButtonText_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Single_ButtonText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Abandon_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Single_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Single_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Single_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Double_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Double_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Double_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_SingleIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_DoubleIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Title_Text", 1010600080)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Content_Text", 1010600081)
  self:SetWidgetLuaBindingLocalizedText("Btn_Abandon_ButtonText_Text", 1010600082)
  self:SetWidgetLuaBindingLocalizedText("Btn_Double_ButtonText_Enable_Text", 1010600084)
  self:SetWidgetLuaBindingValue("Btn_Double_ButtonText_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Double_ButtonText_Enable_Visibility", UE.ESlateVisibility.Collapsed)
  self.System = self:GetSubModuleSystem("DungeonRewardConfirm")
  self.SysDungeonsUICommon = self:GetSubModuleSystem("DungeonsUICommon")
  self:SetWidgetLuaBindingValue("Btn_Single_ButtonText_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Single_ButtonText_Enable_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Dungeon_Popup:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Dungeon_Popup:OnShow()
  self.Popup = self:GetOtherSubModule("Popup")
  if self.Popup then
    self.Popup:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.Popup:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_Dungeon_Popup:OnShow Popup is nil")
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.SingleCost = self.System:GetCost(false)
  self.DoubleCost = self.System:GetCost(true)
  if self.System:GetCanbMulti() then
    self:SetWidgetLuaBindingValue("Overlay_Double_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Btn_Single_ButtonText_Text", 1010600083)
    self:SetWidgetLuaBindingLocalizedText("Btn_Single_ButtonText_Enable_Text", 1010600083)
    local MultiRewardRate = self.System:GetMultiRate()
    local MultiRewardTextMap = {
      [2] = 1010600084,
      [3] = 1010600096,
      [4] = 1010600098,
      [5] = 1010610001,
      [6] = 1010610003,
      [7] = 1010610005,
      [8] = 1010610007,
      [9] = 1010610009,
      [10] = 1010610011
    }
    local TextId = MultiRewardTextMap[MultiRewardRate]
    if TextId then
      self:SetWidgetLuaBindingLocalizedText("Btn_Double_ButtonText_Text", TextId)
    end
  else
    self:SetWidgetLuaBindingValue("Overlay_Double_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Btn_Single_ButtonText_Text", 1010600085)
    self:SetWidgetLuaBindingLocalizedText("Btn_Single_ButtonText_Enable_Text", 1010600085)
  end
  self.OnStaminaChangeHandle = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnStaminaChange)
  self:OnStaminaChange(_SP.NetWork:GetStaminaCur())
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local ItemData = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina)
    if ItemData and ItemData.Icon then
      local IconPath = ItemData.Icon
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon)
    end
  end
end

function c_UMG_Dungeon_Popup:OnHidden()
  if self.Popup and self.CurrencyCreateHandle then
    self.Popup:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.Popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  if self.OnStaminaChangeHandle then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaChangeHandle)
    self.OnStaminaChangeHandle = nil
  end
end

function c_UMG_Dungeon_Popup:BindEvent_Button_Close_Close_Btn_OnClicked()
  self.System:TryExitSystem()
end

function c_UMG_Dungeon_Popup:BindEvent_Btn_Abandon_Button_OnClicked()
  self.System:TryAbandon()
end

function c_UMG_Dungeon_Popup:BindEvent_Btn_Single_Button_OnClicked()
  self.System:TrySettlement(false)
end

function c_UMG_Dungeon_Popup:BindEvent_Btn_Double_Button_OnClicked()
  self.System:TrySettlement(true)
end

function c_UMG_Dungeon_Popup:OnExitKeyExecute()
  self:BindEvent_Button_Close_Close_Btn_OnClicked()
  return true
end

function c_UMG_Dungeon_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:BindEvent_Button_Close_Close_Btn_OnClicked()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    self:BindEvent_Btn_Abandon_Button_OnClicked()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
    if self.System:GetCanbMulti() then
      self:BindEvent_Btn_Double_Button_OnClicked()
    else
      self:BindEvent_Btn_Single_Button_OnClicked()
    end
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y and self.System:GetCanbMulti() then
    self:BindEvent_Btn_Single_Button_OnClicked()
    return true
  end
  return false
end

function c_UMG_Dungeon_Popup:OnLoadIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_DoubleIcon_SetBrushFromTexture", Texture)
  self:SetWidgetLuaBindingValue("Img_SingleIcon_SetBrushFromTexture", Texture)
end

function c_UMG_Dungeon_Popup:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingValue("Button_Close_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Button_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Dungeon_Popup:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.Popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_Currency, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  UMG_Common_CurrencyList.ViewModel:OpenWidgetByID(UMG_Common_CurrencyList.ControllerID)
  local CurrencyTypeList = {}
  CurrencyTypeList[1] = _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina
  UMG_Common_CurrencyList:OnShowListCurrency(CurrencyTypeList)
end

function c_UMG_Dungeon_Popup:OnStaminaChange(In_CurStamina)
  self.CurStamina = In_CurStamina
  local bIsSingleEnough = self.System:GetbIsEnough(false)
  local bIsDoubleEnough = self.System:GetbIsEnough(true)
  if bIsSingleEnough then
    self:SetWidgetLuaBindingValue("Txt_Single_Text", tostring(self.SingleCost))
  else
    self:SetWidgetLuaBindingValue("Txt_Single_Text", "<_H_Warn34>" .. tostring(self.SingleCost) .. "</>")
  end
  if bIsDoubleEnough then
    self:SetWidgetLuaBindingValue("Txt_Double_Text", tostring(self.DoubleCost))
  else
    self:SetWidgetLuaBindingValue("Txt_Double_Text", "<_H_Warn34>" .. tostring(self.DoubleCost) .. "</>")
  end
end

return c_UMG_Dungeon_Popup
