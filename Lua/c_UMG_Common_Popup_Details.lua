local c_UMG_Common_Popup_Details = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Popup_Details:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CurFeatureInfo = {}
  self.RemainFrame = -1
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnDeviceChanged)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Common_Popup_Details:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.OnDeviceChangedHandle = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
end

function c_UMG_Common_Popup_Details:OnShow()
  self:InitData(self.CurFeatureInfo)
  self:ResetScrollOffset()
  self:SetOperationByNextTick()
end

function c_UMG_Common_Popup_Details:OnHidden()
end

function c_UMG_Common_Popup_Details:OnDeviceChanged(Device)
  if 2 == Device then
    self:SetOperationByScroll()
  end
end

function c_UMG_Common_Popup_Details:OnCoreTick(DeltaTime)
  if 0 == self.RemainFrame then
    self:SetOperationByScroll()
    self.RemainFrame = self.RemainFrame - 1
  elseif self.RemainFrame > 0 then
    self.RemainFrame = self.RemainFrame - 1
  end
end

function c_UMG_Common_Popup_Details:SetOperationByNextTick()
  self.RemainFrame = 1
end

function c_UMG_Common_Popup_Details:SetOperationByScroll()
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if self.WidgetBP.ScrollBox_Text.SPScrollBox:GetScrollOffsetOfEnd() > 0 then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false)
  end
end

function c_UMG_Common_Popup_Details:InitData(Args)
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_TextBlock_Title_Text", Args.Title)
  self:SetWidgetLuaBindingValue("TextBlock_Content_Text", Args.Content)
end

function c_UMG_Common_Popup_Details:ResetScrollOffset()
  local ScrollWidget = self.WidgetBP and self.WidgetBP.ScrollBox_Text and self.WidgetBP.ScrollBox_Text.SPScrollBox
  if ScrollWidget then
    ScrollWidget:ScrollToStart()
  end
end

function c_UMG_Common_Popup_Details:ShowFeatureInfoUI(featureKey)
  self.CurFeatureInfo = self:GetParentSubModule():GetFeatureInfo(featureKey)
  self.ViewModel:OpenWidget("UMG_Common_Popup_Details")
end

function c_UMG_Common_Popup_Details:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_Common_Popup_Details:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_Common_Popup_Details")
end

function c_UMG_Common_Popup_Details:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

return c_UMG_Common_Popup_Details
