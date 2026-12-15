local SceneWidgetControllerBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function SceneWidgetControllerBase:SetComponentText_Scenario_Temp(ComponentName, ScenarioID)
  if self.WidgetBP == nil or self.WidgetBP:IsValid() == false then
    _SP.UIManager:UIWarning("SceneWidgetControllerBase:SetComponentText_Scenario_Temp AfterDestroyed SceneWidgetComponentID : %s", tostring(self.SceneWidgetComponentID))
    return
  end
  if nil == self.DelegateHandler_LanguageChanged then
    self.DelegateHandler_LanguageChanged = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  end
  local ScenarioLocalizedText = _SP.LocalizeUtil.GetScenarioLocalizeText(ScenarioID)
  ScenarioLocalizedText = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText, _SP.LocalizeUtil.GetScenarioArgs())
  self.ComponentSetCache = self.ComponentSetCache or {}
  self.ComponentSetCache[ComponentName] = ScenarioID
  if self.WidgetBP[ComponentName] ~= nil then
    self.WidgetBP[ComponentName]:SetText(ScenarioLocalizedText)
  end
end

function SceneWidgetControllerBase:OnLanguageChanged()
  if self.WidgetBP == nil or self.WidgetBP:IsValid() == false then
    _SP.UIManager:UIWarning("SceneWidgetControllerBase:OnLanguageChanged AfterDestroyed SceneWidgetComponentID : %s", tostring(self.SceneWidgetComponentID))
    return
  end
  for k, v in pairs(self.ComponentSetCache) do
    if self.WidgetBP[k] ~= nil then
      local ScenarioLocalizedText = _SP.LocalizeUtil.GetScenarioLocalizeText(v)
      ScenarioLocalizedText = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText, _SP.LocalizeUtil.GetScenarioArgs())
      self.WidgetBP[k]:SetText(ScenarioLocalizedText)
    end
  end
end

function SceneWidgetControllerBase:OnUnInitialize_SceneWidgetControllerBase()
  if self.DelegateHandler_LanguageChanged ~= nil then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.DelegateHandler_LanguageChanged)
    self.DelegateHandler_LanguageChanged = nil
  end
end

function SceneWidgetControllerBase:TryPlayCommonOutAnim()
  if self.WidgetBP == nil or self.WidgetBP:IsValid() == false then
    _SP.UIManager:UIWarning("SceneWidgetControllerBase:TryPlayCommonOutAnim AfterDestroyed SceneWidgetComponentID : %s", tostring(self.SceneWidgetComponentID))
    return
  end
  if self.WidgetBP and self.WidgetBP.Common_Out then
    if self.WidgetBP:IsAnyAnimationPlaying() then
      self.WidgetBP:StopAllAnimations()
    end
    self:PrepareExit()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    return true
  end
  return false
end

function SceneWidgetControllerBase:PrepareExit()
end

return SceneWidgetControllerBase
