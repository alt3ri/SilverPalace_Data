local SM_BW_PublicTransit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_PublicTransit.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_PublicTransit/SMC_BW_PublicTransit"):New()
SM_BW_PublicTransit.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_PublicTransit/SL_BW_PublicTransit"):New()

function SM_BW_PublicTransit:NeedAutoTickSystem()
  return true
end

function SM_BW_PublicTransit:OnConstruct(MainModuleConfig)
end

function SM_BW_PublicTransit:OnInitialize(MainModuleConfig)
end

function SM_BW_PublicTransit:OnUnInitialize()
end

function SM_BW_PublicTransit:RegisterObstacleActor(Actor, Radius)
  local PublicTransitManager = self:GetSubModuleSystem("Manager")
  if nil == PublicTransitManager then
    return 0
  end
  return PublicTransitManager:RegisterObstacleActor(Actor, Radius)
end

function SM_BW_PublicTransit:RegisterObstacleTransform(Transform, Radius)
  local PublicTransitManager = self:GetSubModuleSystem("Manager")
  if nil == PublicTransitManager then
    return 0
  end
  return PublicTransitManager:RegisterObstacleTransform(Transform, Radius)
end

function SM_BW_PublicTransit:UpdateObstacleTransform(ObstacleID, NewTransform)
  local PublicTransitManager = self:GetSubModuleSystem("Manager")
  if nil == PublicTransitManager then
    return false
  end
  return PublicTransitManager:UpdateObstacleTransform(ObstacleID, NewTransform)
end

function SM_BW_PublicTransit:DeleteObstacle(ObstacleID)
  local PublicTransitManager = self:GetSubModuleSystem("Manager")
  if nil == PublicTransitManager then
    return false
  end
  return PublicTransitManager:DeleteObstacle(ObstacleID)
end

function SM_BW_PublicTransit:RegisterOnPlayerTransitStateChangeEvent(LuaObject, Callback, ...)
  local PublicTransitManager = self:GetSubModuleSystem("Manager")
  if nil == PublicTransitManager then
    return nil
  end
  return PublicTransitManager:RegisterOnPlayerTransitStateChangeEvent(LuaObject, Callback, ...)
end

function SM_BW_PublicTransit:UnRegisterOnPlayerTransitStateChangeEvent(BindID)
  local PublicTransitManager = self:GetSubModuleSystem("Manager")
  if PublicTransitManager then
    PublicTransitManager:UnRegisterOnPlayerTransitStateChangeEvent(BindID)
  end
end

function SM_BW_PublicTransit:CheckPlayerInTransit()
  local PublicTransitManager = self:GetSubModuleSystem("Manager")
  if nil == PublicTransitManager then
    return false
  end
  return PublicTransitManager.bPlayerInTransit == true
end

return SM_BW_PublicTransit
