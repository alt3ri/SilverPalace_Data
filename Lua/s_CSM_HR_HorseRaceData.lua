local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local s_CSM_HR_HorseRaceData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HR_HorseRaceData:OnConstruct()
  self._horseTrackInfo = {}
  self._lastRiderCharacterID = 0
  self.WaitInitHorseRaceInfoHandle = nil
  self._trackUnlockDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GetAllInfoEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_HORSE_TRACK_INFO.cmd, self, self._onGetAllInfoResponse)
  self.UnlockTrackEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_UNLOCK_HORSE_TRACK.cmd, self, self._onUnlockTrackResponse)
  self.JoinTrackEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_JOIN_HORSE_TRACK.cmd, self, self._onGetJoinHorseTrack)
  self.IsDisConnected = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._onEstablished)
  self.BlockHorseTrackRsp = false
  self.GameplaySysDisp = self:GetOtherSubModule("GameplaySystemDispatcher")
  if nil ~= self.GameplaySysDisp then
    self.GameplaySysHandle = self.GameplaySysDisp:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_HR_HorseRaceData)
    self.GameplaySysHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySysHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
end

function s_CSM_HR_HorseRaceData:OnInitialize()
end

function s_CSM_HR_HorseRaceData:OnInitializeNetworkData(WaitingList)
  if _SP.NetWork:IsNetMode() then
    self.WaitInitHorseRaceInfoHandle = WaitingList:RegisterWaitingList("WaitInitHorseRaceInfoAlreadyMsg")
    self:_requestAllInfo()
  end
end

function s_CSM_HR_HorseRaceData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.GetAllInfoEventID)
  _SP.NetWork:UnRegisterNetHandler(self.UnlockTrackEventID)
  _SP.NetWork:UnRegisterNetHandler(self.JoinTrackEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
  self.GetAllInfoEventID = nil
  self.UnlockTrackEventID = nil
  self.JoinTrackEventID = nil
  self.NetHandler_NetDisConnected = nil
  self.NetHandler_NetEstablished = nil
  if nil ~= self.WaitInitHorseRaceInfoHandle then
    self.WaitInitHorseRaceInfoHandle:OnWaitingOver()
    self.WaitInitHorseRaceInfoHandle = nil
  end
  if nil ~= self.GameplaySysDisp then
    self.GameplaySysDisp:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_HR_HorseRaceData)
    self.GameplaySysHandle = nil
    self.GameplaySysDisp = nil
  end
end

function s_CSM_HR_HorseRaceData:_requestAllInfo()
  _SP.Logger.Log("s_CSM_HR_HorseRaceData: _requestAllInfo")
  local reqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_HORSE_TRACK_INFO, reqBody, false)
end

function s_CSM_HR_HorseRaceData:RequestUnlockTrack(TrackID)
  _SP.Logger.Log("s_CSM_HR_HorseRaceData: RequestUnlockTrack TrackID=%d", TrackID)
  local reqBody = {track_id = TrackID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_UNLOCK_HORSE_TRACK, reqBody, false)
end

function s_CSM_HR_HorseRaceData:RequestJoinHorseTrack(TrackID, CharacterID)
  _SP.Logger.Log("s_CSM_HR_HorseRaceData: RequestJoinHorseTrack TrackID=%d, CharacterID=%d", TrackID, CharacterID)
  local reqBody = {track_id = TrackID, character_id = CharacterID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_JOIN_HORSE_TRACK, reqBody, false)
end

function s_CSM_HR_HorseRaceData:_onGetAllInfoResponse(msg)
  local HorseInfo = {}
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_HR_HorseRaceData:_onGetAllInfoResponse", msg.result)
    return
  end
  for _, EachMsg in pairs(msg.track_info) do
    HorseInfo[EachMsg.track_id] = {}
    _SP.CopyTable(EachMsg, HorseInfo[EachMsg.track_id])
  end
  self._horseTrackInfo = HorseInfo
  if self.WaitInitHorseRaceInfoHandle ~= nil then
    self.WaitInitHorseRaceInfoHandle:OnWaitingOver()
    self.WaitInitHorseRaceInfoHandle = nil
  end
end

function s_CSM_HR_HorseRaceData:_onUnlockTrackResponse(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_HR_HorseRaceData:_onUnlockTrackResponse", msg.result)
    return
  end
  local TrackID = msg.track_id
  local NewTrackInfo = {}
  NewTrackInfo.track_id = TrackID
  NewTrackInfo.track_state = ProtoCommMacroEnum.EnmTrackState.ENM_TRACK_STATE_UNLOCKED
  NewTrackInfo.claimed_reward = {}
  NewTrackInfo.personal_best = 0
  self._horseTrackInfo[TrackID] = NewTrackInfo
  self._trackUnlockDelegate:Broadcast()
  self.ParentSubModule:OpenTrackPanel(TrackID, true)
end

function s_CSM_HR_HorseRaceData:_onGetJoinHorseTrack(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_HR_HorseRaceData:_onGetJoinHorseTrack", msg.result)
    return
  end
  local trackData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack, msg.track_id)
  if not trackData then
    _SP.Logger.LogCfgError("P_HorseRaceTrack", msg.track_id, nil, "s_CSM_HR_HorseRaceData:_onGetJoinHorseTrack: no track data for TrackID=%q", msg.track_id)
    return
  end
  local MapID = trackData.mapID
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if not MapID or 0 == MapID then
    _SP.Logger.LogError("s_CSM_HR_HorseRaceData:_onGetJoinHorseTrack: invalid MapID for TrackID=%q", msg.track_id)
    return
  end
  _SP.Logger.Log("s_CSM_HR_HorseRaceData:_onGetJoinHorseTrack Success.")
  if self.BlockHorseTrackRsp == true then
    self.CacheHorseData = nil
    _SP.Logger.Log("s_CSM_HR_HorseRaceData:_onGetJoinHorseTrack Response BLOCKED.")
    if nil ~= self.GameplaySysHandle then
      self.GameplaySysHandle:OnSystemActiveFinished({BlinkBlackOut = true})
      self.GameplaySysHandle:TryExit()
    end
    return
  end
  _SP.Logger.Log("s_CSM_HR_HorseRaceData:_onGetJoinHorseTrack TravelToMapFormal.")
  WorldRegionModule:TravelToMapFormal(MapID, true, true, self, self.OnTravelToMapComplete)
end

function s_CSM_HR_HorseRaceData:OnTravelToMapComplete()
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("s_CSM_D_DungeonProcessSystem:OnTravelToMap, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:ReleaseHoldForTravelToMap(FinishEnterMapMsg.world_map_id)
  end
end

function s_CSM_HR_HorseRaceData:_onDisConnected()
  self.IsDisConnected = true
  if self.WaitInitHorseRaceInfoHandle ~= nil then
    self.WaitInitHorseRaceInfoHandle:OnWaitingOver()
    self.WaitInitHorseRaceInfoHandle = nil
  end
end

function s_CSM_HR_HorseRaceData:_onEstablished()
  if self.IsDisConnected then
    self.IsDisConnected = false
    self:_requestAllInfo()
    if self.CacheHorseData ~= nil then
      self.BlockHorseTrackRsp = true
      self:RequestJoinHorseTrack(self.CacheHorseData.TrackID, self.CacheHorseData.CharacterID)
      self.CacheHorseData = nil
    end
  end
end

function s_CSM_HR_HorseRaceData:GetTrackInfoConst(TrackID)
  local TrackInfo = self._horseTrackInfo[TrackID]
  if not TrackInfo then
    return {}
  end
  return _SP.SPUtil.MakeDeepConst(TrackInfo)
end

function s_CSM_HR_HorseRaceData:GetTrackRewardConst(TrackID)
  local TrackInfo = self._horseTrackInfo[TrackID]
  if not TrackInfo then
    return {}
  end
  return _SP.SPUtil.MakeDeepConst(TrackInfo.claimed_reward)
end

function s_CSM_HR_HorseRaceData:RegisterTrackUnlockDelegate(lua_object, callback, ...)
  return self._trackUnlockDelegate:Register(lua_object, callback, ...)
end

function s_CSM_HR_HorseRaceData:UnregisterTrackUnlockDelegate(bind_id)
  self._trackUnlockDelegate:UnRegister(bind_id)
end

function s_CSM_HR_HorseRaceData:IsTrackUnlocked(TrackID)
  local TrackInfo = self._horseTrackInfo[TrackID]
  if not TrackInfo then
    return false
  end
  return TrackInfo.track_state == ProtoCommMacroEnum.EnmTrackState.ENM_TRACK_STATE_UNLOCKED
end

function s_CSM_HR_HorseRaceData:SaveLastRiderCharacterID(CharacterID)
  self._lastRiderCharacterID = CharacterID
end

function s_CSM_HR_HorseRaceData:GetLastRiderCharacterID()
  if 0 == self._lastRiderCharacterID then
    local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
    return PlayerDetailModule:GetCurrentMainCharacterID()
  end
  return self._lastRiderCharacterID
end

function s_CSM_HR_HorseRaceData:IsNormalTrack(TrackID)
  local TrackData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack, TrackID)
  if not TrackData then
    return false
  end
  local TrackType = TrackData.TrackType
  return TrackType == _SP.DataManager.DataEnumTypeConfig.ETrackType.Normal
end

function s_CSM_HR_HorseRaceData:GetTrackBestRank(TrackID)
  local TrackInfo = self._horseTrackInfo[TrackID]
  if not TrackInfo then
    return 0
  end
  local ClaimedReward = TrackInfo.claimed_reward
  if not ClaimedReward then
    return 0
  end
  local BestRank = 0
  for _, RewardType in pairs(ClaimedReward) do
    if RewardType > 0 and (0 == BestRank or RewardType < BestRank) then
      BestRank = RewardType
    end
  end
  return BestRank
end

function s_CSM_HR_HorseRaceData:OnGameSystemActiveStart(Params)
  _SP.Logger.Log("s_CSM_HR_HorseRaceData:OnGameSystemActiveStart")
  self.CacheHorseData = Params[1]
  local dataCheck = true
  if self.CacheHorseData == nil then
    dataCheck = false
    _SP.Logger.LogError("s_CSM_HR_HorseRaceData:OnGameSystemActiveStart params Error.")
  end
  if self.IsDisConnected then
    dataCheck = false
    _SP.Logger.LogError("s_CSM_HR_HorseRaceData:OnGameSystemActiveStart NetWork Error.")
  end
  if not dataCheck then
    if nil ~= self.GameplaySysHandle then
      self.GameplaySysHandle:OnSystemActiveFinished({BlinkBlackOut = true})
      self.GameplaySysHandle:TryExit()
    end
    return
  end
  self.BlockHorseTrackRsp = true
  self:RequestJoinHorseTrack(self.CacheHorseData.TrackID, self.CacheHorseData.CharacterID)
end

function s_CSM_HR_HorseRaceData:OnGameSystemDeActiveStart(Params)
  self.BlockHorseTrackRsp = false
  self.CacheHorseData = nil
  self.GameplaySysHandle:OnSystemDeActiveFinished()
end

return s_CSM_HR_HorseRaceData
