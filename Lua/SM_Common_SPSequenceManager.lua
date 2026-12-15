local SM_Common_SPSequenceManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SPSequenceManager.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SPSequenceManager/SMC_Common_SPSequenceManager"):New()
SM_Common_SPSequenceManager.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SPSequenceManager/SL_Common_SPSequenceManager"):New()

function SM_Common_SPSequenceManager:OnInitialize(MainModuleConfig)
end

function SM_Common_SPSequenceManager:OnUnInitialize()
end

function SM_Common_SPSequenceManager:NeedAutoTickSystem()
  return true
end

function SM_Common_SPSequenceManager:RegisterSequenceEventDelegate_Deprecated(luaobj, callback)
  return self.SubSystems.SPSequenceManager:RegisterSequenceEventDelegate_Deprecated(luaobj, callback)
end

function SM_Common_SPSequenceManager:UnRegisterSequenceEventDelegate_Deprecated(BindID)
  self.SubSystems.SPSequenceManager:UnRegisterSequenceEventDelegate_Deprecated(BindID)
end

function SM_Common_SPSequenceManager:RegisterSequenceEventDelegate(SequenceID, luaobj, callback)
  return self.SubSystems.SPSequenceManager:RegisterSequenceEventDelegate(SequenceID, luaobj, callback)
end

function SM_Common_SPSequenceManager:UnRegisterSequenceEventDelegate(SequenceID, BindID)
  self.SubSystems.SPSequenceManager:UnRegisterSequenceEventDelegate(SequenceID, BindID)
end

function SM_Common_SPSequenceManager:BScenario_TriggerOneShotOutPrepareEvent(InSequenceID, Location, Rotation)
  return self.SubSystems.SPSequenceManager:BScenario_TriggerOneShotOutPrepareEvent(InSequenceID, Location, Rotation)
end

function SM_Common_SPSequenceManager:BScenario_TriggerOneShotOutStartBattleEvent(InSequenceID, Location, Rotation)
  return self.SubSystems.SPSequenceManager:BScenario_TriggerOneShotOutStartBattleEvent(InSequenceID, Location, Rotation)
end

function SM_Common_SPSequenceManager:BScenario_TriggerOneShotOutPreStartEvent(InSequenceID, Location, Rotation)
  return self.SubSystems.SPSequenceManager:BScenario_TriggerOneShotOutPreStartEvent(InSequenceID, Location, Rotation)
end

function SM_Common_SPSequenceManager:BScenario_TriggerOneShotOutStartEvent(InSequenceID, Location, Rotation)
  return self.SubSystems.SPSequenceManager:BScenario_TriggerOneShotOutStartEvent(InSequenceID, Location, Rotation)
end

function SM_Common_SPSequenceManager:BScenario_TriggerOneShotOutEndEvent(InSequenceID, Location, Rotation)
  return self.SubSystems.SPSequenceManager:BScenario_TriggerOneShotOutEndEvent(InSequenceID, Location, Rotation)
end

function SM_Common_SPSequenceManager:BScenario_JumpTo(InSequenceID, EventID, Reason)
  return self.SubSystems.SPSequenceManager:BScenario_JumpTo(InSequenceID, EventID, Reason)
end

function SM_Common_SPSequenceManager:GetConstellationSlotUILocations()
  local SPSequenceManager = self:GetSubModuleSystem("SPSequenceManager")
  if SPSequenceManager then
    return SPSequenceManager:GetConstellationSlotUILocations()
  end
end

function SM_Common_SPSequenceManager:SetSceneCaptureRelativeLocation(RelativeLocation)
  return self.SubSystems.SPSequenceManager:SetSceneCaptureRelativeLocation(RelativeLocation)
end

function SM_Common_SPSequenceManager:SetSceneCaptureRelativeLocationX(X)
  return self.SubSystems.SPSequenceManager:SetSceneCaptureRelativeLocationX(X)
end

return SM_Common_SPSequenceManager
