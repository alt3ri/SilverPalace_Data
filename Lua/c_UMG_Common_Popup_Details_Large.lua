local c_UMG_Common_Popup_Details_Large = _SP.MakeClass("Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_SubPopupBase")

function c_UMG_Common_Popup_Details_Large:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:OnInitialize_Base()
end

function c_UMG_Common_Popup_Details_Large:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_Common_Popup_Details_Large:OnShow()
  self:OnShow_Base()
  self:ResetScrollOffset()
end

function c_UMG_Common_Popup_Details_Large:OnHidden()
  self:OnHidden_Base()
end

function c_UMG_Common_Popup_Details_Large:InitData(args, bUpdate)
  self:InitData_Base(args, bUpdate)
  self:ExtraParam(args)
end

function c_UMG_Common_Popup_Details_Large:ExtraParam(Args)
  local Params = Args.SwitcherHandle and Args.ActiveParams.CommonDialog or Args
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_TextBlock_Title_Text", Params.title or "")
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility", self.isNotShowClose and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
end

function c_UMG_Common_Popup_Details_Large:ResetScrollOffset()
  local ScrollWidget = self.WidgetBP and self.WidgetBP.ScrollBox_Text and self.WidgetBP.ScrollBox_Text.SPScrollBox
  if ScrollWidget then
    ScrollWidget:SetSPScrollOffset(0)
  end
end

function c_UMG_Common_Popup_Details_Large:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:ClosePopup_Base()
end

return c_UMG_Common_Popup_Details_Large
