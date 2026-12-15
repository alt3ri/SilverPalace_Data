local s_CSM_GCL_ConditionPlayerHoldInput = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide_CheckList/ModuleSystem/s_CSM_GCL_ConditionBase")

function s_CSM_GCL_ConditionPlayerHoldInput:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.InputHandle = {}
end

function s_CSM_GCL_ConditionPlayerHoldInput:OnCondition(Args)
  _SP.Logger.Log("s_CSM_GCL_ConditionPlayerHoldInput:OnCondition")
  if not Args or 0 == #Args then
    _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionPlayerHoldInput:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  local InputSystemSubModule = self.System:GetOtherSubModule("InputSystem")
  if not InputSystemSubModule then
    _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionPlayerHoldInput:OnCondition - InputSystemSubModule is nil")
    self:Trigger()
    return
  end
  for i, InputKey in pairs(Args) do
    local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[InputKey]
    if not InputLogicKey then
      _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionPlayerHoldInput:OnCondition InputLogicKey invalid. InputLogicKey: %s", InputKey)
    else
      self.InputHandle[#self.InputHandle + 1] = InputSystemSubModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey[InputKey], UE.ESPInputTriggerType.Hold, self, self.OnInputKeyPressed)
    end
  end
end

function s_CSM_GCL_ConditionPlayerHoldInput:OnUnInit()
  local InputSystemSubModule = self.System:GetOtherSubModule("InputSystem")
  if not InputSystemSubModule then
    _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionPlayerHoldInput:OnUnInit - InputSystemSubModule is nil")
  else
    for k, Handle in pairs(self.InputHandle) do
      InputSystemSubModule:UnBindLogicKeyEvent(Handle)
      self.InputHandle[k] = nil
    end
  end
end

function s_CSM_GCL_ConditionPlayerHoldInput:OnInputKeyPressed()
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System s_CSM_GCL_ConditionPlayerHoldInput:OnInputKeyPressed")
  self:Trigger()
end

return _SP.LuaClass(s_CSM_GCL_ConditionPlayerHoldInput)
