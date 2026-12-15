local BW_FG_FightGuideConditionPlayerInput = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionPlayerInput:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.InputHandle = {}
end

function BW_FG_FightGuideConditionPlayerInput:OnCondition(Args)
  _SP.Logger.Log("BW_FG_FightGuideConditionPlayerInput:OnCondition")
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionPlayerInput:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  local InputSystemSubModule = self.System:GetOtherSubModule("InputSystem")
  if not InputSystemSubModule then
    _SP.Logger.LogError("BW_FG_FightGuideConditionPlayerInput:OnCondition - InputSystemSubModule is nil")
    self:Trigger()
    return
  end
  for i, InputKey in pairs(Args) do
    local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[InputKey]
    if not InputLogicKey then
      _SP.Logger.LogError("BW_FG_FightGuideConditionPlayerInput:OnCondition InputLogicKey invalid. InputLogicKey: %s", InputKey)
    else
      self.InputHandle[#self.InputHandle + 1] = InputSystemSubModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.NewPlayerGuideInFight, _SP.DataManager.DataEnumTypeConfig.InputLogicKey[InputKey], UE.ESPInputTriggerType.Pressed, self, self.OnInputKeyPressed)
    end
  end
end

function BW_FG_FightGuideConditionPlayerInput:OnUnInit()
  local InputSystemSubModule = self.System:GetOtherSubModule("InputSystem")
  if not InputSystemSubModule then
    _SP.Logger.LogError("BW_FG_FightGuideConditionPlayerInput:OnUnInit - InputSystemSubModule is nil")
  else
    for k, Handle in pairs(self.InputHandle) do
      InputSystemSubModule:UnBindLogicKeyEvent(Handle)
      self.InputHandle[k] = nil
    end
  end
end

function BW_FG_FightGuideConditionPlayerInput:OnInputKeyPressed()
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionPlayerInput:OnInputKeyPressed")
  self:Trigger()
end

return _SP.LuaClass(BW_FG_FightGuideConditionPlayerInput)
