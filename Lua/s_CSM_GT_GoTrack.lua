local s_CSM_GT_GoTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GT_GoTrack:OnConstruct(WaitingList)
  self.GoTrackHandleMap = {}
  self.GoTrackSaveDataMap = {}
  self.GoTrackMutexMap = {}
  self.GoTrackConfigMap = {}
  self.GoTrackTypeByTagTypeMap = {}
  self.NavTypeByTagTypeMap = {}
  self.bChangeGoTrackSaveData = false
  self.bNewSaveGoTrackData = false
  self.bActiveFinished = false
end

function s_CSM_GT_GoTrack:OnInitialize(WaitingList)
  self:InitGoTrackConfigs()
  self.MapSubModule = self:GetOtherSubModule("MapSubModule")
  if self.MapSubModule then
    self.BindOnCloseBigMap = self.MapSubModule:RegisterCloseBigMapCallback(self, self.HandleEndGoTrackAfterCloseMap)
  end
  local SaveGoTrackDataMap = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.GoTrackTypeData)
  if type(SaveGoTrackDataMap) == "table" then
    for GoTrackType, ExtraParam in pairs(SaveGoTrackDataMap) do
      local NumGoTrackType = tonumber(GoTrackType)
      if NumGoTrackType and type(ExtraParam) == "table" then
        self.GoTrackSaveDataMap[NumGoTrackType] = ExtraParam
      end
    end
  end
end

function s_CSM_GT_GoTrack:OnUnInitialize()
  if self.MapSubModule and self.BindOnCloseBigMap then
    self.MapSubModule:UnRegisterCloseBigMapCallback(self.BindOnCloseBigMap)
    self.BindOnCloseBigMap = nil
    self.MapSubModule = nil
  end
end

function s_CSM_GT_GoTrack:OnActive()
  for GoTrackType, ExtraParam in pairs(self.GoTrackSaveDataMap) do
    self:StartGoTrack(GoTrackType, ExtraParam)
  end
  self.bActiveFinished = true
end

function s_CSM_GT_GoTrack:RequestGoTrackHandle(GoTrackType)
  if self.GoTrackHandleMap[GoTrackType] then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:RequestGoTrackHandle GoTrackType already has a handle, GoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType))
    return nil
  end
  local GoTrackHandle = self.SubModuleConfig.GoTrackHandleClass.New(GoTrackType, self.SubModuleConfig)
  self.GoTrackHandleMap[GoTrackType] = GoTrackHandle
  return GoTrackHandle
end

function s_CSM_GT_GoTrack:ReleaseGoTrackHandle(GoTrackHandle)
  self.GoTrackHandleMap[GoTrackHandle.GoTrackType] = nil
  for TagType, _ in pairs(GoTrackHandle.TagNavTypeMap) do
    self.GoTrackTypeByTagTypeMap[TagType] = nil
    self.NavTypeByTagTypeMap[TagType] = nil
  end
  GoTrackHandle:StopGoTrack()
  GoTrackHandle:ReleaseHandle()
  self:ClearGoTrackMutex(GoTrackHandle.GoTrackType)
end

function s_CSM_GT_GoTrack:StartGoTrack(GoTrackType, Params, WaitingList)
  if not GoTrackType then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:StartGoTrack GoTrackType is nil")
    return
  end
  if not self.GoTrackConfigMap[GoTrackType] then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:StartGoTrack GoTrackType has no config, GoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType))
    return
  end
  local GoTrackHandle = self.GoTrackHandleMap[GoTrackType]
  if not GoTrackHandle then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:StartGoTrack GoTrackType has no handle, GoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType))
    return
  end
  if self:CheckMutexGoTrackPrepare(GoTrackType) then
    local MutexGroup = self:GetGoTrackMutexGroup(GoTrackType)
    local CurTrackType = self.GoTrackMutexMap[MutexGroup]
    _SP.Logger.Log("s_CSM_GT_GoTrack:StartGoTrack blocked, mutex other GoTrack waiting, GoTrackType: %s, WaitGoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType), self.ParentSubModule:GetGoTrackName(CurTrackType))
    return
  end
  local bStartSucc = GoTrackHandle:StartGoTrack(Params, WaitingList)
  if bStartSucc then
    self:SetGoTrackSaveData(GoTrackType, Params or {})
  end
end

function s_CSM_GT_GoTrack:PreCheckCanTrack(GoTrackType, ExtraParam)
  local GoTrackHandle = self.GoTrackHandleMap[GoTrackType]
  if not GoTrackHandle then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:PreCheckCanTrack GoTrackType has no handle, GoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType))
    return false
  end
  return GoTrackHandle:CallPreCheckCanTrack(ExtraParam)
end

function s_CSM_GT_GoTrack:StopGoTrack(GoTrackType)
  local GoTrackHandle = self.GoTrackHandleMap[GoTrackType]
  if not GoTrackHandle then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:StopGoTrack GoTrackType has no handle, GoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType))
    return
  end
  GoTrackHandle:StopGoTrack(GoTrackType)
  self:RemoveGoTrackSaveData(GoTrackType)
  self:ClearGoTrackMutex(GoTrackType)
end

function s_CSM_GT_GoTrack:CheckMutexGoTrackPrepare(GoTrackType)
  local MutexGroup = self:GetGoTrackMutexGroup(GoTrackType)
  local CurTrackType = self.GoTrackMutexMap[MutexGroup]
  if not CurTrackType then
    return false
  end
  local CurTrackHandle = self.GoTrackHandleMap[CurTrackType]
  if CurTrackHandle and CurTrackHandle:GetCurState() == self.SubModuleConfig.HandleState.Prepare then
    return true
  end
  return false
end

function s_CSM_GT_GoTrack:HandleGoTrackMutex(GoTrackType)
  local MutexGroup = self:GetGoTrackMutexGroup(GoTrackType)
  local CurTrackType = self.GoTrackMutexMap[MutexGroup]
  if CurTrackType and CurTrackType ~= GoTrackType then
    local CurTrackHandle = self.GoTrackHandleMap[CurTrackType]
    if CurTrackHandle and CurTrackHandle:GetCurState() == self.SubModuleConfig.HandleState.Start then
      _SP.Logger.LogWithGFrameNumber("s_CSM_GT_GoTrack:HandleGoTrackMutex, MutexGroup: %s, Stop: %s, Start: %s", tostring(MutexGroup), self.ParentSubModule:GetGoTrackName(CurTrackType), self.ParentSubModule:GetGoTrackName(GoTrackType))
      self:StopGoTrack(CurTrackType)
    end
  end
  self.GoTrackMutexMap[MutexGroup] = GoTrackType
end

function s_CSM_GT_GoTrack:InitGoTrackConfigs()
  self.GoTrackConfigMap = {}
  local GoTrackTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GoTrackTable)
  if type(GoTrackTable) ~= "table" then
    _SP.Logger.LogCfgError("C_GoTrackTable", nil, nil, "s_CSM_GT_GoTrack:InitGoTrackConfigs table is not loaded")
    return
  end
  for _, Config in pairs(GoTrackTable) do
    if Config.GoTrackType then
      self.GoTrackConfigMap[Config.GoTrackType] = Config
    end
  end
end

function s_CSM_GT_GoTrack:GetGoTrackMutexGroup(GoTrackType)
  local Config = self.GoTrackConfigMap[GoTrackType]
  if Config and Config.MutexGroup then
    return Config.MutexGroup
  end
  return _SP.DataManager.DataEnumTypeConfig.GoTrackMutexGroup.Common
end

function s_CSM_GT_GoTrack:ClearGoTrackMutex(GoTrackType)
  local MutexGroup = self:GetGoTrackMutexGroup(GoTrackType)
  if MutexGroup and self.GoTrackMutexMap[MutexGroup] == GoTrackType then
    self.GoTrackMutexMap[MutexGroup] = nil
  end
end

function s_CSM_GT_GoTrack:SetGoTrackSaveData(GoTrackType, ExtraParam)
  if not self.bActiveFinished then
    return
  end
  self.GoTrackSaveDataMap[GoTrackType] = ExtraParam
  self.bChangeGoTrackSaveData = true
end

function s_CSM_GT_GoTrack:RemoveGoTrackSaveData(GoTrackType)
  if not self.bActiveFinished then
    return
  end
  if self.GoTrackSaveDataMap[GoTrackType] ~= nil then
    self.GoTrackSaveDataMap[GoTrackType] = nil
    self.bChangeGoTrackSaveData = true
  end
end

function s_CSM_GT_GoTrack:HandleSaveGoTrackData()
  if not self.bChangeGoTrackSaveData then
    return
  end
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.GoTrackTypeData, {
    version = 1,
    value = self.GoTrackSaveDataMap
  })
  self.bChangeGoTrackSaveData = false
  self.bNewSaveGoTrackData = true
end

function s_CSM_GT_GoTrack:SetNavPointForTarget(GoTrackType, MapTagType, TargetID)
  local GoTrackHandle = self.GoTrackHandleMap[GoTrackType]
  if not GoTrackHandle then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:SetNavPointForTarget GoTrackType has no handle, GoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType))
    return
  end
  GoTrackHandle:SetNavPointForTarget(MapTagType, TargetID)
end

function s_CSM_GT_GoTrack:RemoveNavPointForTarget(GoTrackType, MapTagType, TargetID)
  local GoTrackHandle = self.GoTrackHandleMap[GoTrackType]
  if not GoTrackHandle then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:RemoveNavPointForTarget GoTrackType has no handle, GoTrackType: %s", self.ParentSubModule:GetGoTrackName(GoTrackType))
    return
  end
  GoTrackHandle:RemoveNavPointForTarget(MapTagType, TargetID)
end

function s_CSM_GT_GoTrack:SetTagType2GoTrackType(TagType, GoTrackType)
  if self.GoTrackTypeByTagTypeMap[TagType] then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:SetTagType2GoTrackType TagType already registered, TagType: %s, OldGoTrackType: %s, NewGoTrackType: %s", tostring(TagType), self.ParentSubModule:GetGoTrackName(self.GoTrackTypeByTagTypeMap[TagType]), self.ParentSubModule:GetGoTrackName(GoTrackType))
    return
  end
  self.GoTrackTypeByTagTypeMap[TagType] = GoTrackType
end

function s_CSM_GT_GoTrack:SetTagType2NavType(TagType, NavType)
  if self.NavTypeByTagTypeMap[TagType] then
    _SP.Logger.LogError("s_CSM_GT_GoTrack:SetTagType2NavType TagType already registered, TagType: %s, OldNavType: %s, NewNavType: %s", tostring(TagType), tostring(self.NavTypeByTagTypeMap[TagType]), tostring(NavType))
    return
  end
  self.NavTypeByTagTypeMap[TagType] = NavType
end

function s_CSM_GT_GoTrack:GetNavTypeByTagType(TagType)
  return self.NavTypeByTagTypeMap[TagType]
end

function s_CSM_GT_GoTrack:GetGoTrackTypeByTagType(TagType)
  return self.GoTrackTypeByTagTypeMap[TagType]
end

function s_CSM_GT_GoTrack:OnCoreTick(DeltaTime)
  if self.bNewSaveGoTrackData then
    self.bNewSaveGoTrackData = false
    _SP.GameSettingSystem:SaveCustomCommonSetting()
  end
  if self.bChangeGoTrackSaveData then
    self:HandleSaveGoTrackData()
  end
  for _, GoTrackHandle in pairs(self.GoTrackHandleMap) do
    if GoTrackHandle then
      GoTrackHandle:OnTick(DeltaTime)
    end
  end
end

function s_CSM_GT_GoTrack:HandleEndGoTrackAfterCloseMap()
  for GoTrackType, GoTrackHandle in pairs(self.GoTrackHandleMap) do
    local Config = self.GoTrackConfigMap[GoTrackType]
    if Config and 1 == Config.bCloseMapEnd and GoTrackHandle:GetCurState() == self.SubModuleConfig.HandleState.Start then
      local bHasTrackedNavType = false
      for _, NavType in pairs(GoTrackHandle.TagNavTypeMap) do
        if GoTrackHandle.NavigationModule:GetFirstNavPointIDByNavType(NavType) then
          bHasTrackedNavType = true
          break
        end
      end
      if not bHasTrackedNavType then
        self:StopGoTrack(GoTrackType)
      end
    end
  end
end

return s_CSM_GT_GoTrack
