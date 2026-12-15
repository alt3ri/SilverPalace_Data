local SM_Common_Safe = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Safe.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Safe/SMC_Common_Safe"):New()
SM_Common_Safe.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Safe/SL_Common_Safe"):New()

function SM_Common_Safe:OnInitialize(MainModuleConfig)
end

function SM_Common_Safe:OnUnInitialize()
end

function SM_Common_Safe:NeedAutoTickSystem()
  return true
end

function SM_Common_Safe:RegisterOnCurrentSafeFinishedEvent(luaobject, callback)
  if self.SubSystems.SafeSystem.OnCurrentSafeFinished then
    local BindId = self.SubSystems.SafeSystem.OnCurrentSafeFinished:Register(luaobject, callback)
    return BindId
  else
    return nil
  end
end

function SM_Common_Safe:UnRegisterOnCurrentSafeFinishedEvent(BindId)
  if self.SubSystems.SafeSystem.OnCurrentSafeFinished then
    self.SubSystems.SafeSystem.OnCurrentSafeFinished:UnRegister(BindId)
  end
end

function SM_Common_Safe:MoveKeyDelta(Delta, bHold)
  self:GetSubModuleSystem("SafeSystem"):OnMoveKeyDelta(Delta, bHold)
end

function SM_Common_Safe:OnMobileDialPressed(Index)
  self:GetSubModuleSystem("SafeSystem"):OnMobileDialPressed(Index)
end

function SM_Common_Safe:MobileMoveKeyDelta(Delta, bHold)
  self:GetSubModuleSystem("SafeSystem"):OnMoveKeyDelta(Delta, bHold, true)
end

function SM_Common_Safe:ExitSafeView()
  local safeSystem = self:GetSubModuleSystem("SafeSystem")
  if safeSystem.CurrentSafeChecked then
    return
  end
  safeSystem:ExitSafeView(true, false)
end

return SM_Common_Safe
