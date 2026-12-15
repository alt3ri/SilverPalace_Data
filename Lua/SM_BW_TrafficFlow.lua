local SM_BW_TrafficFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_TrafficFlow.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_TrafficFlow/SMC_BW_TrafficFlow"):New()
SM_BW_TrafficFlow.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_TrafficFlow/SL_BW_TrafficFlow"):New()

function SM_BW_TrafficFlow:NeedAutoTickSystem()
  return true
end

function SM_BW_TrafficFlow:OnConstruct(MainModuleConfig)
end

function SM_BW_TrafficFlow:OnInitialize(MainModuleConfig)
end

function SM_BW_TrafficFlow:OnUnInitialize()
end

function SM_BW_TrafficFlow:RegisterObstacleActor(Actor, Radius)
  local TrafficFlowManager = self:GetSubModuleSystem("TrafficFlowManager")
  if nil == TrafficFlowManager then
    return 0
  end
  return TrafficFlowManager:RegisterObstacleActor(Actor, Radius)
end

function SM_BW_TrafficFlow:RegisterObstacleTransform(Transform, Radius)
  local TrafficFlowManager = self:GetSubModuleSystem("TrafficFlowManager")
  if nil == TrafficFlowManager then
    return 0
  end
  return TrafficFlowManager:RegisterObstacleTransform(Transform, Radius)
end

function SM_BW_TrafficFlow:UpdateObstacleTransform(ObstacleID, NewTransform)
  local TrafficFlowManager = self:GetSubModuleSystem("TrafficFlowManager")
  if nil == TrafficFlowManager then
    return false
  end
  return TrafficFlowManager:UpdateObstacleTransform(ObstacleID, NewTransform)
end

function SM_BW_TrafficFlow:DeleteObstacle(ObstacleID)
  local TrafficFlowManager = self:GetSubModuleSystem("TrafficFlowManager")
  if nil == TrafficFlowManager then
    return false
  end
  return TrafficFlowManager:DeleteObstacle(ObstacleID)
end

return SM_BW_TrafficFlow
