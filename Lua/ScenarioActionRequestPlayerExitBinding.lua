local ScenarioActionRequestPlayerExitBinding = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionRequestPlayerExitBinding:Execute()
  local Player = self:GetPlayer()
  if not Player or not Player.bPlayerBindingSuccess then
    self:SetFinish()
    return
  end
  self.PlayerExitBindingEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScenarioPlayerExitBindingFinished, self, self.OnScenarioPlayerExitBindingFinishedEvent)
  self.ScenarioInstanceID = Player.ScenarioInstanceID
  local ScenarioMgr = Player:GetScenarioPlayerManager()
  if nil == ScenarioMgr then
    self:OnReset()
    self:SetFinish()
    return
  end
  _SP.Logger.Log("ScenarioActionRequestPlayerExitBinding:Execute: ScenarioInstanceID:" .. tostring(self.ScenarioInstanceID))
  ScenarioMgr:RequestPlayerExitBinding(self.ScenarioInstanceID)
end

function ScenarioActionRequestPlayerExitBinding:OnScenarioPlayerExitBindingFinishedEvent(InstanceID)
  if InstanceID ~= self.ScenarioInstanceID then
    return
  end
  self:OnReset()
  self:SetFinish()
  _SP.Logger.Log("ScenarioActionRequestPlayerExitBinding:OnScenarioPlayerExitBindingFinishedEvent: ScenarioInstanceID:" .. tostring(self.ScenarioInstanceID))
end

function ScenarioActionRequestPlayerExitBinding:OnReset()
  if self.PlayerExitBindingEventID ~= nil and self.PlayerExitBindingEventID > 0 then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PlayerExitBindingEventID)
  end
  self.PlayerExitBindingEventID = nil
end

return ScenarioActionRequestPlayerExitBinding
