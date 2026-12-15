local SM_Common_SubLevelStreaming = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SubLevelStreaming.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SubLevelStreaming/SMC_Common_SubLevelStreaming"):New()
SM_Common_SubLevelStreaming.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SubLevelStreaming/SL_Common_SubLevelStreaming"):New()

function SM_Common_SubLevelStreaming:OnConstruct(MainModuleConfig)
end

function SM_Common_SubLevelStreaming:OnInitialize(MainModuleConfig)
end

function SM_Common_SubLevelStreaming:OnUnInitialize()
end

function SM_Common_SubLevelStreaming:CheckTransformReady(Transfrom)
  return self.SubSystems.SubLevelStreamingSystem:CheckTransformReady(Transfrom)
end

function SM_Common_SubLevelStreaming:CheckSubLevelReady(SubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:CheckSubLevelReady(SubLevelID)
end

function SM_Common_SubLevelStreaming:RequestLoadSubLevel(SubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:RequestLoadSubLevel(SubLevelID)
end

function SM_Common_SubLevelStreaming:RequestUnLoadSubLevel(SubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:RequestUnLoadSubLevel(SubLevelID)
end

function SM_Common_SubLevelStreaming:RequestActiveSubLevel(SubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:RequestActiveSubLevel(SubLevelID)
end

function SM_Common_SubLevelStreaming:RequestDeActiveSubLevel(SubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:RequestDeActiveSubLevel(SubLevelID)
end

function SM_Common_SubLevelStreaming:RequestReleaseSubLevel(SubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:RequestReleaseSubLevel(SubLevelID)
end

function SM_Common_SubLevelStreaming:SetMapToHold(MapID)
  self.SubSystems.SubLevelStreamingSystem:SetMapToHold(MapID)
end

function SM_Common_SubLevelStreaming:SetHoldMapToRelease(MapID)
  self.SubSystems.SubLevelStreamingSystem:SetHoldMapToRelease(MapID)
end

function SM_Common_SubLevelStreaming:RegisterSubLevelStateChange(luaObject, callback, ...)
  return self.SubSystems.SubLevelStreamingSystem:RegisterSubLevelStateChange(luaObject, callback, ...)
end

function SM_Common_SubLevelStreaming:UnregisterSubLevelStateChange(bindID)
  self.SubSystems.SubLevelStreamingSystem:UnregisterSubLevelStateChange(bindID)
end

function SM_Common_SubLevelStreaming:RegisterSubLevelTransition(luaObject, callback, ...)
  return self.SubSystems.SubLevelStreamingSystem:RegisterSubLevelTransition(luaObject, callback, ...)
end

function SM_Common_SubLevelStreaming:UnregisterSubLevelTransition(bindID)
  self.SubSystems.SubLevelStreamingSystem:UnregisterSubLevelTransition(bindID)
end

function SM_Common_SubLevelStreaming:RequestUpdateMapSubLevelByID(MapID)
  return self.SubSystems.SubLevelStreamingSystem:RequestUpdateMapSubLevelByID(MapID)
end

function SM_Common_SubLevelStreaming:RegisterUpdateMapSubLevelFinish(luaObject, callback, ...)
  return self.SubSystems.SubLevelStreamingSystem:RegisterUpdateMapSubLevelFinish(luaObject, callback, ...)
end

function SM_Common_SubLevelStreaming:UnregisterUpdateMapSubLevelFinish(bindID)
  self.SubSystems.SubLevelStreamingSystem:UnregisterUpdateMapSubLevelFinish(bindID)
end

function SM_Common_SubLevelStreaming:RequestUpdateSubLevelInitInfo(MapID, FinalSpawnTransform)
  return self.SubSystems.SubLevelStreamingSystem:RequestUpdateSubLevelInitInfo(MapID, FinalSpawnTransform)
end

function SM_Common_SubLevelStreaming:RegisterUpdateSubLevelInitInfoFinish(luaObject, callback, ...)
  return self.SubSystems.SubLevelStreamingSystem:RegisterUpdateSubLevelInitInfoFinish(luaObject, callback, ...)
end

function SM_Common_SubLevelStreaming:UnregisterUpdateSubLevelInitInfoFinish(bindID)
  self.SubSystems.SubLevelStreamingSystem:UnregisterUpdateSubLevelInitInfoFinish(bindID)
end

function SM_Common_SubLevelStreaming:TryLoadByGMCode(GMLevelID, GMSubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:TryLoadByGMCode(GMLevelID, GMSubLevelID)
end

function SM_Common_SubLevelStreaming:TryUnLoadByGMCode(GMLevelID, GMSubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:TryUnLoadByGMCode(GMLevelID, GMSubLevelID)
end

function SM_Common_SubLevelStreaming:TryLoadRegionByGMCode(GMLevelID, GMSubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:TryLoadRegionByGMCode(GMLevelID, GMSubLevelID)
end

function SM_Common_SubLevelStreaming:TryUnLoadRegionByGMCode(GMLevelID, GMSubLevelID)
  return self.SubSystems.SubLevelStreamingSystem:TryUnLoadRegionByGMCode(GMLevelID, GMSubLevelID)
end

return SM_Common_SubLevelStreaming
