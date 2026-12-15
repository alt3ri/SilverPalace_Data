local c_UMG_Popup_SubPopupBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_SubPopupBase:OnInitialize_Base()
end

function c_UMG_Popup_SubPopupBase:OnUnInitialize_Base()
end

function c_UMG_Popup_SubPopupBase:OnShow_Base()
  self.bClose = false
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_Popup_SubPopupBase:OnHidden_Base()
  self.SwitcherHandle = nil
end

function c_UMG_Popup_SubPopupBase:InitData_Base(args, bUpdate)
  self.SwitcherHandle = args.SwitcherHandle
  self.params = {}
  if self.SwitcherHandle then
    self.params = args.ActiveParams.CommonDialog
  else
    self.params = args
  end
  local tempparams = self.params
  self.confirmCallBack = tempparams.confirmCallBack
  self.cancelCallBack = tempparams.cancelCallBack
  self.closeCallBack = tempparams.closeCallBack
  self.luaObject = tempparams.luaObject
  self.isNotShowClose = tempparams.isNotShowClose or false
  self.isDisableQuickKeyClose = tempparams.isDisableQuickKeyClose or false
  self.dates = tempparams.dates or {}
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_Decision_TextBlock_Title_Text", tempparams.title or "")
  self:SetWidgetLuaBindingValue("TextBlock_Content_Text", tempparams.content or "")
  self:SetIsVisible()
  self.ConfirmDescId = tempparams.ConfirmDescId or 1000002001
  self.CancelDescId = tempparams.CancelDescId or 1010300232
  self:UpdateButtonText()
  if bUpdate then
  end
end

function c_UMG_Popup_SubPopupBase:SetIsVisible()
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Visibility", self.cancelCallBack ~= nil and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Visibility", (nil ~= self.confirmCallBack or self.cancelCallBack == nil) and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Popup_SubPopupBase:UpdateButtonText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", self.CancelDescId)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", self.ConfirmDescId)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
end

function c_UMG_Popup_SubPopupBase:ClosePopup_Base()
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:OnRequestCloseDialog(self.WidgetName, self)
  end
end

function c_UMG_Popup_SubPopupBase:CallFunction_Base(CloseType)
  if "confirm" == CloseType then
    if self.confirmCallBack then
      self.confirmCallBack(self.luaObject, self.dates)
    end
  elseif "cancel" == CloseType and self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
end

function c_UMG_Popup_SubPopupBase:OnExitKeyExecute()
  if self.isDisableQuickKeyClose then
    _SP.Logger.LogFormat("c_UMG_Popup_SubPopupBase:OnExitKeyExecute is disable quick key close, reject quick key exit")
    return true
  end
  self:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  return c_UMG_Popup_SubPopupBase.Super.OnExitKeyExecute(self)
end

function c_UMG_Popup_SubPopupBase:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:CallFunction_Base("cancel")
  self:ClosePopup_Base()
end

function c_UMG_Popup_SubPopupBase:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  self:CallFunction_Base("confirm")
  self:ClosePopup_Base()
end

return c_UMG_Popup_SubPopupBase
