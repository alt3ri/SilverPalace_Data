local SM_BW_BigWorldEnemyTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_BigWorldEnemyTrack.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigWorldEnemyTrack/SMC_BW_BigWorldEnemyTrack"):New()
SM_BW_BigWorldEnemyTrack.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigWorldEnemyTrack/SL_BW_BigWorldEnemyTrack"):New()

function SM_BW_BigWorldEnemyTrack:OnInitialize(MainModuleConfig)
end

function SM_BW_BigWorldEnemyTrack:OnUnInitialize()
end

function SM_BW_BigWorldEnemyTrack:GetBigWorldEnemyInfoByTagID(TagID)
  local System = self:GetSubModuleSystem("BigWorldEnemyTrack")
  if System then
    return System:GetBigWorldEnemyInfoByTagID(TagID)
  end
end

function SM_BW_BigWorldEnemyTrack:GetBigWorldEnemyCountByTagID(TagID)
  local System = self:GetSubModuleSystem("BigWorldEnemyTrack")
  if System then
    return System:GetBigWorldEnemyCountByTagID(TagID)
  end
  return 0
end

function SM_BW_BigWorldEnemyTrack:IsBigWorldEnemyTrackingByTagID(TagID)
  local System = self:GetSubModuleSystem("BigWorldEnemyTrack")
  if System then
    return System:IsBigWorldEnemyTrackingByTagID(TagID)
  end
end

function SM_BW_BigWorldEnemyTrack:RegisterOnBigWorldEnemyCountChange(LuaObject, CallBack, ...)
  local System = self:GetSubModuleSystem("BigWorldEnemyTrack")
  if System then
    return System:RegisterOnBigWorldEnemyCountChange(LuaObject, CallBack, ...)
  end
end

function SM_BW_BigWorldEnemyTrack:UnRegisterOnBigWorldEnemyCountChange(Handle)
  local System = self:GetSubModuleSystem("BigWorldEnemyTrack")
  if System then
    System:UnRegisterOnBigWorldEnemyCountChange(Handle)
  end
end

function SM_BW_BigWorldEnemyTrack:RegisterOnBigWorldEnemyTrackChange(LuaObject, Callback, ...)
  local System = self:GetSubModuleSystem("BigWorldEnemyTrack")
  if System then
    return System:RegisterOnBigWorldEnemyTrackChange(LuaObject, Callback, ...)
  end
end

function SM_BW_BigWorldEnemyTrack:UnRegisterOnBigWorldEnemyTrackChange(Handle)
  local System = self:GetSubModuleSystem("BigWorldEnemyTrack")
  if System then
    System:UnRegisterOnBigWorldEnemyTrackChange(Handle)
  end
end

return SM_BW_BigWorldEnemyTrack
