local c_UMG_Popup_Dialog_Dev = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_Dialog_Dev:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DiaTipsTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DiaTipsContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DiaButtonCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DiaButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMGDownLoaded = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShowDownLoaded = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.isNotShowClose = false
end

function c_UMG_Popup_Dialog_Dev:OnUnInitialize()
end

function c_UMG_Popup_Dialog_Dev:Init(args)
  local TitleStr = args.title or ""
  self:SetWidgetLuaBindingValue("DiaTipsTitle", TitleStr)
  local ContentStr = _SP.RichTextUtil.TryRichTextConversation(args.content or "")
  self:SetWidgetLuaBindingValue("DiaTipsContent", ContentStr)
  self.confirmCallBack = args.confirmCallBack
  self.cancelCallBack = args.cancelCallBack
  self.luaObject = args.luaObject
  self.isNotShowClose = args.isNotShowClose or false
  self.dates = args.dates or {}
  local Download = args.Download or nil
  if Download then
    self:SetWidgetLuaBindingValue("UMGDownLoaded", Download)
    self:SetWidgetLuaBindingValue("ShowDownLoaded", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("ShowDownLoaded", UE.ESlateVisibility.Collapsed)
  end
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Confirm, self.confirmCallBack ~= nil or self.cancelCallBack == nil)
  self:SetIsVisible(self.WidgetBP.CommonPopup.SizeBoxClose, self.confirmCallBack ~= nil or self.cancelCallBack == nil)
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Cancel, self.cancelCallBack ~= nil)
  self:SetIsVisible(self.WidgetBP.CommonPopup.SizeBoxClose, self.cancelCallBack ~= nil)
  self:SetIsVisible(self.WidgetBP.CommonPopup.Close_Btn, not self.isNotShowClose)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.ConfirmDescId = args.ConfirmDescId or 1010300233
  self.CancelDescId = args.CancelDescId or 1010300232
  self:UpdateButtonText()
end

function c_UMG_Popup_Dialog_Dev:SetIsVisible(Widget, bShow)
  if not Widget then
    return
  end
  if bShow then
    if Widget.__name == "UButton" then
      Widget:SetVisibility(UE.ESlateVisibility.Visible)
    else
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Popup_Dialog_Dev:Button_Cancel_OnButtonClicked()
  if self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Popup_Dialog_Dev:Button_Confirm_OnButtonClicked()
  if self.confirmCallBack then
    self.confirmCallBack(self.luaObject, self.dates)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Popup_Dialog_Dev:Button_Close_OnButtonClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Popup_Dialog_Dev:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Popup_Dialog_Dev:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_Popup_Dialog_Dev:UpdateButtonText()
  local prefixConfirm = "<RickTextImage_Input Key=\"Gamepad_A\">"
  local prefixCancel = "<RickTextImage_Input Key=\"Gamepad_B\">"
  local ConfirmContext = prefixConfirm .. _SP.MultiLanguageManager:GetLanguageTransData(self.ConfirmDescId)
  local CancelContext = prefixCancel .. _SP.MultiLanguageManager:GetLanguageTransData(self.CancelDescId)
  self:SetWidgetLuaBindingValue("DiaButtonConfirm", ConfirmContext)
  self:SetWidgetLuaBindingValue("DiaButtonCancel", CancelContext)
end

function c_UMG_Popup_Dialog_Dev:OnInputDeviceChanged(InputDevice)
  if 2 == InputDevice then
    self:SetIsVisible(self.WidgetBP.CommonPopup.Close_Btn, false)
  elseif not self.isNotShowClose then
    self:SetIsVisible(self.WidgetBP.CommonPopup.Close_Btn, not self.isNotShowClose)
  end
end

return c_UMG_Popup_Dialog_Dev
