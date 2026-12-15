local c_UMG_Popup_Description = _SP.MakeClass("Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_SubPopupBase")

function c_UMG_Popup_Description:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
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

function c_UMG_Popup_Description:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_Popup_Description:OnShow()
  self:OnShow_Base()
end

function c_UMG_Popup_Description:OnHidden()
  self:OnHidden_Base()
end

function c_UMG_Popup_Description:InitData(args, bUpdate)
  self:InitData_Base(args, bUpdate)
end

return c_UMG_Popup_Description
