local c_UMG_Common_Btn_Home = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Btn_Home:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InputPrompt_Home_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Home_Txt_Key_Text", 1000001002)
  self.ViewModel:RegisterHomeBtn(self.ControllerID)
  self.RootControllerID = _SP.UIManager:GetRootUserWidgetID(self.ControllerID)
  self.RootController = self.ViewModel:GetWidgetLuaObjectByID(self.RootControllerID)
  if self.RootController and self.RootController.RegisterCommonOutAnimationEndDelegate then
    self.CommonOutAnimationEndDelegateID = self.RootController:RegisterCommonOutAnimationEndDelegate(self, self.OnRootControllerCommonOutAnimEnd)
  end
end

function c_UMG_Common_Btn_Home:OnUnInitialize()
  if self.RootController and self.CommonOutAnimationEndDelegateID and self.RootController.UnRegisterCommonOutAnimationEndDelegate then
    self.RootController:UnRegisterCommonOutAnimationEndDelegate(self.CommonOutAnimationEndDelegateID)
    self.CommonOutAnimationEndDelegateID = nil
  end
  self.ViewModel:UnRegisterHomeBtn(self.ControllerID)
end

function c_UMG_Common_Btn_Home:OnShow()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.RootController then
    self.RootController.bHomeKeyValid = true
  end
  self.WidgetBP.InputPrompt_Home:SetShowProgress(true)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.HomeKeyValidChangedHandle = _SP.UIManager:RegisterHomeKeyValidChanged(self, self.OnHomeKeyValidChanged)
  self:RegisterLongPressPerform()
end

function c_UMG_Common_Btn_Home:OnHidden()
  if self.RootController then
    if self.RootController.bIsShow then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.RootController.bHomeKeyValid = false
  end
  self:UnRegisterLongPressPerform()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.HomeKeyValidChangedHandle then
    _SP.UIManager:UnRegisterHomeKeyValidChanged(self.HomeKeyValidChangedHandle)
    self.HomeKeyValidChangedHandle = nil
  end
end

function c_UMG_Common_Btn_Home:RegisterLongPressPerform()
  if self.RootController then
    self.WidgetBP.InputPrompt_Home:SetGamepadObserveKey(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B, self.RootController.ControllerID)
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Common_Btn_Home:UnRegisterLongPressPerform(bCollapsedKey)
  self.WidgetBP.InputPrompt_Home:SetGamepadObserveKey(0, -1)
  if bCollapsedKey then
    self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  end
end

function c_UMG_Common_Btn_Home:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    if self.RootController and self.RootController:IsHomeKeyValid() then
      self:SetWidgetLuaBindingValue("InputPrompt_Home_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("InputPrompt_Home_Visibility", UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetWidgetLuaBindingValue("InputPrompt_Home_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_Btn_Home:OnHomeKeyValidChanged(bValid)
  if self.RootController then
    self.RootController.bHomeKeyValid = bValid
  end
  if bValid then
    self:RegisterLongPressPerform()
  else
    self:UnRegisterLongPressPerform()
  end
end

function c_UMG_Common_Btn_Home:OnRootControllerCommonOutAnimEnd()
  self.WidgetBP.InputPrompt_Home:SetShowProgress(false)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Common_Btn_Home:BindEvent_Btn_ClickArea_OnClicked()
  if self.RootController then
    self.RootController:OnExitBackToHud_ControllerBase()
  end
end

return c_UMG_Common_Btn_Home
