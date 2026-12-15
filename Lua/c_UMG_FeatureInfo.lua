local c_UMG_FeatureInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FeatureInfo:OnInitialize()
  self.CurFeatureInfoKey = ""
  self.CurFeatureInfo = {}
  self.RemainFrame = -1
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnDeviceChanged)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_FeatureInfo:OnUnInitialize()
  if self.LoadAssetHandlers then
    _SP.LoadManager:ReleaseLoadHandle(self.LoadAssetHandlers)
    self.LoadAssetHandlers = nil
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.OnDeviceChangedHandle = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
end

function c_UMG_FeatureInfo:OnDeviceChanged(Device)
  if 2 == Device then
    self:SetOperationByScroll()
  end
end

function c_UMG_FeatureInfo:OnCoreTick(DeltaTime)
  if 0 == self.RemainFrame then
    self:SetOperationByScroll()
    self.RemainFrame = self.RemainFrame - 1
  elseif self.RemainFrame > 0 then
    self.RemainFrame = self.RemainFrame - 1
  end
end

function c_UMG_FeatureInfo:SetOperationByScroll()
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if self.WidgetBP.UMG_WidgetParser_Content.ScrollBox_list:GetScrollOffsetOfEnd() > 0 then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false)
  end
end

function c_UMG_FeatureInfo:Close_Btn_OnButtonClicked()
  self.ViewModel:CloseWidget("UMG_FeatureInfo")
end

function c_UMG_FeatureInfo:OnShow()
  self.WidgetBP.SPTextBlock_Title:SetText(self.CurFeatureInfo.Title)
  self.WidgetBP.UMG_WidgetParser_Content.RichText:SetText(self.CurFeatureInfo.Content)
  self.WidgetBP.UMG_WidgetParser_Content.ScrollBox_list:ScrollToStart()
  self:SetOperationByNextTick()
end

function c_UMG_FeatureInfo:SetOperationByNextTick()
  self.RemainFrame = 1
end

function c_UMG_FeatureInfo:OnHidden()
end

function c_UMG_FeatureInfo:ShowFeatureInfoUI(featureKey)
  self.CurFeatureInfoKey = featureKey
  self.CurFeatureInfo = self:GetParentSubModule():GetFeatureInfo(featureKey)
  self.ViewModel:OpenWidget("UMG_FeatureInfo")
end

function c_UMG_FeatureInfo:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.UIUtil.SPScrollBoxNavigationHappened(self.WidgetBP.UMG_WidgetParser_Content.ScrollBox_list, UIInputEvent.AxisValue)
    return true
  end
  return false
end

function c_UMG_FeatureInfo:OnExitKeyExecute()
  self.bExitFromKey = true
  self:Close_Btn_OnButtonClicked()
end

return c_UMG_FeatureInfo
