local lt_Common_TaskAccept_Cond_ScenarioEnd = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskAcceptSystem/AcceptCond/lt_Common_TaskAccept_Cond_Base")

function lt_Common_TaskAccept_Cond_ScenarioEnd:OnInitialize_CallFromBase(ParamsMap)
  self.TargetScenarioID = tonumber(ParamsMap[1])
  if self.TargetScenarioID == nil then
    _SP.Logger.LogError("lt_Common_TaskAccept_Cond_ScenarioEnd:OnInitialize Error.")
    return
  end
  local ScenarioModule = self.ParentSystem:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= self.ScenarioSys then
      self.DelegateHandle_PlayOver = self.ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:Register(self, self.OnPlayOver)
    end
  end
end

function lt_Common_TaskAccept_Cond_ScenarioEnd:OnUnInitialize_CallFromBase()
  if self.DelegateHandle_PlayOver ~= nil and nil ~= self.ScenarioSys then
    self.ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
    self.DelegateHandle_PlayOver = nil
  end
  self.ScenarioSys = nil
end

function lt_Common_TaskAccept_Cond_ScenarioEnd:OnPlayOver(ScenarioID)
  if ScenarioID == self.TargetScenarioID then
    if self.DelegateHandle_PlayOver ~= nil and nil ~= self.ScenarioSys then
      self.ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
      self.DelegateHandle_PlayOver = nil
    end
    _SP.Logger.Log("LC-ScenarioEnd:Success [%s]", tostring(ScenarioID))
    self:OnConditionEnd_Base()
  end
end

return lt_Common_TaskAccept_Cond_ScenarioEnd
