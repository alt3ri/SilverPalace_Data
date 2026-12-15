local c_UMG_GachaUI_CeremonyResultShow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_CeremonyResultShow:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.GachaResultModule = self.ParentSubModule
  self.GachaScenarioCeremonySystem = self.GachaResultModule and self.GachaResultModule:GetGachaResultSystem() or nil
  self._ScenarioCeremonySystem = self.GachaResultModule and self.GachaResultModule:GetGachaScenarioCeremonySystem() or nil
  self:_SetBackgroundVisible(false)
  if self._ScenarioCeremonySystem then
    self._FirstScenarioStartedHandle = self._ScenarioCeremonySystem.OnFirstScenarioStartedDelegate:Register(self, self._RefreshBackground)
  end
end

function c_UMG_GachaUI_CeremonyResultShow:OnUnInitialize()
  if self._FirstScenarioStartedHandle and self._ScenarioCeremonySystem and self._ScenarioCeremonySystem.OnFirstScenarioStartedDelegate then
    self._ScenarioCeremonySystem.OnFirstScenarioStartedDelegate:UnRegister(self._FirstScenarioStartedHandle)
  end
  self._FirstScenarioStartedHandle = nil
  self._ScenarioCeremonySystem = nil
end

function c_UMG_GachaUI_CeremonyResultShow:OnShow()
  self:_RefreshBackground()
end

function c_UMG_GachaUI_CeremonyResultShow:_RefreshBackground(SessionToken)
  if not self.bIsShow then
    return
  end
  local System = self._ScenarioCeremonySystem
  if SessionToken and (not System or SessionToken ~= System.SessionToken) then
    return
  end
  self:_SetBackgroundVisible(nil ~= System and System:HasFirstScenarioStarted())
end

function c_UMG_GachaUI_CeremonyResultShow:_SetBackgroundVisible(bVisible)
  if not self.WidgetBP or not self.WidgetBP.Img_Bg then
    _SP.Logger.LogWarn("c_UMG_GachaUI_CeremonyResultShow: Img_Bg is missing")
    return
  end
  local Visibility = bVisible and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.Img_Bg:SetVisibility(Visibility)
  _SP.Logger.LogWithGFrameNumber("c_UMG_GachaUI_CeremonyResultShow: Img_Bg SetVisibility bVisible=%s Target=%s(%s) Actual=%s", tostring(bVisible), bVisible and "HitTestInvisible" or "Collapsed", tostring(Visibility), tostring(self.WidgetBP.Img_Bg:GetVisibility()))
end

function c_UMG_GachaUI_CeremonyResultShow:OnHidden()
  _SP.Logger.LogFormat("c_UMG_GachaUI_CeremonyResultShow:OnHidden")
end

function c_UMG_GachaUI_CeremonyResultShow:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B) then
    return true
  end
  return false
end

return c_UMG_GachaUI_CeremonyResultShow
