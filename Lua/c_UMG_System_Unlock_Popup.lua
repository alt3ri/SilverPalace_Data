local c_UMG_System_Unlock_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_System_Unlock_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Skip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Open_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.FeatureID = -1
  self:SetWidgetLuaBindingLocalizedText("Txt_Open_Text", 1019900106)
end

function c_UMG_System_Unlock_Popup:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_System_Unlock_Popup:InitData(showData)
  if showData then
    self.FeatureID = showData[1]
  end
end

function c_UMG_System_Unlock_Popup:SetFeatureID(FeatureID)
  self.FeatureID = FeatureID
end

function c_UMG_System_Unlock_Popup:OnShow()
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, self.FeatureID)
  if FeatureInfo then
    self:SetWidgetLuaBindingLocalizedText("Txt_Name_Text", FeatureInfo.FeatureName)
    self:SetWidgetLuaBindingLocalizedText("Txt_Content_Text", FeatureInfo.FinishDesc)
    self.WidgetBinding.Img_Icon_Visibility = UE.ESlateVisibility.Hidden
    self.IconLoader:LoadIcon(FeatureInfo.FinishIcon, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
  else
    _SP.Logger.LogCfgError("P_UnlockFeatureTable", self.FeatureID, nil, "c_UMG_System_Unlock_Popup:OnShow FeatureInfo Error FeatureID:%s", tostring(self.FeatureID))
  end
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_System_Unlock_Popup:OnHidden()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
end

function c_UMG_System_Unlock_Popup:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Skip_Text", 1010000149)
  else
    self:SetWidgetLuaBindingLocalizedText("Txt_Skip_Text", 1900999014)
  end
end

function c_UMG_System_Unlock_Popup:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
  self.WidgetBinding.Img_Icon_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_System_Unlock_Popup:BindEvent_Btn_Skip_OnClicked()
  self.ParentSubModule:GetSubModuleSystem("SystemUnlockPopup"):RemovePopUpCur()
end

function c_UMG_System_Unlock_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:BindEvent_Btn_Skip_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      self:BindEvent_Btn_Skip_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self:BindEvent_Btn_Skip_OnClicked()
      return true
    end
  end
  return false
end

return c_UMG_System_Unlock_Popup
