local ScenarioActionRequestPlayerBinding = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionRequestPlayerBinding:Execute()
  local Player = self:GetPlayer()
  if not Player or not Player.bPlayerBindingSuccess then
    self:SetFinish()
    return
  end
  self.PlayerBindingEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScenarioPlayerBindingFinished, self, self.OnScenarioPlayerBindingFinishedEvent)
  self.ScenarioInstanceID = Player.ScenarioInstanceID
  local ScenarioMgr = Player:GetScenarioPlayerManager()
  if nil == ScenarioMgr then
    self:OnReset()
    self:SetFinish()
    return
  end
  _SP.Logger.Log("ScenarioActionRequestPlayerBinding:Execute: ScenarioInstanceID:" .. tostring(self.ScenarioInstanceID))
  local bNotImmediateBindingPlayer = false
  if Player.InstanceConfigTable and Player.InstanceConfigTable[1] then
    bNotImmediateBindingPlayer = Player.InstanceConfigTable[1].bNotImmediateBindingPlayer == true
  end
  ScenarioMgr:RequestPlayerBinding(self.ScenarioInstanceID, bNotImmediateBindingPlayer)
end

function ScenarioActionRequestPlayerBinding:OnScenarioPlayerBindingFinishedEvent(InstanceId)
  if InstanceId ~= self.ScenarioInstanceID then
    return
  end
  self:OnReset()
  self:SetFinish()
  _SP.Logger.Log("ScenarioActionRequestPlayerBinding:OnScenarioPlayerBindingFinishedEvent: ScenarioInstanceID:" .. tostring(self.ScenarioInstanceID))
end

function ScenarioActionRequestPlayerBinding:OnReset()
  if self.PlayerBindingEventID ~= nil and self.PlayerBindingEventID > 0 then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PlayerBindingEventID)
  end
  self.PlayerBindingEventID = nil
end

return ScenarioActionRequestPlayerBinding
