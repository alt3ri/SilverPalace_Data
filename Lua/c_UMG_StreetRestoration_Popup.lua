local c_UMG_StreetRestoration_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StreetRestoration_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.System = self:GetSubModuleSystem("MainSystem")
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_Text_InputPrompt_Text", 1755100060)
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.CommonUISubModule then
    self.HUDHandle = self.CommonUISubModule:AddWidgetToHUD(self.WidgetBP, "Overlay_StreetRestorationPopup", UE.EHorizontalAlignment.HAlign_Center, UE.EVerticalAlignment.VAlign_Bottom)
  end
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_StreetRestoration_Popup:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
end

function c_UMG_StreetRestoration_Popup:OnShow()
  local Path = self.System:GetImgPath()
  if Path then
    self.IconLoad:LoadIcon(Path, self, self.OnLoadIcon)
  end
  if self.System and self.System:IsFromStreetRestorationMain() then
    self:PlayAnimation("Paper_In")
  else
    self:PlayAnimation("Normal_In")
  end
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if InputSystem then
    InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.StreetView, true, self, self.BindEvent_Button_Photo_OnClicked)
    self.Handle_InputStateChanged = InputSystem:RegisterOnInputStateChanged(self, self.OnInputStateChanged)
  end
end

function c_UMG_StreetRestoration_Popup:OnEnterWorldState(fromState, toState)
  self.WidgetBP.UMG_InputPrompt_Text:SetVisibility(toState.EWS == UE.EWorldState.EWS_Normal and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_StreetRestoration_Popup:OnHidden()
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if InputSystem then
    InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.StreetView, true, self)
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if nil ~= self.Handle_InputStateChanged and nil ~= InputSystem then
    InputSystem:UnRegisterOnInputStateChanged(self.Handle_InputStateChanged)
    self.Handle_InputStateChanged = nil
  end
end

function c_UMG_StreetRestoration_Popup:OnLoadIcon(Texture)
  if not Texture then
    return
  end
  local photoMaterial = self.WidgetBP.Image_Photo:GetDynamicMaterial()
  photoMaterial:SetTextureParameterValue("FGTexture", Texture)
end

function c_UMG_StreetRestoration_Popup:BindEvent_Button_Photo_OnClicked()
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Paper_Out) then
    return
  end
  self.System:SetWaitToClose(true)
  self:PlayAnimation("Paper_Out")
end

function c_UMG_StreetRestoration_Popup:Paper_Out_OnAnimationEnd()
  self.System:OpenStreetRestorationMainUI()
  self.System:TryExitSystem()
end

function c_UMG_StreetRestoration_Popup:PlayNormalOutAnim()
  self:PlayAnimation("Normal_Out")
end

function c_UMG_StreetRestoration_Popup:Normal_Out_OnAnimationEnd()
  self.System:TryExitSystem()
end

function c_UMG_StreetRestoration_Popup:OnInputDeviceChanged()
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", "<RickTextImage_Input Key=\"StreetView\">")
end

function c_UMG_StreetRestoration_Popup:OnInputStateChanged(InputType)
  self:OnInputDeviceChanged()
end

return c_UMG_StreetRestoration_Popup
