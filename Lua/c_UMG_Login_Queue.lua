local c_UMG_Login_Queue = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Login_Queue:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ShowWaingNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ShowWaitingCountdown = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PromptContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = UE.ESlateVisibility.Collapsed
  self.Handles = {}
  self.WidgetBP.UMG_Btn.Btn_1.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Bottom"))
  self.WidgetBP.UMG_Btn.Btn_2.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Left"))
end

function c_UMG_Login_Queue:OnUnInitialize()
end

function c_UMG_Login_Queue:OnShow()
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  self.Handles.DelUpdateQueueInfo = LoginQueueSystem:RegisterDelUpdateQueueInfo(self, self.UpdateWaitingPrompt)
  self:UpdateWaitingPromptInformation(LoginQueueSystem:GetCurQueuePos(), LoginQueueSystem:GetRemainTime())
end

function c_UMG_Login_Queue:OnHidden()
  _SP.Logger.Log("[LoginProcedure] c_UMG_Login_Queue:OnHidden - queue popup hidden")
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  if self.Handles.DelUpdateQueueInfo then
    LoginQueueSystem:UnregisterDelUpdateQueueInfo(self.Handles.DelUpdateQueueInfo)
    self.Handles.DelUpdateQueueInfo = nil
  end
end

function c_UMG_Login_Queue:SetNewShowData(InData)
  self.CallbackObject = InData.CallbackObject
  self.CancelCallBack = InData.CancelCallBack
  self.ConfirmCallBack = InData.ConfirmCallBack
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_TextBlock_Title_Text", InData.Title or "")
  self:SetWidgetLuaBindingValue("Text_PromptContent", InData.Content or "")
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", InData.ConfirmContentID or 1010300233)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Text_Info_Text", InData.CancelContentID or 1010300232)
end

function c_UMG_Login_Queue:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_Login_Queue")
  if self.CallbackObject and self.CancelCallBack then
    self.CancelCallBack(self.CallbackObject)
  end
end

function c_UMG_Login_Queue:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_Login_Queue")
  if self.CallbackObject and self.ConfirmCallBack then
    self.ConfirmCallBack(self.CallbackObject)
  end
end

function c_UMG_Login_Queue:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
end

function c_UMG_Login_Queue:UpdateWaitingPrompt(CurrentSorting, InCountdown, bSucceed, ErrStr)
  if bSucceed then
    self:UpdateWaitingPromptInformation(CurrentSorting, InCountdown)
  end
end

function c_UMG_Login_Queue:UpdateWaitingPromptInformation(CurrentSorting, InCountdown)
  local WaitNumberText = self.GetTextUseID(1010000098)
  local WaitNumber = string.gsub(WaitNumberText, "{0}", tostring(CurrentSorting or 999))
  self:SetWidgetLuaBindingValue("Text_ShowWaingNumber", self.GetTextUseID(1010000097) .. WaitNumber)
  self:SetWidgetLuaBindingValue("Text_ShowWaitingCountdown", self:MinutesToTime(InCountdown))
end

function c_UMG_Login_Queue:OnUINavigationHappened(WidgetPath, bIsTrigger, DirectionFor, CurrentNavigationInfo)
  if bIsTrigger then
    if DirectionFor == _SP.UIManager.UIManagerConfig.UINavigationEvent.Exit then
      self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
    elseif DirectionFor == _SP.UIManager.UIManagerConfig.UINavigationEvent.Enter then
      self:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
    end
  end
end

function c_UMG_Login_Queue.GetTextUseID(TextID)
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID)
end

function c_UMG_Login_Queue:MinutesToTime(InSeconds)
  if nil == InSeconds or InSeconds < 0 then
    return self.GetTextUseID(1010000099) .. self.GetTextUseID(1010000103)
  end
  local Hours = math.floor(InSeconds / 3600)
  local Minutes = math.floor(InSeconds % 3600 / 60)
  if 0 == Hours and 0 == Minutes then
    Minutes = 1
  end
  local Outstr = self.GetTextUseID(1010000099)
  if Hours > 0 then
    local HoutText = self.GetTextUseID(1010000100)
    Outstr = Outstr .. string.gsub(HoutText, "{0}", tostring(Hours))
  end
  local MinuteText = self.GetTextUseID(1010000101)
  Outstr = Outstr .. string.gsub(MinuteText, "{0}", tostring(Minutes))
  return Outstr
end

function c_UMG_Login_Queue:ReplaceButtonIcon(ButtonName)
  return "<img id=\"" .. tostring(ButtonName) .. "\"/>"
end

return c_UMG_Login_Queue
