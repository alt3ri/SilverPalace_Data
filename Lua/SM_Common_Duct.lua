local SM_Common_Duct = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Duct.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Duct/SMC_Common_Duct"):New()
SM_Common_Duct.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Duct/SL_Common_Duct"):New()

function SM_Common_Duct:OnConstruct(MainModuleConfig)
end

function SM_Common_Duct:OnInitialize(MainModuleConfig)
end

function SM_Common_Duct:OnUnInitialize()
end

function SM_Common_Duct:NeedAutoTickSystem()
  return true
end

function SM_Common_Duct:IsPauseTypeEnabled(PauseType)
  local PauseTypes = self.SubModuleConfig.PauseTypes
  return nil ~= PauseTypes and true == PauseTypes[PauseType]
end

function SM_Common_Duct:ApplyGlobalPauseToSubSystems(bIsPause)
  for _, SubSystem in pairs(self.SubSystems) do
    if SubSystem.SetGlobalPause ~= nil then
      SubSystem:SetGlobalPause(bIsPause)
    end
  end
end

function SM_Common_Duct:EnterPause(PauseType)
  if self.bGlobalPaused == true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  self.bGlobalPaused = true
  self:ApplyGlobalPauseToSubSystems(true)
end

function SM_Common_Duct:ExitPause(PauseType)
  if self.bGlobalPaused ~= true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  for Type in pairs(self.SubModuleConfig.PauseTypes) do
    if self:IsGlobalSystemPauseActive(Type) then
      return
    end
  end
  self.bGlobalPaused = nil
  self:ApplyGlobalPauseToSubSystems(false)
end

function SM_Common_Duct:RequestUnlockWindRoadByCost()
  self:GetSubModuleSystem("DuctSystem"):RequestUnlockWindRoadByCost()
end

function SM_Common_Duct:SetDuctNavigation(DuctID, bRetainBefore)
  self:GetSubModuleSystem("DuctSystem"):SetDuctNavigation(DuctID, bRetainBefore)
end

function SM_Common_Duct:GetRelativeTeleportPointID(DuctID)
  return self:GetSubModuleSystem("DuctSystem"):GetRelativeTeleportPointID(DuctID)
end

function SM_Common_Duct:RegisterDuctStateChange(luaobject, callback, ...)
  if self.SubSystems.DuctSystem.OnDuctStateChangeDelegate then
    return self.SubSystems.DuctSystem.OnDuctStateChangeDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_Duct:UnregisterDuctStateChange(bindID)
  if self.SubSystems.DuctSystem.OnDuctStateChangeDelegate then
    self.SubSystems.DuctSystem.OnDuctStateChangeDelegate:UnRegister(bindID)
  end
end

function SM_Common_Duct:GetDuctActorType(InstanceID)
  return self:GetSubModuleSystem("DuctSystem"):GetDuctActorType(InstanceID)
end

function SM_Common_Duct:GetDuctLockState(InstanceID)
  return self:GetSubModuleSystem("DuctSystem"):GetDuctState(InstanceID)
end

function SM_Common_Duct:GetDuctIconID(InstanceID)
  return self:GetSubModuleSystem("DuctSystem"):GetDuctIconID(InstanceID)
end

function SM_Common_Duct:GetDuctIconInfo(InstanceID)
  return self:GetSubModuleSystem("DuctSystem"):GetDuctIconInfo(InstanceID)
end

function SM_Common_Duct:GetMapTagTypeByID(InstanceID)
  return self:GetSubModuleSystem("DuctSystem"):GetMapTagTypeByID(InstanceID)
end

return SM_Common_Duct
