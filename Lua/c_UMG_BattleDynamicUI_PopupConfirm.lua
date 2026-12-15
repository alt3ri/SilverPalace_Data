local c_UMG_BattleDynamicUI_PopupConfirm = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleDynamicUI_PopupConfirm:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_BattleDynamicUI_PopupConfirm:OnUnInitialize()
end

function c_UMG_BattleDynamicUI_PopupConfirm:OnExitKeyExecute()
  self.bExitFromKey = true
  self:Button_Close_OnButtonClicked()
  return true
end

function c_UMG_BattleDynamicUI_PopupConfirm:Init(args)
  self.confirmCallBack = args.confirmCallBack
  self.cancelCallBack = args.cancelCallBack
  self.closeCallBack = args.closeCallBack
  self.luaObject = args.luaObject
  self.title = args.title or 1010300284
  self.content = args.content or 1010300285
  self.confirmText = args.confirmText or 1010300251
  self.cancelText = args.cancelText or 1010300252
  self:UpdateStaticText()
  self.bCloseType = ""
end

function c_UMG_BattleDynamicUI_PopupConfirm:UpdateStaticText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", self.title)
  self:SetWidgetLuaBindingLocalizedText("Text_Confirm_Text", self.content)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.confirmText))
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.cancelText))
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Right\"/>")
end

function c_UMG_BattleDynamicUI_PopupConfirm:Button_Cancel_OnButtonClicked()
  self.bCloseType = "cancel"
  self:ClosePopup()
end

function c_UMG_BattleDynamicUI_PopupConfirm:Button_Confirm_OnButtonClicked()
  self.bCloseType = "confirm"
  self:ClosePopup()
end

function c_UMG_BattleDynamicUI_PopupConfirm:Button_Close_OnButtonClicked()
  self.bCloseType = "close"
  self:ClosePopup()
end

function c_UMG_BattleDynamicUI_PopupConfirm:ClosePopup()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BattleDynamicUI_PopupConfirm:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
end

function c_UMG_BattleDynamicUI_PopupConfirm:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  if self.bCloseType == "confirm" then
    if self.confirmCallBack then
      self.confirmCallBack(self.luaObject, self.selectedIndex)
    end
  elseif self.bCloseType == "cancel" then
    if self.cancelCallBack then
      self.cancelCallBack(self.luaObject)
    end
  elseif self.bCloseType == "close" and self.closeCallBack then
    self.closeCallBack(self.luaObject)
  end
end

return c_UMG_BattleDynamicUI_PopupConfirm
