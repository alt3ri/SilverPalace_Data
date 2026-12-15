local SM_Common_GoTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GoTrack.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GoTrack/SMC_Common_GoTrack"):New()
SM_Common_GoTrack.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GoTrack/SL_Common_GoTrack"):New()

function SM_Common_GoTrack:OnConstruct()
  self.GoTrackTypeNameMap = {}
  for GoTrackTypeName, GoTrackType in pairs(_SP.DataManager.DataEnumTypeConfig.GoTrackType) do
    self.GoTrackTypeNameMap[GoTrackType] = string.format("%s(%d)", GoTrackTypeName, GoTrackType)
  end
end

function SM_Common_GoTrack:OnInitialize(MainModuleConfig)
end

function SM_Common_GoTrack:OnUnInitialize()
end

function SM_Common_GoTrack:RequestGoTrackHandle(GoTrackType)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  return GoTrackSys:RequestGoTrackHandle(GoTrackType)
end

function SM_Common_GoTrack:ReleaseGoTrackHandle(GoTrackHandle)
  if not GoTrackHandle then
    return
  end
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  GoTrackSys:ReleaseGoTrackHandle(GoTrackHandle)
end

function SM_Common_GoTrack:StartGoTrack(GoTrackType, Params, WaitingList)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  GoTrackSys:StartGoTrack(GoTrackType, Params, WaitingList)
end

function SM_Common_GoTrack:PreCheckCanTrack(GoTrackType, ExtraParam)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  return GoTrackSys:PreCheckCanTrack(GoTrackType, ExtraParam)
end

function SM_Common_GoTrack:StopGoTrack(GoTrackType)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  GoTrackSys:StopGoTrack(GoTrackType)
end

function SM_Common_GoTrack:SetNavPointForTarget(GoTrackType, MapTagType, TargetID)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  GoTrackSys:SetNavPointForTarget(GoTrackType, MapTagType, TargetID)
end

function SM_Common_GoTrack:RemoveNavPointForTarget(GoTrackType, MapTagType, TargetID)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  GoTrackSys:RemoveNavPointForTarget(GoTrackType, MapTagType, TargetID)
end

function SM_Common_GoTrack:GetNavTypeByTagType(TagType)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  return GoTrackSys:GetNavTypeByTagType(TagType)
end

function SM_Common_GoTrack:GetGoTrackTypeByTagType(TagType)
  local GoTrackSys = self:GetSubModuleSystem("GoTrack")
  return GoTrackSys:GetGoTrackTypeByTagType(TagType)
end

function SM_Common_GoTrack:NeedAutoTickSystem()
  return true
end

function SM_Common_GoTrack:GetGoTrackName(GoTrackType)
  local GoTrackName = self.GoTrackTypeNameMap[GoTrackType]
  if not GoTrackName then
    _SP.Logger.LogError("SM_Common_GoTrack:GetGoTrackName unknown GoTrackType: %s", tostring(GoTrackType))
    return "Unknown"
  end
  return GoTrackName
end

return SM_Common_GoTrack
