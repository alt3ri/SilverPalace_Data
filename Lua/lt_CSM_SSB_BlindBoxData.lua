local lt_CSM_SSB_BlindBoxData = {}

local function DeepCopy(Value)
  return _SP.DeepCopyTable(Value or {}, {})
end

function lt_CSM_SSB_BlindBoxData:OnConstruct(ActivityID)
  self.ActivityID = tonumber(ActivityID) or 0
  self.BlindBoxID = 0
  self.DrawnCount = 0
  self.DrawRecords = {}
  self.ObtainedDropSet = {}
end

function lt_CSM_SSB_BlindBoxData:UpdateByProto(Info, BlindBoxID)
  Info = Info or {}
  self.ActivityID = tonumber(Info.activity_id) or self.ActivityID
  self.BlindBoxID = tonumber(BlindBoxID) or self.BlindBoxID
  self.DrawRecords = DeepCopy(Info.draw_records)
  self.DrawnCount = #self.DrawRecords
  self.ObtainedDropSet = {}
  for _, Record in ipairs(self.DrawRecords) do
    local BlindBoxDropID = tonumber(Record.drop_id)
    if BlindBoxDropID then
      self.ObtainedDropSet[BlindBoxDropID] = true
    end
  end
end

function lt_CSM_SSB_BlindBoxData:Clone()
  local CloneData = DeepCopy(self)
  setmetatable(CloneData, getmetatable(self))
  return CloneData
end

function lt_CSM_SSB_BlindBoxData:GetDrawRecords()
  return DeepCopy(self.DrawRecords)
end

function lt_CSM_SSB_BlindBoxData:IsDropObtained(BlindBoxDropID)
  return self.ObtainedDropSet[tonumber(BlindBoxDropID) or 0] == true
end

return lt_CSM_SSB_BlindBoxData
