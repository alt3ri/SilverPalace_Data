local c_UMG_Popup_Description_Download = _SP.MakeClass("Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_SubPopupBase")

function c_UMG_Popup_Description_Download:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:OnInitialize_Base()
end

function c_UMG_Popup_Description_Download:ExtraParam(Params)
  local params = {}
  if Params.SwitcherHandle then
    params = Params.ActiveParams.CommonDialog
  else
    params = Params
  end
  if params and params.downloadTips then
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Text_Limit_Text", params.downloadTips)
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Text_Limit_Text", "")
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP and self.WidgetBP.UMG_Common_Function_Tip then
    self.WidgetBP.UMG_Common_Function_Tip:WBPSetState(0)
  end
end

function c_UMG_Popup_Description_Download:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_Popup_Description_Download:OnShow()
  self:OnShow_Base()
end

function c_UMG_Popup_Description_Download:OnHidden()
  self:OnHidden_Base()
end

function c_UMG_Popup_Description_Download:InitData(args, bUpdate)
  self:InitData_Base(args, bUpdate)
  self:ExtraParam(args)
end

return c_UMG_Popup_Description_Download
