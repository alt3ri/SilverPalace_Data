local c_UMG_UserLogin_Best_Server_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UserLogin_Best_Server_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Server_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Server_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Server_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Decision_TextBlock_Title_Text", 1010310004)
  self:SetWidgetLuaBindingLocalizedText("Txt_Server_Title_Text", 1010310005)
  self:SetWidgetLuaBindingLocalizedText("Txt_Server_Tips_Text", 1010310006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", 1010310008)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Text_Info_Text", 1010310007)
  self.WidgetBP.UMG_Btn.Btn_1.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Bottom"))
  self.WidgetBP.UMG_Btn.Btn_2.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Right"))
end

function c_UMG_UserLogin_Best_Server_Popup:OnUnInitialize()
end

function c_UMG_UserLogin_Best_Server_Popup:OnShow()
end

function c_UMG_UserLogin_Best_Server_Popup:OnHidden()
end

function c_UMG_UserLogin_Best_Server_Popup:SetSeverPopupData(InData)
  self.CallbackObject = InData.CallbackObject
  self.ConfirmCallBack = InData.ConfirmCallBack
  self:SetWidgetLuaBindingValue("Txt_Server_Text", InData.SeverName or "")
end

function c_UMG_UserLogin_Best_Server_Popup:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  if self.CallbackObject and self.ConfirmCallBack then
    self.ConfirmCallBack(self.CallbackObject)
  end
  self.ViewModel:CloseWidget("UMG_UserLogin_Best_Server_Popup")
end

function c_UMG_UserLogin_Best_Server_Popup:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_UserLogin_Best_Server_Popup")
end

function c_UMG_UserLogin_Best_Server_Popup:ReplaceButtonIcon(ButtonName)
  return "<img id=\"" .. tostring(ButtonName) .. "\"/>"
end

return c_UMG_UserLogin_Best_Server_Popup
