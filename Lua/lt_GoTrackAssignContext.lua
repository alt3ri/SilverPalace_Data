local lt_GoTrackAssignContext = {}

function lt_GoTrackAssignContext:OnConstruct()
  self.AssignTargetIDMap = {}
end

function lt_GoTrackAssignContext:AddAssignTargetID(MapTagType, TargetID)
  if not self.AssignTargetIDMap[MapTagType] then
    self.AssignTargetIDMap[MapTagType] = {}
  end
  table.insert(self.AssignTargetIDMap[MapTagType], TargetID)
end

return lt_GoTrackAssignContext
