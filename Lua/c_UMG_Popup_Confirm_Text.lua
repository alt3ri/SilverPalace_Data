local c_UMG_Popup_Confirm_Text = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_Confirm_Text:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Btn_Primary_Light_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Popup_Confirm_Text:OnUnInitialize()
end

function c_UMG_Popup_Confirm_Text:OnShow()
end

function c_UMG_Popup_Confirm_Text:OnHidden()
end

function c_UMG_Popup_Confirm_Text:Init(Args)
  if nil == Args then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", Args.title)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Content_Text", Args.content)
  if self.confirmCallBack then
    self.confirmCallBack = nil
  end
  self.confirmCallBack = Args.confirmCallBack
end

function c_UMG_Popup_Confirm_Text:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent()
  if not self.WidgetBinding.UMG_Common_Btn_Primary_Light_bDisable and self.confirmCallBack then
    self.confirmCallBack()
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Popup_Confirm_Text:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Popup_Confirm_Text
