local s_CSM_LP_SavePoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_LP_SavePoint:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_LP_SavePoint:OnConstruct"))
  self.CurrentSavePoint = nil
  self.OnUnlockResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SAVEPOINT_UNLOCK.cmd, self, self.OnUnlockResponse)
  self.OnSavePointSyncResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SAVEPOINT_SYNC.cmd, self, self.OnSavePointSyncResponse)
  self.OnCurrentSavePointSyncSuccess = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.UnlockedSavePointList = {}
  self.DefaultSavePointUnlockStates = {}
  self.FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  self.SavePointTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SavePointTemplateTable)
  self.SavePointInstanceTable = {}
  self.MapIDSavePointTable = {}
  self.WorldIDSavePointTable = {}
  self.CurrentLiveSavePointObjects = {}
  self:PrepareSavePointTables()
end

function s_CSM_LP_SavePoint:OnInitializeNetworkData(WaitingList)
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  local FinishEnterMapMsg = self.WorldRegionModule.SubSystems.EnterMapCore.FinishEnterMapMsg
  if nil == FinishEnterMapMsg then
    _SP.Logger.LogError(string.format("s_CSM_LP_SavePoint:OnInitializeNetworkData, FinishEnterMapMsg is nil"))
    return
  end
  self:PrepareSavePointInitData(FinishEnterMapMsg)
end

function s_CSM_LP_SavePoint:OnInitialize(WaitingList)
  if self.WorldRegionModule then
    self.OnCharacterTransformUpdateHandle = self.WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
  end
end

function s_CSM_LP_SavePoint:OnUnInitialize()
end

function s_CSM_LP_SavePoint:OnClear(WaitingList)
  if self.OnUnlockResponseHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.OnUnlockResponseHandle)
  end
  self.OnUnlockResponseHandle = nil
  if nil ~= self.OnSavePointSyncResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnSavePointSyncResponseHandle)
  end
  self.OnSavePointSyncResponseHandle = nil
  if nil ~= self.OnCharacterTransformUpdateHandle and nil ~= self.WorldRegionModule then
    self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
  end
  self.OnCharacterTransformUpdateHandle = nil
  self.OnCurrentSavePointSyncSuccess = nil
end

function s_CSM_LP_SavePoint:PrepareSavePointTables()
  for id, v in pairs(self.FunctionalNPCTable) do
    if v.Type == _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.SavePoint then
      self.SavePointInstanceTable[id] = v
      local Template = self.SavePointTemplateTable[v.TemplateID]
      if Template and Template.bDefault then
        self.UnlockedSavePointList[id] = true
        self.DefaultSavePointUnlockStates[id] = false
      end
    end
  end
  for id, v in pairs(self.SavePointInstanceTable) do
    local WorldID = self:MapID2WorldID(v.MapID)
    if self.WorldIDSavePointTable[WorldID] == nil then
      self.WorldIDSavePointTable[WorldID] = {}
    end
    table.insert(self.WorldIDSavePointTable[WorldID], id)
  end
end

function s_CSM_LP_SavePoint:PrepareSavePointInitData(FinishEnterMapMsg)
  self.CurrentMapData = self.WorldRegionModule.SubSystems.EnterMapCore:GetCurrentMapData()
  if self.CurrentMapData == nil then
    _SP.Logger.LogWarn(string.format("s_Common_SavePointNPC:PrepareSavePointInitData, CurrentMapData is nil"))
    return
  end
  self:RefreshUnlockSavePoints(FinishEnterMapMsg.unlocked_savepoints)
end

function s_CSM_LP_SavePoint:RefreshUnlockSavePoints(UnlockList)
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:RefreshUnlockSavePoints"))
  for _, v in pairs(UnlockList) do
    local instance = self.SavePointInstanceTable[v]
    if nil == instance then
      _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnEnterMapMsgRecv, save point %d not found", v))
    else
      self.UnlockedSavePointList[v] = true
    end
    if nil ~= self.DefaultSavePointUnlockStates[v] and self.DefaultSavePointUnlockStates[v] == false then
      self.DefaultSavePointUnlockStates[v] = true
    end
  end
end

function s_CSM_LP_SavePoint:SelectStartSavePoint(Msg)
  self:RefreshUnlockSavePoints(Msg.unlocked_savepoints)
  local SavePointID = self:ChooseValidSavePoint(Msg)
  local SavePointIDStr = tostring(SavePointID or 0)
  local MsgSavePointIDStr = tostring(Msg.current_savepoint or 0)
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:SelectStartSavePoint, Msg.savepoint=%s, ChooseID=%s", MsgSavePointIDStr, SavePointIDStr))
  return SavePointID
end

function s_CSM_LP_SavePoint:ChooseValidSavePoint(Msg)
  local ChosenSavePointID = Msg.savepoint_id
  if 0 == ChosenSavePointID then
    ChosenSavePointID = Msg.current_savepoint
  end
  local SavePointList = self:GetSavePointIDsByWorldID(self:MapID2WorldID(Msg.map_id))
  if nil == ChosenSavePointID or self.UnlockedSavePointList[ChosenSavePointID] ~= true then
    local UnlockedList = self:FilterUnlockedSavePoints(SavePointList)
    local TargetLocation = _SP.BaseType.FVector:new(0, 0, 0)
    if nil ~= Msg.last_logout_location then
      TargetLocation = _SP.BaseType.FVector:new(Msg.last_logout_location.X, Msg.last_logout_location.Y, Msg.last_logout_location.Z)
    end
    ChosenSavePointID = self:GetNearestSavePointID(UnlockedList, TargetLocation)
  else
    local ChosenSavePoint = self.SavePointInstanceTable[ChosenSavePointID]
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if nil == ChosenSavePoint or nil == ChosenSavePoint.MapID or WorldRegionModule:GetHostWorldID(ChosenSavePoint.MapID) ~= WorldRegionModule:GetHostWorldID(Msg.map_id) then
      ChosenSavePointID = nil
      for _, id in pairs(SavePointList) do
        if nil ~= self.DefaultSavePointUnlockStates[id] then
          ChosenSavePointID = id
        end
      end
    end
  end
  if nil == ChosenSavePointID then
    _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnEnterMapMsgRecv, can not choose valid save point, mapid=%d", Msg.map_id))
    return nil
  end
  return ChosenSavePointID
end

function s_CSM_LP_SavePoint:GetSavePointIDsByWorldID(WorldID)
  return self.WorldIDSavePointTable[WorldID] or {}
end

function s_CSM_LP_SavePoint:OnUnlockResponse(Resp)
  if nil == Resp then
    _SP.Logger.LogWarn(string.format("s_Common_SavePointNPC:OnUnlockResponse, Resp is nil"))
    return
  end
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnUnlockResponse, result=%d, savepoint_id=%d", Resp.result, Resp.savepoint_id))
  if 0 == Resp.result then
    _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnUnlockResponse Success, ID=%d", Resp.savepoint_id))
  else
    _SP.Logger.LogError(string.format("s_Common_SavePointNPC:OnUnlockResponse Failed, ID=%d", Resp.savepoint_id))
  end
end

function s_CSM_LP_SavePoint:OnSavePointSyncResponse(Resp)
  if 0 ~= Resp.result then
    _SP.Logger.LogError(string.format("s_Common_SavePointNPC:OnSavePointSyncResponse, result = %d", Resp.result))
    return
  end
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnSavePointSyncResponse, current save point = %d", Resp.savepoint_id))
end

function s_CSM_LP_SavePoint:OnCharacterTransformUpdate(InTransform)
  self:SavePointUnlockTick(InTransform.location)
  self:UpdateCurrentSavePoint(InTransform.location)
end

function s_CSM_LP_SavePoint:SavePointUnlockTick(InPos)
  for id, _ in pairs(self.CurrentLiveSavePointObjects) do
    local instance = self.SavePointInstanceTable[id]
    if self.UnlockedSavePointList[id] == nil and nil ~= instance then
      local vec = instance.Position - InPos
      local distance = vec:length()
      local template = self.SavePointTemplateTable[instance.TemplateID]
      if nil ~= template and distance < template.ActivateRange then
        self:RequestUnlock(id)
      end
    end
  end
end

function s_CSM_LP_SavePoint:UpdateCurrentSavePoint(InLoc)
  local CandidateList = {}
  for id, v in pairs(self.CurrentLiveSavePointObjects) do
    local instance = self.SavePointInstanceTable[id]
    if instance and self.UnlockedSavePointList[id] then
      CandidateList[#CandidateList + 1] = id
    end
  end
  local ChosenSavePointID = self:GetNearestSavePointID(CandidateList, InLoc)
  if nil ~= ChosenSavePointID and self.CurrentSavePoint ~= ChosenSavePointID then
    if nil ~= self.DefaultSavePointUnlockStates[ChosenSavePointID] and self.DefaultSavePointUnlockStates[ChosenSavePointID] == false then
      _SP.Logger.Log(string.format("s_Common_SavePointNPC:UpdateCurrentSavePoint, Unlock default savepoint:%d", ChosenSavePointID))
      self:RequestUnlock(ChosenSavePointID)
    else
      self:RequestSyncCurrentSavePoint(ChosenSavePointID)
    end
  end
end

function s_CSM_LP_SavePoint:RequestSyncCurrentSavePoint(id)
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:RequestSyncCurrentSavePoint, current save point = %d", id))
  local body = {savepoint_id = id}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SAVEPOINT_SYNC, body, false)
  self.CurrentSavePoint = id
  self.OnCurrentSavePointSyncSuccess:Broadcast(id)
end

function s_CSM_LP_SavePoint:RequestUnlock(ID)
  _SP.Logger.Log(string.format("s_Common_SavePoint:RequestUnlock, savepoint_id=%d", ID))
  local body = {savepoint_id = ID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SAVEPOINT_UNLOCK, body, false)
  self:RealUnlockSavePoint(ID)
end

function s_CSM_LP_SavePoint:RealUnlockSavePoint(SavePointID)
  local instance = self.SavePointInstanceTable[SavePointID]
  if nil ~= instance then
    self.UnlockedSavePointList[SavePointID] = true
    if nil ~= self.DefaultSavePointUnlockStates[SavePointID] then
      _SP.Logger.Log(string.format("s_Common_SavePointNPC:RealUnlockSavePoint, Real unlock default savepoint:%d", SavePointID))
      self.DefaultSavePointUnlockStates[SavePointID] = true
    end
  else
    _SP.Logger.LogWarn(string.format("s_Common_SavePointNPC:RealUnlockSavePoint, SavePoint %s not found in table", SavePointID))
  end
end

function s_CSM_LP_SavePoint:CheckTransmitPointUnLockState(FunctionalNPCInstanceID)
  if self.UnlockedSavePointList[FunctionalNPCInstanceID] then
    return true
  else
    return false
  end
end

function s_CSM_LP_SavePoint:GetMapIDFromSavePoint(SavePointID)
  if nil == SavePointID then
    _SP.Logger.LogWarn("s_CSM_LP_SavePoint:GetMapIDFromSavePoint, SavePointID is nil")
    return nil
  end
  local savePointData = self.SavePointInstanceTable[SavePointID]
  if nil == savePointData then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_SavePoint:GetMapIDFromSavePoint, No teleport point found for ID: %d", SavePointID))
    return nil
  end
  return savePointData.MapID
end

function s_CSM_LP_SavePoint:GetNearestSavePointID(InSavePointIDs, InPosition)
  local result
  local NearestDistance = math.huge
  for _, id in pairs(InSavePointIDs) do
    local instance = self.SavePointInstanceTable[id]
    if instance then
      local DistVec = InPosition - instance.Position
      local Dist = DistVec:length()
      if NearestDistance > Dist then
        NearestDistance = Dist
        result = id
      end
    end
  end
  return result
end

function s_CSM_LP_SavePoint:GetNearestUnlockedSavePointInWorldID(InPos, InWorldID)
  local NearestID, NearestDistance
  local TargetWorldID = InWorldID or self.WorldRegionModule:GetCurrentWorldID()
  for id, _ in pairs(self.UnlockedSavePointList) do
    local instance = self.SavePointInstanceTable[id]
    local InstanceWorldID = self.WorldRegionModule:GetWorldID(instance.MapID)
    local bIsSameWorldID = InstanceWorldID == TargetWorldID
    if nil ~= instance and bIsSameWorldID then
      local vec = instance.Position - InPos
      local distance = vec:length()
      if nil == NearestDistance or NearestDistance > distance then
        NearestID = id
        NearestDistance = distance
      end
    end
  end
  return NearestID, NearestDistance
end

function s_CSM_LP_SavePoint:FilterUnlockedSavePoints(InSavePoints)
  local result = {}
  for _, id in pairs(InSavePoints) do
    local instance = self.SavePointInstanceTable[id]
    if instance and self.UnlockedSavePointList[id] then
      table.insert(result, id)
    end
  end
  return result
end

function s_CSM_LP_SavePoint:HasLoginGameEffect(SavePointID)
  local SavePointData = self.SavePointInstanceTable[SavePointID]
  local TemplateData = SavePointData and self.SavePointTemplateTable[SavePointData.TemplateID] or nil
  return nil ~= TemplateData and nil ~= TemplateData.LoginGameEffectID
end

function s_CSM_LP_SavePoint:GetSpawnTransformFromSavePoint(SavePointID)
  if nil == SavePointID then
    return nil
  end
  local ChosenSavePointData = self.SavePointInstanceTable[SavePointID]
  if nil == ChosenSavePointData then
    return nil
  end
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnEnterMapMsgRecv, Final ChosenSavePointID=%d", SavePointID))
  local TemplateData = self.SavePointTemplateTable[ChosenSavePointData.TemplateID]
  local SpawnOffsetUE = UE.FVector(0, 0, 0)
  if TemplateData then
    SpawnOffsetUE = UE.FVector(TemplateData.LocationOffset.x, TemplateData.LocationOffset.y, TemplateData.LocationOffset.z)
  end
  local SpawnTransform = self:PackTransformFromData(ChosenSavePointData)
  local RotUE = _SP.TypeConversion.toUERotator(SpawnTransform.rotator)
  local RotOffsetUE = RotUE:RotateVector(SpawnOffsetUE)
  SpawnTransform.location = SpawnTransform.location + _SP.TypeConversion.toLuaVector(RotOffsetUE)
  local SpawnRotator = SpawnTransform.rotator + _SP.BaseType.FRotator:new(0, 90, 0)
  local TargetSpawnTransform = _SP.TypeConversion.NewTransform(SpawnTransform.location, SpawnRotator)
  return TargetSpawnTransform
end

function s_CSM_LP_SavePoint:ResolveSavePointGameEffect(InTransform)
  if nil == InTransform then
    return false, nil
  end
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  local CharacterID = RoleManager and RoleManager:GetCurrentCharacterID() or nil
  if type(CharacterID) ~= "number" or CharacterID <= 0 then
    return false, nil
  end
  local TableType = _SP.DataManager.DBConfig.TableType.C_SavePointStandUpCharacter
  local StandUpCharacterTable = TableType and _SP.DataManager:GetTable(TableType) or nil
  if nil == StandUpCharacterTable then
    return false, nil
  end
  local CharacterData = StandUpCharacterTable[CharacterID]
  if nil == CharacterData or nil == CharacterData.LocationOffset then
    return false, nil
  end
  local TargetLocation = _SP.TypeConversion.toLuaVector(InTransform.Translation)
  local TargetRotator = _SP.TypeConversion.toLuaRotator(InTransform.Rotation:ToRotator())
  local OffsetRotation = _SP.BaseType.FRotator:new(TargetRotator.pitch, TargetRotator.yaw - 90, TargetRotator.roll)
  local OffsetRotationUE = _SP.TypeConversion.toUERotator(OffsetRotation)
  local LocationOffsetUE = UE.FVector(CharacterData.LocationOffset.x, CharacterData.LocationOffset.y, CharacterData.LocationOffset.z)
  local RotatedLocationOffsetUE = OffsetRotationUE:RotateVector(LocationOffsetUE)
  TargetLocation = TargetLocation + _SP.TypeConversion.toLuaVector(RotatedLocationOffsetUE)
  if nil ~= CharacterData.RotationOffset then
    TargetRotator = TargetRotator + CharacterData.RotationOffset
  end
  return true, _SP.TypeConversion.NewTransform(TargetLocation, TargetRotator)
end

function s_CSM_LP_SavePoint:PackTransformFromData(InData)
  local transform = {}
  transform.location = _SP.BaseType.FVector:new(InData.Position.x, InData.Position.y, InData.Position.z)
  transform.rotator = _SP.BaseType.FRotator:new(InData.Rotation.pitch, InData.Rotation.yaw, InData.Rotation.roll)
  transform.scale = _SP.BaseType.FVector:new(1, 1, 1)
  return transform
end

function s_CSM_LP_SavePoint:MapID2WorldID(MapID)
  return math.floor(MapID / 1.0E9)
end

function s_CSM_LP_SavePoint:PrintUnlockedSavePointList()
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:PrintUnlockedSavePoints, Print Begin"))
  for id, unlocked in pairs(self.UnlockedSavePointList) do
    _SP.Logger.Log(string.format("s_Common_SavePointNPC:PrintUnlockedSavePoints, id=%d, unlocked=%s", id, tostring(unlocked)))
  end
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:PrintUnlockedSavePoints, Print End"))
end

return s_CSM_LP_SavePoint
