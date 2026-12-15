local SM_BW_IntersectionSchedule = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_IntersectionSchedule.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_IntersectionSchedule/SL_BW_IntersectionSchedule"):New()

function SM_BW_IntersectionSchedule:NeedAutoTickSystem()
  return true
end

function SM_BW_IntersectionSchedule:OnConstruct(MainModuleConfig)
  self.NextObstacleID = 0
  self.ObstacleIDMap = {}
end

function SM_BW_IntersectionSchedule:OnInitialize(MainModuleConfig)
end

function SM_BW_IntersectionSchedule:OnUnInitialize()
  local ObstacleIDs = {}
  for ObstacleID in pairs(self.ObstacleIDMap) do
    ObstacleIDs[#ObstacleIDs + 1] = ObstacleID
  end
  for _, ObstacleID in ipairs(ObstacleIDs) do
    self:DeleteObstacle(ObstacleID)
  end
  self.NextObstacleID = 0
  self.ObstacleIDMap = {}
end

function SM_BW_IntersectionSchedule:RegisterObstacleActor(Actor, Radius)
  if nil == Actor then
    return 0
  end
  local TrafficFlow = self:GetOtherSubModule("TrafficFlow")
  local PublicTransit = self:GetOtherSubModule("PublicTransit")
  local TrafficFlowObstacleID = TrafficFlow and TrafficFlow:RegisterObstacleActor(Actor, Radius) or 0
  local PublicTransitObstacleID = PublicTransit and PublicTransit:RegisterObstacleActor(Actor, Radius) or 0
  if 0 == TrafficFlowObstacleID ~= (0 == PublicTransitObstacleID) then
    _SP.Logger.LogWarn("[IntersectionSchedule] RegisterObstacleActor partial result, TrafficFlowObstacleID=%s, PublicTransitObstacleID=%s", tostring(TrafficFlowObstacleID), tostring(PublicTransitObstacleID))
  end
  if 0 == TrafficFlowObstacleID and 0 == PublicTransitObstacleID then
    return 0
  end
  self.NextObstacleID = self.NextObstacleID + 1
  self.ObstacleIDMap[self.NextObstacleID] = {TrafficFlowObstacleID = TrafficFlowObstacleID, PublicTransitObstacleID = PublicTransitObstacleID}
  return self.NextObstacleID
end

function SM_BW_IntersectionSchedule:RegisterObstacleTransform(Transform, Radius)
  if nil == Transform then
    return 0
  end
  local TrafficFlow = self:GetOtherSubModule("TrafficFlow")
  local PublicTransit = self:GetOtherSubModule("PublicTransit")
  local TrafficFlowObstacleID = TrafficFlow and TrafficFlow:RegisterObstacleTransform(Transform, Radius) or 0
  local PublicTransitObstacleID = PublicTransit and PublicTransit:RegisterObstacleTransform(Transform, Radius) or 0
  if 0 == TrafficFlowObstacleID ~= (0 == PublicTransitObstacleID) then
    _SP.Logger.LogWarn("[IntersectionSchedule] RegisterObstacleTransform partial result, TrafficFlowObstacleID=%s, PublicTransitObstacleID=%s", tostring(TrafficFlowObstacleID), tostring(PublicTransitObstacleID))
  end
  if 0 == TrafficFlowObstacleID and 0 == PublicTransitObstacleID then
    return 0
  end
  self.NextObstacleID = self.NextObstacleID + 1
  self.ObstacleIDMap[self.NextObstacleID] = {TrafficFlowObstacleID = TrafficFlowObstacleID, PublicTransitObstacleID = PublicTransitObstacleID}
  return self.NextObstacleID
end

function SM_BW_IntersectionSchedule:UpdateObstacleTransform(ObstacleID, NewTransform)
  ObstacleID = tonumber(ObstacleID)
  if not ObstacleID or ObstacleID <= 0 or nil == NewTransform then
    return false
  end
  local ObstacleIDs = self.ObstacleIDMap[ObstacleID]
  if nil == ObstacleIDs then
    return false
  end
  local bUpdated = false
  local TrafficFlow = self:GetOtherSubModule("TrafficFlow")
  bUpdated = TrafficFlow and ObstacleIDs.TrafficFlowObstacleID and ObstacleIDs.TrafficFlowObstacleID > 0 and TrafficFlow:UpdateObstacleTransform(ObstacleIDs.TrafficFlowObstacleID, NewTransform) or bUpdated
  local PublicTransit = self:GetOtherSubModule("PublicTransit")
  bUpdated = PublicTransit and ObstacleIDs.PublicTransitObstacleID and ObstacleIDs.PublicTransitObstacleID > 0 and PublicTransit:UpdateObstacleTransform(ObstacleIDs.PublicTransitObstacleID, NewTransform) or bUpdated
  return bUpdated
end

function SM_BW_IntersectionSchedule:DeleteObstacle(ObstacleID)
  ObstacleID = tonumber(ObstacleID)
  if not ObstacleID or ObstacleID <= 0 then
    return false
  end
  local ObstacleIDs = self.ObstacleIDMap[ObstacleID]
  if nil == ObstacleIDs then
    return false
  end
  local bDeleted = false
  local TrafficFlow = self:GetOtherSubModule("TrafficFlow")
  bDeleted = TrafficFlow and ObstacleIDs.TrafficFlowObstacleID and ObstacleIDs.TrafficFlowObstacleID > 0 and TrafficFlow:DeleteObstacle(ObstacleIDs.TrafficFlowObstacleID) or bDeleted
  local PublicTransit = self:GetOtherSubModule("PublicTransit")
  bDeleted = PublicTransit and ObstacleIDs.PublicTransitObstacleID and ObstacleIDs.PublicTransitObstacleID > 0 and PublicTransit:DeleteObstacle(ObstacleIDs.PublicTransitObstacleID) or bDeleted
  self.ObstacleIDMap[ObstacleID] = nil
  return bDeleted
end

return SM_BW_IntersectionSchedule
