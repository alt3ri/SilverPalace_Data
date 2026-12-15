local c_UMG_BattleDynamicUI_PopupDifficultySelect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleDynamicUI_PopupDifficultySelect:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_4_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_3_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_2_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_1_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:RegisterBtnDelegate()
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:OnUnInitialize()
  self:UnRegisterBtnDelegate()
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:OnExitKeyExecute()
  self.bExitFromKey = true
  self:Button_Close_OnButtonClicked()
  return true
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:RegisterBtnDelegate()
  self.btn1Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_FilterList_Cell_1.Btn_Click.OnClicked, self, self.CheckBox_1_OnCheckBoxClicked)
  self.btn2Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_FilterList_Cell_2.Btn_Click.OnClicked, self, self.CheckBox_2_OnCheckBoxClicked)
  self.btn3Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_FilterList_Cell_3.Btn_Click.OnClicked, self, self.CheckBox_3_OnCheckBoxClicked)
  self.btn4Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_FilterList_Cell_4.Btn_Click.OnClicked, self, self.CheckBox_4_OnCheckBoxClicked)
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:UnRegisterBtnDelegate()
  if self.btn1Handle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btn1Handle)
  end
  if self.btn2Handle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btn2Handle)
  end
  if self.btn3Handle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btn3Handle)
  end
  if self.btn4Handle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btn4Handle)
  end
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:Init(args)
  self.confirmCallBack = args.confirmCallBack
  self.cancelCallBack = args.cancelCallBack
  self.closeCallBack = args.closeCallBack
  self.luaObject = args.luaObject
  self.selectedIndex = args.selectedIndex or 1
  self.selectBtnTransIDs = {
    1010300287,
    1010300288,
    1010300289,
    1010300290
  }
  self.selectTipTransIDs = {
    1010300298,
    1010300299,
    1010300300,
    1010300301
  }
  self:UpdateStaticText()
  self.bCloseType = ""
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:UpdateStaticText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010300286)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300251))
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300252))
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Right\"/>")
  for i = 1, 4 do
    self:SetWidgetLuaBindingLocalizedText(table.concat({
      "UMG_FilterList_Cell_",
      i,
      "_Text_Filter_Text"
    }), self.selectBtnTransIDs[i])
    self.WidgetBP["UMG_FilterList_Cell_" .. i].UMG_Common_CheckBox_Single:WBPSetActive(i == self.selectedIndex)
    self.WidgetBP["UMG_FilterList_Cell_" .. i]:WBPSetState(1)
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Description_Text", self.selectTipTransIDs[self.selectedIndex])
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:Button_Cancel_OnButtonClicked()
  self.bCloseType = "cancel"
  self:ClosePopup()
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:Button_Confirm_OnButtonClicked()
  self.bCloseType = "confirm"
  self:ClosePopup()
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:Button_Close_OnButtonClicked()
  self.bCloseType = "close"
  self:ClosePopup()
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:ClosePopup()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:CheckBox_1_OnCheckBoxClicked()
  self:CheckSingle(1)
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:CheckBox_2_OnCheckBoxClicked()
  self:CheckSingle(2)
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:CheckBox_3_OnCheckBoxClicked()
  self:CheckSingle(3)
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:CheckBox_4_OnCheckBoxClicked()
  self:CheckSingle(4)
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:CheckSingle(index)
  if index == self.selectedIndex then
    return
  end
  self.WidgetBP["UMG_FilterList_Cell_" .. self.selectedIndex].UMG_Common_CheckBox_Single:WBPSetActive(false)
  self.WidgetBP["UMG_FilterList_Cell_" .. index].UMG_Common_CheckBox_Single:WBPSetActive(true)
  self:SetWidgetLuaBindingLocalizedText("Text_Description_Text", self.selectTipTransIDs[index])
  self.selectedIndex = index
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self:CheckSingle(self.selectedIndex)
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect:OnHidden()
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

function c_UMG_BattleDynamicUI_PopupDifficultySelect:GetNavigationCustomDefaultFocus()
  return self.WidgetBP["UMG_FilterList_Cell_" .. self.selectedIndex]
end

return c_UMG_BattleDynamicUI_PopupDifficultySelect
