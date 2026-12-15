local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local s_CSM_LP_TeleportPoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_LP_TeleportPoint:OnConstruct(waitingList)
  _SP.Logger.Log("s_CSM_LP_TeleportPoint:OnConstruct")
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.OnTeleportPointStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DefaultTeleportTemplateID = 241406002
  self.OnUnlockRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_UNLOCK_TELEPORT.cmd, self, self.Rsp_OnUnlockTeleportPoint)
  self.UnlockTeleportPointEventHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_TELEPORT_NTF.cmd, self, self.OnUnlockTeleportPoint)
  self.UnlockedTeleportPointList = {}
  self.TeleportPointInstTable = {}
  self.TeleportPointTransTable = {}
  self.FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  self.TeleportPointTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TeleportPointTemplateTable)
  self.CurrentLiveTeleportPointObjects = {}
  self:PrepareTeleportPointTables()
  self.WaittingUnLockID = 0
  if _SP.NetWork:IsNetMode() then
    self.ReconnectingHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.Reconnecting)
    self.NetOnEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnReconnectNet)
  end
end

function s_CSM_LP_TeleportPoint:OnInitialize(waitingList)
  self.ReconnectingHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.Reconnecting)
  self.NetOnEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnReconnectNet)
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if not self.RoleManagerSubModule then
    _SP.Logger.Log("s_CSM_LP_TeleportPoint OnInitialize RoleManagerSubModule is nil  Check MainModule")
    return
  end
end

function s_CSM_LP_TeleportPoint:OnUnlockTeleportPoint(MsgInfo)
  if nil == MsgInfo then
    _SP.Logger.LogWarn("s_CSM_LP_TeleportPoint:OnUnlockTeleportPoint, MsgInfo is nil")
    return
  end
  self:UnlockTeleportPoints(MsgInfo.teleport_id_list)
end

function s_CSM_LP_TeleportPoint:Reconnecting()
  self.WaittingUnLockID = 0
end

function s_CSM_LP_TeleportPoint:OnReconnectNet()
  self.WaittingUnLockID = 0
end

function s_CSM_LP_TeleportPoint:OnInitializeNetworkData(waitingList)
  self.WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  local FinishEnterMapMsg = self.WorldRegionModule.SubSystems.EnterMapCore.FinishEnterMapMsg
  if FinishEnterMapMsg then
    self:PrepareTeleportPointInitData(FinishEnterMapMsg)
  else
    _SP.Logger.LogError("s_CSM_LP_TeleportPoint:OnInitializeNetworkData, FinishEnterMapMsg is nil")
  end
end

function s_CSM_LP_TeleportPoint:OnActive()
end

function s_CSM_LP_TeleportPoint:OnClear(waitingList)
end

function s_CSM_LP_TeleportPoint:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self.RoleManagerSubModule = nil
  _SP.NetWork:UnRegisterNetHandler(self.OnUnlockRspHandle)
  self.OnUnlockRspHandle = nil
  self.WaittingUnLockID = 0
  _SP.NetWork:UnRegisterNetHandler(self.UnlockTeleportPointEventHandle)
  self.UnlockTeleportPointEventHandle = nil
  if self.ReconnectingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectingHandle)
    self.ReconnectingHandle = nil
  end
  if nil ~= self.NetOnEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablish)
    self.NetOnEstablish = nil
  end
end

function s_CSM_LP_TeleportPoint:GetMapIDFromTeleportPoint(TeleportPointID)
  if nil == TeleportPointID then
    _SP.Logger.LogWarn("s_CSM_LP_TeleportPoint:GetMapIDFromTeleportPoint, TeleportPointID is nil")
    return nil
  end
  local teleportPointData = self.TeleportPointInstTable[TeleportPointID]
  if nil == teleportPointData then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:GetMapIDFromTeleportPoint, No teleport point found for ID: %d", TeleportPointID))
    return nil
  end
  return teleportPointData.MapID
end

function s_CSM_LP_TeleportPoint:OnCoreTick(DeltaTime)
  if not self.RoleManagerSubModule or self.WaittingUnLockID > 0 then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Normal then
    return
  end
  local X, Y, Z = self.RoleManagerSubModule:GetCharacterLocation()
  local PlayerLocation = _SP.BaseType.FVector:new(X, Y, Z)
  for id, _ in pairs(self.CurrentLiveTeleportPointObjects) do
    local functionalNPCData = self.FunctionalNPCTable[id]
    local extraInfo = functionalNPCData and functionalNPCData.ExtraInfo
    local clusterID = extraInfo and extraInfo:match("ClusterID=(%d+)")
    if nil == clusterID or clusterID and tonumber(clusterID) <= 0 then
      local instance = self.TeleportPointInstTable[id]
      if nil == self.UnlockedTeleportPointList[id] and nil ~= instance then
        local vec = instance.Position - PlayerLocation
        local distance = vec:length()
        local template = self.TeleportPointTemplateTable[instance.TemplateID]
        if nil ~= template and distance < template.ActivateRange then
          local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
          if WorldRegion then
            WorldRegion.SubSystems.RegionTransition:OnSyncPosition()
          end
          self:Req_UnlockTeleportPoint(id)
          self.WaittingUnLockID = id
        end
      end
    end
  end
end

function s_CSM_LP_TeleportPoint:GetNearestUnlockedTeleportPointInWorldID(InPos, InWorldID, bExcludeDefault)
  local NearestID, NearestDistance
  local TargetWorldID = InWorldID or self.WorldRegionModule:GetCurrentWorldID()
  for id, _ in pairs(self.UnlockedTeleportPointList) do
    local instance = self.TeleportPointInstTable[id]
    if nil ~= instance then
      local bIsUnlock = self:GetTeleportPointState(id) == _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked
      local InstanceWorldID = self.WorldRegionModule:GetWorldID(instance.MapID)
      local bIsSameWorldID = InstanceWorldID == TargetWorldID
      local bExcludeDefaultTemplate = bExcludeDefault and instance.TemplateID == self.DefaultTeleportTemplateID
      if bIsUnlock and bIsSameWorldID and not bExcludeDefaultTemplate then
        local vec = instance.Position - InPos
        local distance = vec:length()
        if nil == NearestDistance or NearestDistance > distance then
          NearestID = id
          NearestDistance = distance
        end
      end
    end
  end
  return NearestID, NearestDistance
end

function s_CSM_LP_TeleportPoint:GetNearestUnlockedTeleportPointInSubRegionID(InPos, InSubRegionID, bExceptDefault)
  local NearestID, NearestDistance
  if nil == InSubRegionID then
    return NearestID, NearestDistance
  end
  for id, _ in pairs(self.UnlockedTeleportPointList) do
    local instance = self.TeleportPointInstTable[id]
    local bIsUnlock = self:GetTeleportPointState(id) == _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked
    local bIsSameSubRegion = instance.MapID == InSubRegionID
    local bExceptDefaultTemplate = bExceptDefault and instance.TemplateID == self.DefaultTeleportTemplateID
    if nil ~= instance and bIsUnlock and bIsSameSubRegion and not bExceptDefaultTemplate then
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

function s_CSM_LP_TeleportPoint:GetTeleportPointState(FunctionalNPCInstanceID)
  if self.UnlockedTeleportPointList[FunctionalNPCInstanceID] then
    return _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked
  else
    return _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Locked
  end
end

function s_CSM_LP_TeleportPoint:CheckTransmitPointUnLockState(FunctionalNPCInstanceID)
  if self.UnlockedTeleportPointList[FunctionalNPCInstanceID] then
    return true
  else
    return false
  end
end

function s_CSM_LP_TeleportPoint:UnlockTeleportPoints(UnlockList)
  if nil == UnlockList then
    _SP.Logger.LogWarn("s_CSM_LP_TeleportPoint:UnlockTeleportPoints, UnlockList is nil")
    return
  end
  local RealUnlockList = self:RefreshUnlockTeleportPoints(UnlockList)
  for _, v in pairs(RealUnlockList) do
    self.OnTeleportPointStateChangeDelegate:Broadcast(v, _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked)
    local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
    if not MiddlePopupModule then
      _SP.Logger.LogWarn("s_CSM_LP_TeleportPoint:UnlockTeleportPoints MiddleUpPopModule is nil")
      return
    end
    local SubRegionID = self:GetMapIDFromTeleportPoint(v)
    local P_SubRegionTable_Info = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionID)
    if not P_SubRegionTable_Info then
      _SP.Logger.LogCfgError("C_SubRegionData", SubRegionID, nil, "s_CSM_LP_TeleportPoint:UnlockTeleportPoints Get Table:P_SubRegionTable SubRegionId:%d Failed", SubRegionID)
      return
    end
    local showData = {
      1831000001,
      tonumber(P_SubRegionTable_Info.NameID)
    }
    MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.RegionUnlock, showData)
  end
end

function s_CSM_LP_TeleportPoint:RefreshUnlockTeleportPoints(UnlockList)
  _SP.Logger.Log("s_CSM_LP_TeleportPoint:RefreshUnlockTeleportPoints")
  local RealUnlockList = {}
  for _, v in pairs(UnlockList) do
    _SP.Logger.Log("s_CSM_LP_TeleportPoint:RefreshUnlockTeleportPoints, Unlock TeleportPoint ID " .. v)
    local instance = self.TeleportPointInstTable[v]
    if not instance then
      _SP.Logger.Log("s_CSM_LP_TeleportPoint:RefreshUnlockTeleportPoints, TeleportPoint with ID " .. v .. " not found in TeleportPointInstTable")
    else
      if not self.UnlockedTeleportPointList[v] then
        RealUnlockList[#RealUnlockList + 1] = v
      end
      self.UnlockedTeleportPointList[v] = instance
    end
  end
  return RealUnlockList
end

function s_CSM_LP_TeleportPoint:PrepareTeleportPointTables()
  _SP.Logger.Log("s_CSM_LP_TeleportPoint:PrepareTeleportPointTables")
  for id, v in pairs(self.FunctionalNPCTable) do
    if v.Type == _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.TeleportPoint then
      local location, rotation = self:ParseSpawnTransformFromTeleportPoint(v)
      if location and rotation then
        self.TeleportPointInstTable[id] = v
        self.TeleportPointTransTable[id] = _SP.TypeConversion.NewTransform(location, rotation)
      end
    end
  end
end

function s_CSM_LP_TeleportPoint:PrepareDefaultTeleportPointTables()
  _SP.Logger.Log("s_CSM_LP_TeleportPoint:PrepareDefaultTeleportPointTables")
  local DefaultList = {}
  for id, v in pairs(self.FunctionalNPCTable) do
    if v.TemplateID == self.DefaultTeleportTemplateID then
      table.insert(DefaultList, id)
    end
  end
  if next(DefaultList) ~= nil then
    self:RefreshUnlockTeleportPoints(DefaultList)
  end
end

function s_CSM_LP_TeleportPoint:GetArriveAudioIDFromTeleportPoint(TeleportPointID)
  if nil == TeleportPointID then
    return nil
  end
  local instance = self.TeleportPointInstTable[TeleportPointID]
  if nil == instance then
    return nil
  end
  return instance.ArriveAudioID
end

function s_CSM_LP_TeleportPoint:GetSpawnTransformFromTeleportPoint(TeleportPointID)
  if nil == TeleportPointID then
    _SP.Logger.LogWarn("s_CSM_LP_TeleportPoint:GetSpawnTransformFromTeleportPoint, TeleportPointID is nil")
    return nil
  end
  local transform = self.TeleportPointTransTable[TeleportPointID]
  if nil == transform and 0 ~= TeleportPointID then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:GetSpawnTransformFromTeleportPoint, No spawn transform found for TeleportPoint ID: %d", TeleportPointID))
    return nil
  end
  return transform
end

function s_CSM_LP_TeleportPoint:PrepareTeleportPointInitData(Msg)
  self.CurrentMapData = self.WorldRegionModule.SubSystems.EnterMapCore:GetCurrentMapData()
  if self.CurrentMapData == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:PrepareTeleportPointInitData, CurrentMapData is nil"))
    return
  end
  self:RefreshUnlockTeleportPoints(Msg.unlocked_teleport_id_list)
  self:PrepareDefaultTeleportPointTables()
end

function s_CSM_LP_TeleportPoint:ParseSpawnTransformFromTeleportPoint(TeleportPointData)
  if nil == TeleportPointData or TeleportPointData.Type ~= _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.TeleportPoint then
    return nil
  end
  local bIsDefaultTemplate = TeleportPointData.TemplateID == self.DefaultTeleportTemplateID
  if not bIsDefaultTemplate and (nil == TeleportPointData.ExtraInfo or TeleportPointData.ExtraInfo == "") then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:ParseSpawnTransformFromTeleportPoint, ExtraInfo is nil or empty for TeleportPoint ID: %d", TeleportPointData.ID))
    return nil
  end
  local lx, ly, lz = 0, 0, 0
  if not bIsDefaultTemplate then
    lx, ly, lz = TeleportPointData.ExtraInfo:match("Pos=%(X=([^,]+),Y=([^,]+),Z=([^%)]+)%)")
    lx, ly, lz = tonumber(lx), tonumber(ly), tonumber(lz)
  end
  if not (lx and ly and lz and lx > -math.huge and lx < math.huge and ly > -math.huge and ly < math.huge and lz > -math.huge) or not (lz < math.huge) then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:ParseSpawnTransformFromTeleportPoint, Invalid Pos in ExtraInfo for TeleportPoint ID: %d, ExtraInfo: %s", TeleportPointData.ID, tostring(TeleportPointData.ExtraInfo)))
    return nil
  end
  local rp, ry, rr = 0, 0, 0
  if not bIsDefaultTemplate then
    rp, ry, rr = TeleportPointData.ExtraInfo:match("Rot=%(P=([^,]+),Y=([^,]+),R=([^%)]+)%)")
    rp, ry, rr = tonumber(rp), tonumber(ry), tonumber(rr)
  end
  if not (rp and ry and rr and rp > -math.huge and rp < math.huge and ry > -math.huge and ry < math.huge and rr > -math.huge) or not (rr < math.huge) then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:ParseSpawnTransformFromTeleportPoint, Invalid Rot in ExtraInfo for TeleportPoint ID: %d, ExtraInfo: %s", TeleportPointData.ID, tostring(TeleportPointData.ExtraInfo)))
    return nil
  end
  local locationOffset = _SP.BaseType.FVector:new(lx, ly, lz)
  local rotationOffset = _SP.BaseType.FRotator:new(rp, ry, rr)
  if TeleportPointData.ExtraInfo and TeleportPointData.ExtraInfo ~= "" then
    local audioIDStr = TeleportPointData.ExtraInfo:match("AudioID=(%d+)")
    if audioIDStr then
      TeleportPointData.ArriveAudioID = tonumber(audioIDStr)
    end
  end
  local localTransform = _SP.TypeConversion.NewTransform(locationOffset, rotationOffset)
  local teleportTransform = _SP.TypeConversion.NewTransform(TeleportPointData.Position, TeleportPointData.Rotation)
  local spawnTransform = UE.UKismetMathLibrary.ComposeTransforms(localTransform, teleportTransform)
  local location = _SP.TypeConversion.toLuaVector(spawnTransform.Translation)
  local rotation = _SP.TypeConversion.toLuaRotator(spawnTransform.Rotation:ToRotator())
  return location, rotation
end

function s_CSM_LP_TeleportPoint:Req_UnlockTeleportPoint(teleport_id)
  _SP.Logger.Log("s_CSM_LP_TeleportPoint:Req_UnlockTeleportPoint")
  if nil == teleport_id then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:Req_UnlockTeleportPoint, teleport_id is nil"))
    return
  end
  local body = {teleport_id = teleport_id}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_UNLOCK_TELEPORT, body, false)
end

function s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint(Msg)
  _SP.Logger.Log("s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint")
  self.WaittingUnLockID = 0
  if nil == Msg then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint, Resp is nil"))
    return
  end
  _SP.Logger.Log(string.format("s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint, result=%d, teleport_id=%d", Msg.result, Msg.teleport_id))
  if 0 == Msg.result then
    _SP.Logger.Log(string.format("s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint Success, ID=%d", Msg.teleport_id))
    self:UnlockTeleportPoints({
      Msg.teleport_id
    })
  elseif Msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_TELEPORT_ALREADY_UNLOCK then
    _SP.Logger.Log(string.format("s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint Failed, ErrorCode: %s", _SP.NetWork:GetErrorMessage(Msg.result)))
  elseif Msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_TELEPORT_POS_RANGE_INVALID then
    _SP.Logger.Log(string.format("s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint Failed, ErrorCode: %s", _SP.NetWork:GetErrorMessage(Msg.result)))
  else
    _SP.Logger.LogError(string.format("s_CSM_LP_TeleportPoint:Rsp_OnUnlockTeleportPoint Failed, ErrorCode: %s", _SP.NetWork:GetErrorMessage(Msg.result)))
  end
end

return s_CSM_LP_TeleportPoint
