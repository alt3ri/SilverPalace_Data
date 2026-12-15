local SM_Common_RomanticDate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RomanticDate.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RomanticDate/SMC_Common_RomanticDate"):New()
SM_Common_RomanticDate.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RomanticDate/SL_Common_RomanticDate"):New()

function SM_Common_RomanticDate:OnInitialize(MainModuleConfig)
end

function SM_Common_RomanticDate:OnUnInitialize()
end

function SM_Common_RomanticDate:NeedAutoTickSystem()
  return true
end

function SM_Common_RomanticDate:EnterRomanticDate(CharacterID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:EnterRomanticDate(CharacterID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
  end
end

function SM_Common_RomanticDate:ExitRomanticDate(Reason)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:ExitRomanticDate(Reason)
  end
end

function SM_Common_RomanticDate:CheckOperationValid()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:CheckOperationValid()
  end
end

function SM_Common_RomanticDate:ExitGameplayBlackBoard()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem.WaitingLoadCount = 0
    RomanticDateSystem:CheckReadyToNextState()
  end
end

function SM_Common_RomanticDate:ChangeRomanticDateInteraction(interactionType, bEnter)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:ChangeRomanticDateInteraction(interactionType, bEnter)
  end
end

function SM_Common_RomanticDate:StartRomanticDateAction(actionID)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:StartRomanticDateAction(actionID)
  end
end

function SM_Common_RomanticDate:StopRomanticDateAction()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:StopRomanticDateAction()
  end
end

function SM_Common_RomanticDate:StartRelyOn()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:StartRelyOn()
  end
end

function SM_Common_RomanticDate:GetRomanticDateFlowState()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:GetRomanticDateFlowState()
  end
end

function SM_Common_RomanticDate:GetRomanticDateInteractionType()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:GetRomanticDateInteractionType()
  end
end

function SM_Common_RomanticDate:IsInRomanticDateState()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:IsInRomanticDateState()
  end
  return false
end

function SM_Common_RomanticDate:IsInRomanticDateGameplay()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:IsInRomanticDateGameplay()
  end
  return false
end

function SM_Common_RomanticDate:UnlockFollowAssistantInteraction()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:UnlockFollowAssistantInteraction()
  end
end

function SM_Common_RomanticDate:RegisterRomanticDateInteractionChanged(luaObject, callback, ...)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:RegisterRomanticDateInteractionChanged(luaObject, callback, ...)
  end
end

function SM_Common_RomanticDate:UnRegisterRomanticDateInteractionChanged(bindID)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:UnRegisterRomanticDateInteractionChanged(bindID)
  end
end

function SM_Common_RomanticDate:RegisterRomanticDateFlowStateChanged(luaObject, callback, ...)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:RegisterRomanticDateFlowStateChanged(luaObject, callback, ...)
  end
end

function SM_Common_RomanticDate:UnRegisterRomanticDateFlowStateChanged(bindID)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:UnRegisterRomanticDateFlowStateChanged(bindID)
  end
end

function SM_Common_RomanticDate:RegisterRomanticDateActorChanged(luaObject, callback, ...)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:RegisterRomanticDateActorChanged(luaObject, callback, ...)
  end
end

function SM_Common_RomanticDate:UnRegisterRomanticDateActorChanged(bindID)
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:UnRegisterRomanticDateActorChanged(bindID)
  end
end

function SM_Common_RomanticDate:GetCharacterID()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    return RomanticDateSystem:GetCharacterID()
  end
  return 0
end

function SM_Common_RomanticDate:TryUnlockFollowAssistantInteraction()
  local RomanticDateSystem = self:GetSubModuleSystem("RomanticDateSystem")
  if RomanticDateSystem then
    RomanticDateSystem:TryUnlockFollowAssistantInteraction()
  end
end

return SM_Common_RomanticDate
