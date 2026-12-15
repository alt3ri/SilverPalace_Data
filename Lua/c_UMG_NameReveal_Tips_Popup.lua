local c_UMG_NameReveal_Tips_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NameReveal_Tips_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1000012222)
  self.WidgetBP.UMG_Common_Function_Tip:WBPSetState(2)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Function_Tip_Text_Limit_Text", 1000012224)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_WBPText", 1951000030)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_WBPText", 1951000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", 1000001002)
  self.ControlSys = self.ParentSubModule:GetSubModuleSystem("PopupNameRevealConfirmWindow")
end

function c_UMG_NameReveal_Tips_Popup:OnUnInitialize()
end

function c_UMG_NameReveal_Tips_Popup:OnShow()
end

function c_UMG_NameReveal_Tips_Popup:OnHidden()
end

function c_UMG_NameReveal_Tips_Popup:SetWindowParams(WindowParams)
  self.CallObj = WindowParams.Obj
  self.CallBack = WindowParams.CallBack
  local unlock_desc = WindowParams.UnlockDesc
  local unlock_params = WindowParams.UnlockParams
  if type(unlock_params) == "table" and #unlock_params > 0 then
    local ConditionString = _SP.MultiLanguageManager:TryGetLocalizedText(unlock_desc, nil, table.unpack(unlock_params))
    self:SetWidgetLuaBindingLocalizedText("RichText_Tips_Text", 1000012223, nil, ConditionString)
  else
    self:SetWidgetLuaBindingLocalizedText("RichText_Tips_Text", 1000012223, _SP.LocalizeUtil.LocalizeMark(0), unlock_desc)
  end
end

function c_UMG_NameReveal_Tips_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if self.CallObj and self.CallBack then
    self.CallBack(self.CallObj)
  end
  self.ControlSys:TryExitSystem()
end

function c_UMG_NameReveal_Tips_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_NameReveal_Tips_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ControlSys:TryExitSystem()
end

return c_UMG_NameReveal_Tips_Popup
