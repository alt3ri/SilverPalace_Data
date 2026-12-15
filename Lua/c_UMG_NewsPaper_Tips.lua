local c_UMG_NewsPaper_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NewsPaper_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self.NewspaperModule = self:GetOtherSubModule("Newspaper")
  self.Info = {}
end

function c_UMG_NewsPaper_Tips:OnUnInitialize()
  self.Info = nil
  self.GetPreciousItemTipSystem = nil
  self.NewspaperModule = nil
end

function c_UMG_NewsPaper_Tips:OnLoadData(TipInfo)
  local MessageID = TipInfo and TipInfo.id or 0
  local MessageConfig
  if self.NewspaperModule == nil or nil == self.NewspaperModule.GetMessageConfig then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Tips:OnLoadData] Newspaper module is unavailable, MessageID=%s", tostring(MessageID))
  else
    MessageConfig = self.NewspaperModule:GetMessageConfig(MessageID)
    if nil == MessageConfig then
      _SP.Logger.LogWarn("[c_UMG_NewsPaper_Tips:OnLoadData] message config is nil, MessageID=%s", tostring(MessageID))
    end
  end
  self.Info = {
    MessageID = MessageID,
    TitleID = MessageConfig and MessageConfig.Title or 0
  }
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

function c_UMG_NewsPaper_Tips:OnShow()
  self:SetInfo(self.Info)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.ParentSubModule:DisableHudSFT(self.WidgetName)
end

function c_UMG_NewsPaper_Tips:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.ParentSubModule:ResetHudSFT(self.WidgetName)
end

function c_UMG_NewsPaper_Tips:SetInfo(Info)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", self.ParentSubModule.SubModuleConfig.TextID_NewspaperNewMessage)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_Text_InputPrompt_Text", 1755100060)
  if Info and Info.TitleID and Info.TitleID > 0 then
    self:SetWidgetLuaBindingLocalizedText("Text_Detail_Text", Info.TitleID)
  end
end

function c_UMG_NewsPaper_Tips:BindEvent_Btn_Click_OnClicked()
  if not (self.Info and self.Info.MessageID) or self.Info.MessageID <= 0 then
    return
  end
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.NewspaperMainUI) then
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("NewspaperMainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "NewspaperMainUI", {
    MessageID = self.Info.MessageID
  }, false)
end

function c_UMG_NewsPaper_Tips:OnInputDeviceChanged(DeviceType)
  if 3 == DeviceType then
    self:SetWidgetLuaBindingValue("Img_Deailt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Img_Deailt_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001009)
  else
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text", "<img id=\"H\"/>")
  end
end

function c_UMG_NewsPaper_Tips:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:BindEvent_Btn_Click_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H then
      self:BindEvent_Btn_Click_OnClicked()
      return true
    end
  end
  return false
end

return c_UMG_NewsPaper_Tips
