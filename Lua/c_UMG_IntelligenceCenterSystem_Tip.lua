local c_UMG_IntelligenceCenterSystem_Tip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelligenceCenterSystem_Tip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self._inAnimationHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
end

function c_UMG_IntelligenceCenterSystem_Tip:OnUnInitialize()
  if self._inAnimationHandleID then
    self:UnRegisterCommonInAnimationEndDelegate(self._inAnimationHandleID)
    self._inAnimationHandleID = nil
  end
end

function c_UMG_IntelligenceCenterSystem_Tip:InitData(CommonPopupType)
  CommonPopupType = tonumber(CommonPopupType) or 0
  local CommonPopupConfig = self.ParentSubModule.SubModuleConfig.CommonPopup[CommonPopupType]
  if CommonPopupConfig then
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", CommonPopupConfig.LocID)
    self.WidgetBinding.WidgetSwitcher_ActiveWidgetIndex = CommonPopupConfig.ActiveWidgetIndex
  else
    _SP.Logger.LogWarn("c_UMG_IntelligenceCenterSystem_Tip:InitData CommonPopupConfig is nil! CommonPopupType: %s", CommonPopupType)
  end
end

function c_UMG_IntelligenceCenterSystem_Tip:OnShow()
end

function c_UMG_IntelligenceCenterSystem_Tip:OnHidden()
end

function c_UMG_IntelligenceCenterSystem_Tip:_OnCommonInAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
  local DispatchSystem = self:GetSubModuleSystem("IntelligenceCenterDispatchSystem")
  if DispatchSystem then
    DispatchSystem:CloseDepatchFrame()
  end
end

function c_UMG_IntelligenceCenterSystem_Tip:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:_OnCommonInAnimationEnd()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self:_OnCommonInAnimationEnd()
      return true
    end
  end
  return false
end

return c_UMG_IntelligenceCenterSystem_Tip
