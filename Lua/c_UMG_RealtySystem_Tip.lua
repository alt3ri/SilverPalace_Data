local c_UMG_RealtySystem_Tip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Tip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self._inAnimationHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
end

function c_UMG_RealtySystem_Tip:OnUnInitialize()
  if self._inAnimationHandleID then
    self:UnRegisterCommonInAnimationEndDelegate(self._inAnimationHandleID)
    self._inAnimationHandleID = nil
  end
end

function c_UMG_RealtySystem_Tip:InitData(CommonPopupType, HouseID)
  CommonPopupType = tonumber(CommonPopupType) or 0
  local CommonPopupConfig = self.ParentSubModule.SubModuleConfig.CommonPopup[CommonPopupType]
  if CommonPopupConfig then
    local bIsInterior, TipsLocID = false, CommonPopupConfig.LocID
    local HouseModule = self:GetOtherSubModule("House")
    if HouseModule and HouseID then
      local HouseV2Data = HouseModule:GetHouseV2Data(HouseID)
      if HouseV2Data then
        bIsInterior = HouseV2Data:IsInteriorHouse()
      end
    end
    if bIsInterior and CommonPopupConfig.InteriorLocID then
      TipsLocID = CommonPopupConfig.InteriorLocID
    end
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", TipsLocID)
    self.WidgetBinding.WidgetSwitcher_ActiveWidgetIndex = CommonPopupConfig.ActiveWidgetIndex
  else
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Tip:InitData CommonPopupConfig is nil! CommonPopupType: %s", CommonPopupType)
  end
end

function c_UMG_RealtySystem_Tip:OnShow()
end

function c_UMG_RealtySystem_Tip:OnHidden()
end

function c_UMG_RealtySystem_Tip:_OnCommonInAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_RealtySystem_Tip:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self.ViewModel:CloseWidget(self.WidgetName)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self.ViewModel:CloseWidget(self.WidgetName)
      return true
    end
  end
  return false
end

return c_UMG_RealtySystem_Tip
