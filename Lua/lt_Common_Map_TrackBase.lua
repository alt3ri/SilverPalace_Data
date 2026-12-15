local lt_Common_Map_TrackBase = {}

function lt_Common_Map_TrackBase:OnConstruct(MapSys, TrackTagMaxNum)
  self.MapSys = MapSys
  self.TrackTagMaxNum = TrackTagMaxNum
  self.TrackTags = {}
  self.TrackTagPool = _SP.BaseType.SimpleObjectPool:new({
    MapID = 0,
    TagType = 0,
    TagID = 0
  })
  self.TrackTagPool:Prepare(TrackTagMaxNum)
end

function lt_Common_Map_TrackBase:SetTrackTag(MapID, TagType, TagID, bNet)
  self.MapSys.bNeedUpdate = true
  if #self.TrackTags >= self.TrackTagMaxNum then
    local RemoveTag = self.TrackTags[1]
    _SP.Logger.LogFormat("s_CSM_M_Map SetTrackTag RemoveTrackTag Over Limit,  MapID: %d, TagType: %d, TagID: %d", RemoveTag.MapID, RemoveTag.TagType, RemoveTag.TagID)
    self:RemoveTrackTag(RemoveTag.MapID, RemoveTag.TagType, RemoveTag.TagID, false)
  end
  local TrackTag = self.TrackTagPool:PopObject()
  TrackTag.MapID = MapID
  TrackTag.TagType = TagType
  TrackTag.TagID = TagID
  self.TrackTags[#self.TrackTags + 1] = TrackTag
  local TagInfo = self.MapSys:GetTagData(MapID, TagType, TagID)
  if TagInfo then
    TagInfo.bTrack = true
  end
  _SP.Logger.LogFormat("s_CSM_M_Map SetTrackTag MapID: %d, TagType: %d, TagID: %d", MapID, TagType, TagID)
  self:OnSetTrackTag(MapID, TagType, TagID, bNet)
  self.MapSys.Delegate_TrackTagSet:Broadcast(MapID, TagType, TagID)
end

function lt_Common_Map_TrackBase:RemoveTrackTag(MapID, TagType, TagID, bNet)
  self.MapSys.bNeedUpdate = true
  local IsRemoved = false
  for i = #self.TrackTags, 1, -1 do
    local Tag = self.TrackTags[i]
    if Tag.MapID == MapID and Tag.TagType == TagType and Tag.TagID == TagID then
      self.TrackTagPool:PushObject(Tag)
      table.remove(self.TrackTags, i)
      IsRemoved = true
      _SP.Logger.LogFormat("s_CSM_M_Map RemoveTrackTag MapID: %d, TagType: %d, TagID: %d", MapID, TagType, TagID)
      break
    end
  end
  if IsRemoved then
    local TagInfo = self.MapSys:GetTagData(MapID, TagType, TagID)
    if TagInfo then
      TagInfo.bTrack = nil
    end
    self:OnRemoveTrackTag(MapID, TagType, TagID, bNet)
    self.MapSys.Delegate_TrackTagRemove:Broadcast(MapID, TagType, TagID)
  end
end

function lt_Common_Map_TrackBase:OnSetTrackTag(MapID, TagType, TagID, bNet)
end

function lt_Common_Map_TrackBase:OnRemoveTrackTag(MapID, TagType, TagID, bNet)
end

function lt_Common_Map_TrackBase:GetTrackTags(OutTrackList)
  for _, Tag in ipairs(self.TrackTags) do
    OutTrackList[#OutTrackList + 1] = Tag
  end
end

function lt_Common_Map_TrackBase:IsTrackTag(MapID, TagType, TagID)
  for _, v in ipairs(self.TrackTags) do
    if v.MapID == MapID and v.TagType == TagType and v.TagID == TagID then
      return true
    end
  end
  return false
end

return lt_Common_Map_TrackBase
