local c_UMG_GuideUI_ShortCutTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_ShortCutTips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ShortcutPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ShortcutContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShortcutButtonText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShortcutTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShortcutSkipTextVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ParentModule = self:GetParentSubModule()
  self.BpShortcutSys = self.ParentModule:GetSubModuleSystem("Shortcut")
  self.OnCoreTickHandle = self.BpShortcutSys.OnCoreTickMultiDelegate:Register(self, self.OnCoreTick)
  local UIHandbookModule = self.ParentModule:GetOtherSubModule("UIGraphicHandBook")
  if UIHandbookModule then
    self.ShortcutSys = UIHandbookModule:GetSubModuleSystem("ShortcutManager")
  end
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule then
    self.BottomPopupSystem = BottomPopupModule:GetSubModuleSystem("BottomPopup")
  end
  self:SetWidgetLuaBindingValue("ShortcutSkipTextVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("ShortcutButtonText", 1970000032)
  self.Info = {}
  self.Reason = _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Skip
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:OnInitNavigation()
end

function c_UMG_GuideUI_ShortCutTips:OnInitNavigation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_GuideUI_ShortCutTips:OnUnInitNavigation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_GuideUI_ShortCutTips:OnInputDeviceChanged(InputType)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 2 == InputType and 1000001009 or 1000001207)
end

function c_UMG_GuideUI_ShortCutTips:OnUnInitialize()
  if self.ShortcutSys then
    if self.Reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Skip then
      self.ShortcutSys:StopGuide(self.Reason)
    elseif self.Reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout then
      self.ShortcutSys:StopGuide(self.Reason)
    elseif self.Reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal then
    end
  end
  if self.OnCoreTickHandle then
    self.BpShortcutSys.OnCoreTickMultiDelegate:UnRegister(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.Info = nil
  self.Reason = nil
  self:OnUnInitNavigation()
  _SP.UIManager:EnableInput("ShortCutTips")
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if InputSystem then
    InputSystem:SetAllInputBindingEnableAtState(true, _SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal)
  end
end

function c_UMG_GuideUI_ShortCutTips:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  self:SetWidgetLuaBindingValue("ShortcutPercent", 1 - self.ShortcutSys:GetTimeElapsedPercent())
end

function c_UMG_GuideUI_ShortCutTips:OnShow()
  _SP.UIManager:EnableInput("ShortCutTips")
  if self.ShortcutSys then
    self.BindShortcutSysStopID = self.ShortcutSys:RegisterGuideTimeOutDelegate(self, self.OnShortcutSysStop)
  end
  if self.ShortcutSys then
    self.ShortcutSys:StartGuideTimer()
  end
  local GuideInfo = self.Info.Data.GuideInfo
  self:SetWidgetLuaBindingLocalizedText("ShortcutTitle", GuideInfo.Title)
  self:SetWidgetLuaBindingLocalizedText("ShortcutContent", GuideInfo.Content)
  self.bCoreTick = true
end

function c_UMG_GuideUI_ShortCutTips:OnHidden()
  if self.ShortcutSys and self.BindShortcutSysStopID then
    self.ShortcutSys:UnRegisterGuideTimeOutDelegate(self.BindShortcutSysStopID)
    self.BindShortcutSysStopID = nil
  end
  self.bCoreTick = false
  if self.LoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.LoadHandle)
    self.LoadHandle = nil
  end
end

function c_UMG_GuideUI_ShortCutTips:OnLoadData(TipInfo)
  local GuideInfo = TipInfo.Data.GuideInfo
  self.Info = TipInfo
  self.IconLoader:LoadIcon(GuideInfo.IconPath, self, self.OnImageLoadedFinish)
end

function c_UMG_GuideUI_ShortCutTips:OnImageLoadedFinish(ImageTexture)
  if not ImageTexture then
    return
  end
  if self.WidgetBP.Img_Icon then
    self.WidgetBP.Img_Icon:SetBrushFromTexture(ImageTexture)
  end
  if self.BottomPopupSystem then
    self.BottomPopupSystem:OnLoadDataFinished()
  end
end

function c_UMG_GuideUI_ShortCutTips:OnShortcutSysStop(DelegateID)
  self.Reason = _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout
  if self.BottomPopupSystem then
    self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
  end
end

function c_UMG_GuideUI_ShortCutTips:OnClicked()
  self.Reason = _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal
  if self.BottomPopupSystem then
    _SP.UIManager:DisableInput("ShortCutTips")
    local InputSystem = self:GetOtherSubModule("InputSystem")
    if InputSystem then
      InputSystem:SetAllInputBindingEnableAtState(false, _SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal)
    end
    self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
    self:OnInterface()
  end
end

function c_UMG_GuideUI_ShortCutTips:OnInterface()
  if self.ShortcutSys then
    self.ShortcutSys:ExecuteShortcut()
  end
end

function c_UMG_GuideUI_ShortCutTips:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H then
    if not bIsTrigger then
      self:OnClicked()
    end
    return true
  end
  return false
end

return c_UMG_GuideUI_ShortCutTips
