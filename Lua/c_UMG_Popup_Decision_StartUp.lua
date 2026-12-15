local c_UMG_Popup_Decision_StartUp = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_Decision_StartUp:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Popup_Decision_StartUp:OnUnInitialize()
end

function c_UMG_Popup_Decision_StartUp:OnShow()
  self.bClose = false
end

function c_UMG_Popup_Decision_StartUp:OnHidden()
end

function c_UMG_Popup_Decision_StartUp:InitData_Base(args, bUpdate)
  self.SwitcherHandle = args.SwitcherHandle
  self.params = args
  local tempparams = self.params
  self.confirmCallBack = tempparams.confirmCallBack
  self.cancelCallBack = tempparams.cancelCallBack
  self.closeCallBack = tempparams.closeCallBack
  self.luaObject = tempparams.luaObject
  self.dates = tempparams.dates or {}
  self.WidgetBP.UMG_Popup_Top_Decision.UMG_Common_Btn_CloseGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_Decision_TextBlock_Title_Text", tempparams.title or "")
  self:SetWidgetLuaBindingValue("TextBlock_Content_Text", tempparams.content or "")
  self:SetIsVisible()
  self.ConfirmDescId = tempparams.ConfirmDescId or 1000002001
  self.CancelDescId = tempparams.CancelDescId or 1010300232
  self:UpdateButtonText()
  if bUpdate then
  end
end

function c_UMG_Popup_Decision_StartUp:SetIsVisible()
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Visibility", self.cancelCallBack ~= nil and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Visibility", (nil ~= self.confirmCallBack or self.cancelCallBack == nil) and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Popup_Decision_StartUp:UpdateButtonText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", self.CancelDescId)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", self.ConfirmDescId)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001001)
end

function c_UMG_Popup_Decision_StartUp:ClosePopup()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Popup_Decision_StartUp:CallFunction_Base(CloseType)
  if "confirm" == CloseType then
    if self.confirmCallBack then
      self.confirmCallBack(self.luaObject, self.dates)
    end
  elseif "cancel" == CloseType and self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
end

function c_UMG_Popup_Decision_StartUp:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:CallFunction_Base("cancel")
  self:ClosePopup()
end

function c_UMG_Popup_Decision_StartUp:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  self:CallFunction_Base("confirm")
  self:ClosePopup()
end

return c_UMG_Popup_Decision_StartUp
