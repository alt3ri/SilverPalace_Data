local SM_S_StealthTakedown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_S_StealthTakedown.SubModuleConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_StealthTakedown/SMC_S_StealthTakedown"):New()
SM_S_StealthTakedown.SystemListConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_StealthTakedown/SL_S_StealthTakedown"):New()

function SM_S_StealthTakedown:OnConstruct(MainModuleConfig)
  local SystemParameters = self.MainModule:GetCurrentSwitcherParamTable()
  if nil ~= SystemParameters then
    self.OwnerSystem = SystemParameters.OwnerSystem
    if nil ~= self.OwnerSystem then
      self.OwnerSystem.GameplayImpl = self.SubSystems.StealthTakedownGameplay
    end
    if nil ~= SystemParameters.GameplayID then
      self.SubSystems.StealthTakedownGameplay.GameplayID = SystemParameters.GameplayID
    end
  end
end

function SM_S_StealthTakedown:OnInitialize(MainModuleConfig)
end

function SM_S_StealthTakedown:OnUnInitialize()
end

function SM_S_StealthTakedown:OnSubModuleActive(WaitingList)
  _SP.Logger.Log(string.format("SM_S_StealthTakedown:OnSubModuleActive"))
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Jump, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.StealthTakedown)
end

function SM_S_StealthTakedown:GetClosestAssassinatableNPCID()
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    return System:GetClosestAssassinatableNPCID()
  else
    _SP.Logger.LogWarn(string.format("SM_S_StealthTakedown:GetClosestAssassinatableNPCID, System is nil"))
    return nil
  end
end

function SM_S_StealthTakedown:GetStealthTakedownSystem()
  return self:GetSubModuleSystem("StealthTakedownGameplay")
end

function SM_S_StealthTakedown:RegisterAssassinateBegin(luaobject, callback, ...)
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    return System:RegisterAssassinateBegin(luaobject, callback, ...)
  end
end

function SM_S_StealthTakedown:UnRegisterAssassinateBegin(BindID)
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    System:UnRegisterAssassinateBegin(BindID)
  end
end

function SM_S_StealthTakedown:RegisterAssassinateEnd(luaobject, callback, ...)
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    return System:RegisterAssassinateEnd(luaobject, callback, ...)
  end
end

function SM_S_StealthTakedown:UnRegisterAssassinateEnd(BindID)
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    System:UnRegisterAssassinateEnd(BindID)
  end
end

function SM_S_StealthTakedown:IsCurrentAssassnateNPCIDAlreadyShowAssassinationMark()
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    return System:IsCurrentAssassnateNPCIDAlreadyShowAssassinationMark()
  end
  return false
end

function SM_S_StealthTakedown:GetAssassinationMarkWidgetExecutionWidgetAnimPlayedByNPCInstanceID(NPCInstanceID)
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    return System:GetAssassinationMarkWidgetExecutionWidgetAnimPlayedByNPCInstanceID(NPCInstanceID)
  end
  return nil
end

function SM_S_StealthTakedown:MarkAssassinationWidgetExecutionAnimationPlayed(AssassnateNPCID)
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    System:MarkAssassinationWidgetExecutionAnimationPlayed(AssassnateNPCID)
  end
end

function SM_S_StealthTakedown:Debug_GetClosestAssassinatableNPCID()
  local System = self:GetStealthTakedownSystem()
  if nil ~= System then
    local ID = System:GetClosestAssassinatableNPCID()
    if nil ~= ID then
      _SP.Logger.Log(string.format("SM_S_StealthTakedown:GetClosestAssassinatableNPCID:[%d]", ID))
    else
      _SP.Logger.Log(string.format("SM_S_StealthTakedown:GetClosestAssassinatableNPCID, no exist valid NPC"))
    end
  end
end

return SM_S_StealthTakedown
