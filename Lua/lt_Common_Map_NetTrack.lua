local lt_Common_Map_NetTrack = _SP.MakeClass("Module/CommonSubModule/SubModule_Map/ModuleSystem/Track/lt_Common_Map_TrackBase")

function lt_Common_Map_NetTrack:OnSetTrackTag(MapID, TagType, TagID, bNet)
  if bNet and _SP.NetWork:IsNetMode() then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAP_TRACK_TARGET, {
      map_id = MapID,
      tag_type = TagType,
      tag_id = TagID
    }, false)
  end
end

function lt_Common_Map_NetTrack:OnRemoveTrackTag(MapID, TagType, TagID, bNet)
  if bNet and _SP.NetWork:IsNetMode() then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAP_CANCEL_TRACK_TARGET, {
      map_id = MapID,
      tag_type = TagType,
      tag_id = TagID
    }, false)
  end
end

return lt_Common_Map_NetTrack
