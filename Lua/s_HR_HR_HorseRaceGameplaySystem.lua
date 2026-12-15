local s_HR_HR_HorseRaceGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LoadItem = {
  CppDataAsset = 1,
  InteractingObject = 2,
  Scenario = 3,
  CharacterCreate = 4,
  LevelInstance = 5,
  GE = 6,
  NPCCreate = 7
}

function s_HR_HR_HorseRaceGameplaySystem:OnConstruct()
  self.HorseRacingTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRacingTable)
  if not self.HorseRacingTable then
    _SP.Logger.LogCfgError("C_HorseRacingTable", nil, nil, "HorseRaceLog [State] OnConstruct C_HorseRacingTable table not found")
  end
  self.HorseRacingConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceConfig)
  if not self.HorseRacingConfig then
    _SP.Logger.LogCfgError("C_HorseRaceConfig", nil, nil, "HorseRaceLog [State] OnConstruct C_HorseRaceConfig table not found")
  end
  self.HorseRaceTrack = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceTrack)
  if not self.HorseRaceTrack then
    _SP.Logger.LogCfgError("C_HorseRaceTrack", nil, nil, "HorseRaceLog [State] OnConstruct C_HorseRaceTrack table not found")
  end
  self.OnHorRaceConfigLoadFinish = nil
  self.HorseRaceGameplayWaitingListHandle = nil
  self.ReqSubmitResultHandle = nil
  self.TimeDilationKey = nil
  self.CreateCharacterHandle = nil
  self.bIsTaskTrack = false
  self.WaitingLoadFinishList = {}
  self.CurState = UE.ESPHorseRaceState.None
  self.PlayerInstanceID = 0
  self.RaceTrackID = 0
  self.RuleID = 0
  self.Timer = 0
  self.PersonalBest = 0
  self.LastPersonalBest = 0
  self.FadeInTime = 0
  self.FadeOutTime = 0
  self.LoadScenaioList = {}
  self.Delegate_UpdateHorseRaceState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_StartCountDown = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PendingResetTransform = nil
  self.StreamingSourceLoadHandle = nil
  self.bStreamingSourceReady = false
  self.bWaitFadeOut = false
  self.CurRaceTime = 0
  self.OnPlayerEnterDestination = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHorRacePlayerEnterDestination, self, self.OnHorRacePlayerEnterDestination)
  self.OnGELoadFinish = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHorseRaceGELoadFinish, self, self.OnHorseRaceGELoadFinish)
  self.OnGEPlayFinish = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHorseRaceGEPlayFinish, self, self.OnHorseRaceGEPlayFinish)
  self.TrackLoadingInfoRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_HORSE_TRACK_LOADING_INFO.cmd, self, self.OnHorseRaceInfoRsp)
  self.ClaimReplayAwardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HORSE_RACE_CLAIM_REPLAY_REWARD_RSP.cmd, self, self.OnClaimReplayAwardRsp)
  self.PendingClaimReplayAwardCallback = nil
  self.RaceRiderTable = nil
  self.NPCInfoList = {}
  self.PendingReadyCount = 0
  self.GameplayID = 0
  self.bNetDisconnected = false
  self.PendingPakList = {}
  self.CharacterInputState = {}
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetworkDisConnected)
end

function s_HR_HR_HorseRaceGameplaySystem:_GetNetStateName()
  if not _SP.NetWork:IsNetMode() then
    return "NotNetMode"
  end
  local State = _SP.NetWork:GetConnectionState()
  for Name, Value in pairs(_SP.NetWork.ConnectionState) do
    if Value == State then
      return Name
    end
  end
  return tostring(State)
end

function s_HR_HR_HorseRaceGameplaySystem:_DumpPendingPaks(PakList)
  PakList = PakList or self.PendingPakList
  local Parts = {}
  for Index, Pending in ipairs(PakList) do
    local MsgName = Pending.MsgType and Pending.MsgType.message or "?"
    local Tag = Pending.bPlayerResult and "Player" or "NPC=" .. tostring(Pending.NPCInstanceID)
    Parts[#Parts + 1] = string.format("%d:%s|%s", Index, MsgName, Tag)
  end
  return table.concat(Parts, " ")
end

function s_HR_HR_HorseRaceGameplaySystem:OnEstablish()
  _SP.Logger.Log("HorseRaceLog [Network] OnEstablish")
  self.bNetDisconnected = false
  self:FlushPendingPaks()
end

function s_HR_HR_HorseRaceGameplaySystem:OnNetworkDisConnected()
  _SP.Logger.Log(string.format("HorseRaceLog [Network] OnDisConnected NetState=%s PendingCount=%d Pending=[%s]", self:_GetNetStateName(), #self.PendingPakList, self:_DumpPendingPaks()))
  self.bNetDisconnected = true
  self:_CompleteClaimReplayAward(-1, nil)
end

function s_HR_HR_HorseRaceGameplaySystem:IsNetReady()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  return _SP.NetWork:GetConnectionState() == _SP.NetWork.ConnectionState.Established
end

function s_HR_HR_HorseRaceGameplaySystem:SendPak(MsgType, ReqBody, bReliable)
  if not self:IsNetReady() then
    self.PendingPakList[#self.PendingPakList + 1] = {
      MsgType = MsgType,
      ReqBody = ReqBody,
      bReliable = bReliable
    }
    _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Enqueue(noConfirm) Msg=%s NetState=%s PendingCount=%d", tostring(MsgType.message), self:_GetNetStateName(), #self.PendingPakList))
    return
  end
  _SP.NetWork:SendPak(MsgType, ReqBody, bReliable)
  _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Send(noConfirm) Msg=%s NetState=%s", tostring(MsgType.message), self:_GetNetStateName()))
end

function s_HR_HR_HorseRaceGameplaySystem:SubmitConfirmPak(Pending)
  local Tag = Pending.bPlayerResult and "Player" or "NPC=" .. tostring(Pending.NPCInstanceID)
  if self:_HasSameConfirmPak(Pending) then
    _SP.Logger.LogWarn(string.format("HorseRaceLog [PendingPak] Enqueue skipped duplicated Tag=%s Msg=%s Pending=[%s]", Tag, tostring(Pending.MsgType.message), self:_DumpPendingPaks()))
    return
  end
  local bNetReady = self:IsNetReady()
  self.PendingPakList[#self.PendingPakList + 1] = Pending
  if bNetReady then
    _SP.NetWork:SendPak(Pending.MsgType, Pending.ReqBody, Pending.bReliable)
  end
  _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Submit Tag=%s Msg=%s TrackID=%s FinishTime=%s NetState=%s PendingCount=%d Pending=[%s]", Tag, tostring(Pending.MsgType.message), tostring(Pending.ReqBody and Pending.ReqBody.track_id), tostring(Pending.ReqBody and Pending.ReqBody.finish_time), self:_GetNetStateName(), #self.PendingPakList, self:_DumpPendingPaks()))
end

function s_HR_HR_HorseRaceGameplaySystem:_HasSameConfirmPak(Target)
  for _, Pending in ipairs(self.PendingPakList) do
    if Pending.bPlayerResult and Target.bPlayerResult then
      return true
    end
    if Pending.NPCInstanceID ~= nil and Pending.NPCInstanceID == Target.NPCInstanceID then
      return true
    end
  end
  return false
end

function s_HR_HR_HorseRaceGameplaySystem:ConfirmNPCPendingPak(NPCInstanceID)
  for Index, Pending in ipairs(self.PendingPakList) do
    if Pending.NPCInstanceID ~= nil and Pending.NPCInstanceID == NPCInstanceID then
      table.remove(self.PendingPakList, Index)
      _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Confirm NPC InstanceID=%s RemovedIndex=%d PendingCount=%d Pending=[%s]", tostring(NPCInstanceID), Index, #self.PendingPakList, self:_DumpPendingPaks()))
      return true
    end
  end
  _SP.Logger.LogWarn(string.format("HorseRaceLog [PendingPak] Confirm NPC not found InstanceID=%s PendingCount=%d Pending=[%s]", tostring(NPCInstanceID), #self.PendingPakList, self:_DumpPendingPaks()))
  return false
end

function s_HR_HR_HorseRaceGameplaySystem:ConfirmPlayerPendingPak()
  for Index, Pending in ipairs(self.PendingPakList) do
    if Pending.bPlayerResult then
      table.remove(self.PendingPakList, Index)
      _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Confirm Player RemovedIndex=%d PendingCount=%d Pending=[%s]", Index, #self.PendingPakList, self:_DumpPendingPaks()))
      return true
    end
  end
  _SP.Logger.LogWarn(string.format("HorseRaceLog [PendingPak] Confirm Player not found PendingCount=%d Pending=[%s]", #self.PendingPakList, self:_DumpPendingPaks()))
  return false
end

function s_HR_HR_HorseRaceGameplaySystem:ClearPendingPaks()
  if #self.PendingPakList > 0 then
    _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Clear PendingCount=%d Pending=[%s]", #self.PendingPakList, self:_DumpPendingPaks()))
  end
  self.PendingPakList = {}
end

function s_HR_HR_HorseRaceGameplaySystem:FlushPendingPaks()
  local PendingCount = #self.PendingPakList
  if 0 == PendingCount then
    return
  end
  local PendingList = self.PendingPakList
  self.PendingPakList = {}
  local bNetReady = self:IsNetReady()
  _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Flush begin Count=%d NetState=%s Order=[%s]", PendingCount, self:_GetNetStateName(), self:_DumpPendingPaks(PendingList)))
  for Index, Pending in ipairs(PendingList) do
    local Tag = Pending.bPlayerResult and "Player" or "NPC=" .. tostring(Pending.NPCInstanceID)
    if bNetReady then
      _SP.NetWork:SendPak(Pending.MsgType, Pending.ReqBody, Pending.bReliable)
    end
    _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Flush item Ordinal=%d/%d Tag=%s Msg=%s FinishTime=%s", Index, PendingCount, Tag, tostring(Pending.MsgType.message), tostring(Pending.ReqBody and Pending.ReqBody.finish_time)))
    if Pending.bPlayerResult or Pending.NPCInstanceID ~= nil or not bNetReady then
      self.PendingPakList[#self.PendingPakList + 1] = Pending
    end
  end
  _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] Flush end PendingCount=%d", #self.PendingPakList))
end

function s_HR_HR_HorseRaceGameplaySystem:OnInitialize(WaitingList)
  self.HorseRaceTrackSystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceTrackSystem")
  self.HorseRaceGameplayWaitingListHandle = WaitingList:RegisterWaitingList("HorseRaceGameplay")
  self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  if not self.RaceCharacterManager then
    _SP.Logger.LogError("HorseRaceLog [Character] OnInitialize not found RaceCharacterManager")
  end
  if _SP.NetWork:IsNetMode() then
    self:SendPak(_SP.MsgInfo.MsgType.CS_REQ_HORSE_TRACK_LOADING_INFO, {}, false)
  else
    self:OnHorseRaceInfoRsp()
  end
  local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if not ConfirmAndPauseModule then
    _SP.Logger.LogWarn("s_HR_HR_HorseRaceGameplaySystem:OnInitialize ConfirmAndPauseModule is nil")
    return
  end
  ConfirmAndPauseModule:SetFeatureInfoVisible(false, "HorseRace_Start")
end

function s_HR_HR_HorseRaceGameplaySystem:OnUnInitialize()
  self:_CompleteClaimReplayAward(-1, nil)
  if self.ClaimReplayAwardRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ClaimReplayAwardRspHandle)
    self.ClaimReplayAwardRspHandle = nil
  end
  if self.ReqSubmitResultHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReqSubmitResultHandle)
    self.ReqSubmitResultHandle = nil
  end
  self.HorseRacingTable = nil
  self.HorseRacingConfig = nil
  self.HorseRaceTrack = nil
  self.HorseRaceTrackSystem = nil
  self.ReceResultPak = nil
  self.PendingPakList = {}
  self.RewardMsg = nil
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if HorseRaceGamePlaySystem then
    HorseRaceGamePlaySystem:UnInitGameplayData()
  else
    _SP.Logger.LogWarn("HorseRaceLog [State] OnUnInitialize not found HorseRaceGamePlaySystem")
  end
  self.Delegate_UpdateHorseRaceState = nil
  self.Delegate_StartCountDown = nil
  local GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if nil ~= GlobalTimeModule and self.TimeDilationKey then
    GlobalTimeModule:RequestCancelGlobalTimeDilation(self.TimeDilationKey, self)
    self.TimeDilationKey = nil
  end
  if self.OnPlayerEnterDestination then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnPlayerEnterDestination)
    self.OnPlayerEnterDestination = nil
  end
  self.RaceCharacterManager = nil
  if self.OnGEPlayFinish then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnGEPlayFinish)
    self.OnGEPlayFinish = nil
  end
  if self.OnGELoadFinish then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnGELoadFinish)
    self.OnGELoadFinish = nil
  end
  if self.OnHorRaceConfigLoadFinish then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnHorRaceConfigLoadFinish)
    self.OnHorRaceConfigLoadFinish = nil
  end
  self.LoadScenaioList = {}
  if self.StreamingSourceLoadHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.StreamingSourceLoadHandle)
    self.StreamingSourceLoadHandle = nil
  end
  self.bStreamingSourceReady = false
  self.bWaitFadeOut = false
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule then
    InputSystemSubModule:SetHorseRaceState(false)
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
  self.NetOnEstablishEventID = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
  self.NetHandler_NetDisConnected = nil
  if self.TrackLoadingInfoRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.TrackLoadingInfoRspHandle)
    self.TrackLoadingInfoRspHandle = nil
  end
  local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if not ConfirmAndPauseModule then
    _SP.Logger.LogWarn("s_HR_HR_HorseRaceGameplaySystem:OnUnInitialize ConfirmAndPauseModule is nil")
  else
    ConfirmAndPauseModule:SetFeatureInfoVisible(true, "HorseRace_End")
  end
end

function s_HR_HR_HorseRaceGameplaySystem:ClaimReplayAward(claim_times, callback, multi_act_claim)
  if type(callback) ~= "function" then
    _SP.Logger.LogError("HorseRaceLog [ReplayAward] callback is not a function")
    return false
  end
  if self.PendingClaimReplayAwardCallback ~= nil then
    _SP.Logger.LogWarn("HorseRaceLog [ReplayAward] request already pending")
    callback(-1, nil)
    return false
  end
  if self.bNetDisconnected or not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("HorseRaceLog [ReplayAward] network unavailable")
    callback(-1, nil)
    return false
  end
  if type(self.RaceTrackID) ~= "number" or self.RaceTrackID <= 0 or type(claim_times) ~= "number" or claim_times <= 0 then
    _SP.Logger.LogError("HorseRaceLog [ReplayAward] invalid request params, track_id=%s claim_times=%s", tostring(self.RaceTrackID), tostring(claim_times))
    callback(-1, nil)
    return false
  end
  self.PendingClaimReplayAwardCallback = callback
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HORSE_RACE_CLAIM_REPLAY_REWARD_REQ, {
    track_id = self.RaceTrackID,
    claim_times = claim_times,
    multi_act_claim = tonumber(multi_act_claim) or 0
  }, false)
  return true
end

function s_HR_HR_HorseRaceGameplaySystem:OnClaimReplayAwardRsp(msg)
  if self.PendingClaimReplayAwardCallback == nil then
    _SP.Logger.LogWarn("HorseRaceLog [ReplayAward] response without pending request")
    return
  end
  if nil == msg then
    _SP.Logger.LogError("HorseRaceLog [ReplayAward] response is nil")
    self:_CompleteClaimReplayAward(-1, nil, nil)
    return
  end
  self:_CompleteClaimReplayAward(tonumber(msg.result) or -1, msg.replay_rewards, msg.multi_act_rewards)
end

function s_HR_HR_HorseRaceGameplaySystem:_CompleteClaimReplayAward(result_code, replay_rewards, multi_act_rewards)
  local callback = self.PendingClaimReplayAwardCallback
  self.PendingClaimReplayAwardCallback = nil
  if nil ~= callback then
    callback(result_code, replay_rewards, multi_act_rewards)
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnCoreTick(DeltaTime)
  if self.Timer > 0 then
    self.Timer = self.Timer - DeltaTime
    if self.Timer <= 0 then
      self:OnGameStartCountDownOver()
    end
  end
  if self.FadeOutTime > 0 then
    self.FadeOutTime = self.FadeOutTime - DeltaTime
    if self.FadeOutTime <= 0 then
      self:OnGameStartCountDownOver()
    end
  end
  if self.FadeInTime > 0 then
    self.FadeInTime = self.FadeInTime - DeltaTime
    if self.FadeInTime <= 0 then
      local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
      if not HorseRaceGamePlaySystem then
        _SP.Logger.LogError("HorseRaceLog [State] OnCoreTick cant get HorseRaceGamePlaySystem")
        return
      end
      if self.CurState == UE.ESPHorseRaceState.Restarting then
        local HorseRaceInteractActorSystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceInteractActorSystem")
        if HorseRaceInteractActorSystem then
          HorseRaceInteractActorSystem:RestartRace()
        end
        if self.PendingResetTransform then
          if self.bStreamingSourceReady then
            HorseRaceGamePlaySystem:RestartRace()
            self:ResetCharLoc(self.PendingResetTransform)
            self:ResetAllNPCLoc()
            self.PendingResetTransform = nil
            HorseRaceGamePlaySystem:Reset()
            if self.BlackBoardTransitionID then
              _SP.UIManager:EndTransition(self.BlackBoardTransitionID, 0.5, "s_HR_HR_HorseRaceGameplaySystem")
            end
            self.FadeOutTime = 0.5
          else
            self.bWaitFadeOut = true
          end
        else
          HorseRaceGamePlaySystem:RestartRace()
          self:ResetCharLoc(HorseRaceGamePlaySystem:GetPlayerStartTransform())
          self:ResetAllNPCLoc()
          if self.BlackBoardTransitionID then
            _SP.UIManager:EndTransition(self.BlackBoardTransitionID, 0.5, "s_HR_HR_HorseRaceGameplaySystem")
          end
          self.FadeOutTime = 0.5
        end
      elseif self.CurState == UE.ESPHorseRaceState.Gaming then
        local ProcessSystem = self.GetSubModuleOtherSystem(self, "HorseRaceProcessSystem")
        if not ProcessSystem then
          _SP.Logger.LogError("HorseRaceLog [State] OnCoreTick cant find ProcessSystem")
          return
        end
        if ProcessSystem.CurPlayerRacePathProcess < tonumber(self.HorseRacingConfig.PlayerReverseShowUIProcess) then
          self:ResetCharLoc(HorseRaceGamePlaySystem:GetPlayerStartTransform())
          HorseRaceGamePlaySystem:ResetPlayerRace()
        else
          self:ResetCharLoc(HorseRaceGamePlaySystem:GetLastCheckPointTrans())
          HorseRaceGamePlaySystem:RefreshRealProcess()
        end
        ProcessSystem.LocReseting = false
        if self.BlackBoardTransitionID then
          _SP.UIManager:EndTransition(self.BlackBoardTransitionID, 0.5, "s_HR_HR_HorseRaceGameplaySystem")
        end
        self.FadeOutTime = 0.5
      end
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnHorseRaceInfoRsp(msg)
  if _SP.NetWork:IsNetMode() then
    if self.TrackLoadingInfoRspHandle then
      _SP.NetWork:UnRegisterNetHandler(self.TrackLoadingInfoRspHandle)
      self.TrackLoadingInfoRspHandle = nil
    end
    if msg.result > 0 then
      _SP.Logger.LogError(string.format("HorseRaceLog [Network] OnHorseRaceInfoRsp Track Loading Info Error result=%d", msg.result))
      return
    end
    self.RaceTrackID = msg.track_id
    self.CharacterID = msg.character_id
    self.PersonalBest = msg.personal_best
    self.LastPersonalBest = msg.personal_best
    _SP.Logger.Log(string.format("HorseRaceLog [Network] OnHorseRaceInfoRsp TrackID=%d CharacterID=%d PersonalBest=%d", msg.track_id, msg.character_id, msg.personal_best))
  else
    self.RaceTrackID = 2
    self.CharacterID = 1001
  end
  if not self.HorseRacingConfig then
    _SP.Logger.LogCfgError("C_HorseRaceConfig", nil, nil, "HorseRaceLog [Network] OnHorseRaceInfoRsp C_HorseRaceConfig table not found")
    return
  end
  self.HorseID = self.HorseRacingConfig.DefaultHorseID
  self.HorseRaceTrackData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceTrack, self.RaceTrackID)
  if not self.HorseRaceTrackData then
    _SP.Logger.LogCfgError("C_HorseRaceTrack", self.RaceTrackID, nil, "HorseRaceLog [Network] OnHorseRaceInfoRsp cant find TrackData RaceTrackID=%d", self.RaceTrackID)
    return
  end
  local HorseRaceTrack_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack)
  if not HorseRaceTrack_P then
    _SP.Logger.LogCfgError("P_HorseRaceTrack", nil, nil, "HorseRaceLog [Network] OnHorseRaceInfoRsp P_HorseRaceTrack table not found RaceTrackID=%d", self.RaceTrackID)
  end
  self.bIsTaskTrack = HorseRaceTrack_P and HorseRaceTrack_P[self.RaceTrackID] and HorseRaceTrack_P[self.RaceTrackID].TrackType == _SP.DataManager.DataEnumTypeConfig.ETrackType.Task
  self.RuleID = HorseRaceTrack_P and HorseRaceTrack_P[self.RaceTrackID] and HorseRaceTrack_P[self.RaceTrackID].ruleID or 0
  if not _SP.NetWork:IsNetMode() then
    local HorseRaceDebug = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceDebug)
    if HorseRaceDebug and HorseRaceDebug[2] and 2 == HorseRaceDebug[2].ID then
      self.RuleID = HorseRaceDebug[2].RuleID
      self.ParentSubModule.bDebug = true
    end
  end
  if nil == self.HorseRacingTable or nil == self.HorseRacingTable[self.RuleID] then
    _SP.Logger.LogError(string.format("HorseRaceLog [Network] OnHorseRaceInfoRsp HorseRacingTable not found RaceTrackID=%d RuleID=%d", self.RaceTrackID, self.RuleID))
    return nil
  end
  self.GameplayID = self.HorseRacingTable[self.RuleID].GameplayID
  _SP.Logger.Log(string.format("HorseRaceLog [Network] OnHorseRaceInfoRsp RuleID=%d GameplayID=%d", self.RuleID, self.GameplayID))
  self.OnHorRaceConfigLoadFinish = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHorseRaceConfigLoadFinish, self, self.OnCPPDataConfigLoadFinish)
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if HorseRaceGamePlaySystem then
    local FinishProcess = self.HorseRacingTable[self.RuleID].FinishProcess > 0 and self.HorseRacingTable[self.RuleID].FinishProcess < 1 and self.HorseRacingTable[self.RuleID].FinishProcess or 1
    HorseRaceGamePlaySystem:InitGameplayData(self.ParentSubModule.SubModuleConfig.HorseRaceConfig, self.GameplayID, self.HorseRacingTable[self.RuleID].TargetLaps, FinishProcess)
    self.WaitingLoadFinishList[LoadItem.CppDataAsset] = false
    self.WaitingLoadFinishList[LoadItem.CharacterCreate] = false
  else
    _SP.Logger.LogError("HorseRaceLog [Load] OnHorseRaceInfoRsp cant find HorseRaceGamePlaySystem")
    return
  end
  local HorseRaceInteractActorSystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceInteractActorSystem")
  if HorseRaceInteractActorSystem then
    self.WaitingLoadFinishList[LoadItem.InteractingObject] = false
    HorseRaceInteractActorSystem:InitInteractingObject(self.GameplayID)
  else
    _SP.Logger.LogWarn("HorseRaceLog [Load] OnHorseRaceInfoRsp HorseRaceInteractActorSystem not found InteractingObject load skipped")
  end
  local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
  if ScenarioSubModule then
    local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= ScenarioSystem then
      if self.HorseRaceTrackData.ExtraReadyAnimID and #self.HorseRaceTrackData.ExtraReadyAnimID > 0 then
        for i, v in ipairs(self.HorseRaceTrackData.ExtraReadyAnimID) do
          self.LoadScenaioList[v] = false
          local PlayerParams = ScenarioSystem:GetPlayerParams()
          PlayerParams.ScenarioInstanceID = v
          ScenarioSystem:PrepareAssets(PlayerParams)
          self.WaitingLoadFinishList[LoadItem.Scenario] = false
        end
        self.DelegateHandle_AssetPrepare = ScenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
      end
      if self.HorseRaceTrackData.ExtraFinishAnimID and #self.HorseRaceTrackData.ExtraFinishAnimID > 0 then
        for i, v in ipairs(self.HorseRaceTrackData.ExtraFinishAnimID) do
          self.LoadScenaioList[v] = false
          local PlayerParams = ScenarioSystem:GetPlayerParams()
          PlayerParams.ScenarioInstanceID = v
          ScenarioSystem:PrepareAssets(PlayerParams)
          self.WaitingLoadFinishList[LoadItem.Scenario] = false
        end
        if not self.DelegateHandle_AssetPrepare then
          self.DelegateHandle_AssetPrepare = ScenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
        end
      end
    end
  end
  if HorseRaceGamePlaySystem then
    local LoadGEList = _SP.BaseType.TArray.new()
    if self.HorseRacingTable[self.RuleID].ReadyAnimID > 0 then
      LoadGEList:Add(self.HorseRacingTable[self.RuleID].ReadyAnimID)
    end
    if self.HorseRacingTable[self.RuleID].FinishAnimID > 0 then
      LoadGEList:Add(self.HorseRacingTable[self.RuleID].FinishAnimID)
    end
    if LoadGEList:Length() > 0 then
      HorseRaceGamePlaySystem:LoadCameraGE(_SP.TypeConversion.toUETArray(LoadGEList))
      self.WaitingLoadFinishList[LoadItem.GE] = false
    end
  end
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    local SubLevelDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldRegionSubLevels)
    local SubLevelData = SubLevelDataTable[self.HorseRacingTable[self.RuleID].TargetLI]
    if SubLevelData then
      self.LoadLevelInstanceHandle = WorldRegionModule:LoadSubLevelDynamic(SubLevelData.LevelPath, SubLevelData.RelativeLoc, SubLevelData.RelativeRot)
      self.OnSubLevelLoadedHandle = WorldRegionModule:RegisterSubLevelLoadedDelegate(self, self.OnSubLevelLoaded)
      self.WaitingLoadFinishList[LoadItem.LevelInstance] = false
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnInteractingObjectCreateOver()
  self.WaitingLoadFinishList[LoadItem.InteractingObject] = true
  _SP.Logger.Log("HorseRaceLog [Load] InteractingObject LoadFinish")
  self:CheckAllLoadFinish()
end

function s_HR_HR_HorseRaceGameplaySystem:OnCPPDataConfigLoadFinish()
  _SP.CppEventCenter:UnRegisterCppEvent(self.OnHorRaceConfigLoadFinish)
  self.OnHorRaceConfigLoadFinish = nil
  self.WaitingLoadFinishList[LoadItem.CppDataAsset] = true
  _SP.Logger.Log("HorseRaceLog [Load] CppDataAsset LoadFinish")
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if not HorseRaceGamePlaySystem then
    _SP.Logger.LogError("HorseRaceLog [Load] OnCPPDataConfigLoadFinish cant get HorseRaceGamePlaySystem")
    return
  end
  local SpawnParam = UE.FRaceCharacterSpawnParameters()
  SpawnParam.RiderPawnID = self.CharacterID
  SpawnParam.IsPlayerControlled = true
  SpawnParam.SpawnTransform = HorseRaceGamePlaySystem:GetPlayerStartTransform()
  SpawnParam.HorsePawnID = self.HorseID
  self.PlayerInstanceID = self.RaceCharacterManager:CreateRaceCharacter(SpawnParam)
  HorseRaceGamePlaySystem:SetPlayerInstanceID(self.PlayerInstanceID)
  _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish PlayerInstanceID=%d", self.PlayerInstanceID))
  self.CreateCharacterHandle = self.RaceCharacterManager:RegisterOnCreateRaceCharacterReadyDelegate(self, self.OnCharacterCreateReady)
  local RaceRiderTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceRiderTable)
  if not RaceRiderTable then
    _SP.Logger.LogCfgError("C_HorseRaceRiderTable", nil, nil, "HorseRaceLog [Character] OnCPPDataConfigLoadFinish C_HorseRaceRiderTable not found, skip NPC create")
    return
  end
  local matched = {}
  for _, row in pairs(RaceRiderTable) do
    if row and row.GameplayID == self.GameplayID then
      matched[#matched + 1] = row
    end
  end
  table.sort(matched, function(a, b)
    return (a.ID or 0) < (b.ID or 0)
  end)
  _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish RiderTable matched GameplayID=%d count=%d", self.GameplayID, #matched))
  if #matched > 3 then
    local trimmed = {}
    for i = 1, 3 do
      trimmed[i] = matched[i]
    end
    matched = trimmed
  end
  table.sort(matched, function(a, b)
    return (a.RandomOrder or 0) < (b.RandomOrder or 0)
  end)
  self.RaceRiderTable = matched
  if 0 == #self.RaceRiderTable then
    _SP.Logger.LogWarn(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish RiderTable no row matched GameplayID=%d player can solo", self.GameplayID))
    return
  end
  if #self.RaceRiderTable < 3 then
    _SP.Logger.LogWarn(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish RiderTable rows<3 GameplayID=%d count=%d", self.GameplayID, #self.RaceRiderTable))
  end
  for i, row in pairs(self.RaceRiderTable) do
    _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish RiderTable[%d] NPCID=%d CharPawn=%d HorsePawn=%d RandomOrder=%d", i, row.ID, row.CharacterPawnID, row.HorsePawnID, row.RandomOrder or 0))
  end
  local NPCIDs = {}
  local PathIDs = {}
  local RubberConfigIDs = {}
  local CharPawnIDs = {}
  local HorsePawnIDs = {}
  local usedPaths = {}
  for _, row in pairs(self.RaceRiderTable) do
    local availables = {}
    if row.NPCPathList then
      for _, pid in ipairs(row.NPCPathList) do
        if not usedPaths[pid] then
          local pathConfig = HorseRaceGamePlaySystem:GetNPCPathDataByID(pid)
          if pathConfig and pathConfig.ID == pid then
            availables[#availables + 1] = pid
          end
        end
      end
    end
    if 0 == #availables then
      local listStr = ""
      if row.NPCPathList then
        for _, pid in ipairs(row.NPCPathList) do
          listStr = listStr .. tostring(pid) .. ","
        end
      end
      _SP.Logger.LogWarn(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish NPC pool exhausted skip NPCID=%d NPCPathList=[%s]", row.ID, listStr))
    else
      local pickIdx = math.random(1, #availables)
      local picked = availables[pickIdx]
      usedPaths[picked] = true
      NPCIDs[#NPCIDs + 1] = row.ID
      PathIDs[#PathIDs + 1] = picked
      RubberConfigIDs[#RubberConfigIDs + 1] = row.RubberConfigID or 0
      CharPawnIDs[#CharPawnIDs + 1] = row.CharacterPawnID
      HorsePawnIDs[#HorsePawnIDs + 1] = row.HorsePawnID
      _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish NPC pick NPCID=%d PathID=%d Pool=%d PickedIdx=%d", row.ID, picked, #availables, pickIdx))
    end
  end
  if 0 == #NPCIDs then
    _SP.Logger.LogWarn("HorseRaceLog [Character] OnCPPDataConfigLoadFinish NPCInfoList empty after path selection (player solo)")
    return
  end
  local NPCIDsUE = _SP.BaseType.TArray.new()
  local PathIDsUE = _SP.BaseType.TArray.new()
  local RubberConfigIDsUE = _SP.BaseType.TArray.new()
  for i = 1, #NPCIDs do
    NPCIDsUE:Add(NPCIDs[i])
    PathIDsUE:Add(PathIDs[i])
    RubberConfigIDsUE:Add(RubberConfigIDs[i])
  end
  _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish PrepareNPCPaths enter Count=%d", #NPCIDs))
  local SpawnTransforms = HorseRaceGamePlaySystem:PrepareNPCPaths(_SP.TypeConversion.toUETArray(NPCIDsUE), _SP.TypeConversion.toUETArray(PathIDsUE), _SP.TypeConversion.toUETArray(RubberConfigIDsUE))
  local returnedCount = SpawnTransforms and SpawnTransforms:Length() or 0
  _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish PrepareNPCPaths exit ReturnedCount=%d", returnedCount))
  if returnedCount ~= #NPCIDs then
    _SP.Logger.LogWarn(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish PrepareNPCPaths returned count mismatch expected=%d got=%d", #NPCIDs, returnedCount))
    return
  end
  self.WaitingLoadFinishList[LoadItem.NPCCreate] = false
  self.NPCInfoList = {}
  self.PendingReadyCount = 0
  for i = 1, #NPCIDs do
    local SpawnTransform = SpawnTransforms:Get(i)
    local NPCParam = UE.FRaceCharacterSpawnParameters()
    NPCParam.RiderPawnID = CharPawnIDs[i]
    NPCParam.IsPlayerControlled = false
    NPCParam.SpawnTransform = SpawnTransform
    NPCParam.HorsePawnID = HorsePawnIDs[i]
    local NPCInstanceID = self.RaceCharacterManager:CreateRaceCharacter(NPCParam)
    self.NPCInfoList[i] = {
      NPCID = NPCIDs[i],
      CharacterPawnID = CharPawnIDs[i],
      HorsePawnID = HorsePawnIDs[i],
      NPCPathID = PathIDs[i],
      SpawnTransform = SpawnTransform,
      InstanceID = NPCInstanceID,
      Ready = false
    }
    self.PendingReadyCount = self.PendingReadyCount + 1
    _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCPPDataConfigLoadFinish CreateNPC NPCID=%d CharPawn=%d HorsePawn=%d PathID=%d InstanceID=%d", NPCIDs[i], CharPawnIDs[i], HorsePawnIDs[i], PathIDs[i], NPCInstanceID))
  end
  self.HorseRaceTrackSystem:InitData()
end

function s_HR_HR_HorseRaceGameplaySystem:OnCharacterCreateReady(InstanceID)
  if self.PlayerInstanceID == InstanceID then
    local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
    if not HorseRaceGamePlaySystem then
      _SP.Logger.LogError("HorseRaceLog [Character] OnCharacterCreateReady cant get HorseRaceGamePlaySystem")
      return
    end
    self:ResetCharLoc(HorseRaceGamePlaySystem:GetPlayerStartTransform())
    self:SetCharacterInput(false)
    self.WaitingLoadFinishList[LoadItem.CharacterCreate] = true
    _SP.Logger.Log("HorseRaceLog [Load] CharacterCreate LoadFinish")
    local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
    if nil ~= InputSystemSubModule then
      InputSystemSubModule:SetHorseRaceState(true)
    end
    self:CheckAllLoadFinish()
  else
    local matched
    for _, info in ipairs(self.NPCInfoList) do
      if info.InstanceID == InstanceID then
        matched = info
        break
      end
    end
    if not matched then
      _SP.Logger.LogWarn(string.format("HorseRaceLog [Character] OnCharacterCreateReady InstanceID not in NPCInfoList InstanceID=%d", InstanceID))
      return
    end
    if matched.Ready then
      return
    end
    matched.Ready = true
    self.PendingReadyCount = self.PendingReadyCount - 1
    _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCharacterCreateReady NPC ready NPCID=%d InstanceID=%d Pending=%d", matched.NPCID, InstanceID, self.PendingReadyCount))
    self.RaceCharacterManager:ResetRaceCharacterTo(InstanceID, matched.SpawnTransform)
    self:SetCharacterInput(false, InstanceID)
    if 0 == self.PendingReadyCount then
      self.WaitingLoadFinishList[LoadItem.NPCCreate] = true
      _SP.Logger.Log("HorseRaceLog [Load] NPCCreate LoadFinish")
      local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
      if HorseRaceGamePlaySystem then
        local NPCIDsUE = _SP.BaseType.TArray.new()
        local InstanceIDsUE = _SP.BaseType.TArray.new()
        for _, info in ipairs(self.NPCInfoList) do
          NPCIDsUE:Add(info.NPCID)
          InstanceIDsUE:Add(info.InstanceID)
        end
        _SP.Logger.Log(string.format("HorseRaceLog [Character] OnCharacterCreateReady BindNPCInstanceIDs Count=%d", #self.NPCInfoList))
        HorseRaceGamePlaySystem:BindNPCInstanceIDs(_SP.TypeConversion.toUETArray(NPCIDsUE), _SP.TypeConversion.toUETArray(InstanceIDsUE))
      end
      self:CheckAllLoadFinish()
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnHorseRaceGELoadFinish()
  if self.OnGELoadFinish then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnGELoadFinish)
    self.OnGELoadFinish = nil
  end
  self.WaitingLoadFinishList[LoadItem.GE] = true
  _SP.Logger.Log("HorseRaceLog [Load] GE LoadFinish")
  self:CheckAllLoadFinish()
end

function s_HR_HR_HorseRaceGameplaySystem:OnScenarioAssetPrepared(ScenarioID)
  self.LoadScenaioList[ScenarioID] = true
  for _, v in pairs(self.LoadScenaioList) do
    if false == v then
      return
    end
  end
  if self.DelegateHandle_AssetPrepare ~= nil then
    local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
    if ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      if ScenarioSys then
        ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
      else
        _SP.Logger.LogError("HorseRaceLog [Load] OnScenarioAssetPrepared ScenarioSys not found")
      end
      self.DelegateHandle_AssetPrepare = nil
    else
      _SP.Logger.LogError("HorseRaceLog [Load] OnScenarioAssetPrepared ScenarioModule not found")
      self.DelegateHandle_AssetPrepare = nil
    end
  end
  self.LoadScenaioList = {}
  self.WaitingLoadFinishList[LoadItem.Scenario] = true
  _SP.Logger.Log("HorseRaceLog [Load] Scenario LoadFinish")
  self:CheckAllLoadFinish()
end

function s_HR_HR_HorseRaceGameplaySystem:OnSubLevelLoaded(LoadedHandles)
  if self.LoadLevelInstanceHandle == LoadedHandles[1] then
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    WorldRegionModule:UnregisterSubLevelLoadedDelegate(self.OnSubLevelLoadedHandle)
    self.OnSubLevelLoadedHandle = nil
    self.WaitingLoadFinishList[LoadItem.LevelInstance] = true
    _SP.Logger.Log("HorseRaceLog [Load] LevelInstance LoadFinish")
    self:CheckAllLoadFinish()
  end
end

function s_HR_HR_HorseRaceGameplaySystem:CheckAllLoadFinish()
  for k, v in pairs(self.WaitingLoadFinishList) do
    if false == v then
      return
    end
  end
  _SP.Logger.Log("HorseRaceLog [Load] AllLoadFinish entering Ready state")
  self.WaitingLoadFinishList = nil
  self.HorseRaceGameplayWaitingListHandle:OnWaitingOver()
  self.HorseRaceGameplayWaitingListHandle = nil
  if self.CreateCharacterHandle then
    if self.RaceCharacterManager then
      self.RaceCharacterManager:UnRegisterOnCreateRaceCharacterReadyDelegate(self.CreateCharacterHandle)
    else
      _SP.Logger.LogError("HorseRaceLog [Character] CheckAllLoadFinish RaceCharacterManager is nil when unregistering CreateCharacterHandle")
    end
    self.CreateCharacterHandle = nil
  end
  self:UpdateHorseRaceState(UE.ESPHorseRaceState.Ready)
end

function s_HR_HR_HorseRaceGameplaySystem:OnActive()
  _SP.Logger.Log(string.format("HorseRaceLog [State] OnActive6 CurState=%d RuleID=%d", self.CurState, self.RuleID))
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if HorseRaceGamePlaySystem then
    self:ResetCharLoc(HorseRaceGamePlaySystem:GetPlayerStartTransform())
    self:ResetAllNPCLoc()
  end
  if self.HorseRaceTrackData.ExtraReadyAnimID and #self.HorseRaceTrackData.ExtraReadyAnimID > 0 then
    local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
    if ScenarioSubModule then
      local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
      if nil ~= ScenarioSystem then
        local PlayerParams = ScenarioSystem.GetPlayerParams()
        PlayerParams.ScenarioInstanceIDs = self.HorseRaceTrackData.ExtraReadyAnimID
        PlayerParams.PlayReason = "HorseRacePlayScenarioList"
        PlayerParams.LuaObj = self
        PlayerParams.LuaCallBack = self.OnScenarioListPlayOver
        ScenarioSystem:ControllerPlay(PlayerParams)
      end
    end
  elseif self.HorseRacingTable[self.RuleID].ReadyAnimID > 0 then
    local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
    if HorseRaceGamePlaySystem then
      HorseRaceGamePlaySystem:PlayCameraGE(self.HorseRacingTable[self.RuleID].ReadyAnimID)
      _SP.Logger.Log(string.format("HorseRaceLog [GE] OnActive PlayReadyGE ID=%d", self.HorseRacingTable[self.RuleID].ReadyAnimID))
      return
    end
  else
    self:OnHorseRaceGEPlayFinish()
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnScenarioListPlayOver()
  _SP.Logger.Log(string.format("HorseRaceLog [State] OnScenarioListPlayOver CurState=%d", self.CurState))
  if self.CurState == UE.ESPHorseRaceState.Ready then
    if self.HorseRacingTable[self.RuleID].ReadyAnimID > 0 then
      local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
      if HorseRaceGamePlaySystem then
        HorseRaceGamePlaySystem:PlayCameraGE(self.HorseRacingTable[self.RuleID].ReadyAnimID)
        _SP.Logger.Log(string.format("HorseRaceLog [GE] OnScenarioListPlayOver PlayReadyGE ID=%d", self.HorseRacingTable[self.RuleID].ReadyAnimID))
      end
    else
      self:OnHorseRaceGEPlayFinish()
    end
  elseif self.CurState == UE.ESPHorseRaceState.Finish then
    if not _SP.NetWork:IsNetMode() then
      self:OnHorseRaceResultSumitRsp()
    elseif self.ReqSubmitResultHandle then
      self.WaitingEnterBattleResult = true
      _SP.Logger.LogError("HorseRaceLog [Network] OnScenarioListPlayOver cant get ResultSubmit Rsp")
      return
    end
    if self.bIsTaskTrack then
      self:ExitGame()
    else
      self:UpdateHorseRaceState(UE.ESPHorseRaceState.BattleResult)
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnHorseRaceGEPlayFinish()
  _SP.Logger.Log(string.format("HorseRaceLog [GE] OnHorseRaceGEPlayFinish CurState=%d", self.CurState))
  if self.CurState == UE.ESPHorseRaceState.Ready then
    self:UpdateHorseRaceState(UE.ESPHorseRaceState.PreStart)
    self:SetTimer(tonumber(self.HorseRacingConfig.GameStartCountDownTime) + 0.5, true)
    _SP.CameraSystem:ResetCameraRotation()
  elseif self.CurState == UE.ESPHorseRaceState.Finish then
    if self.bIsTaskTrack then
      self.RaceCharacterManager:RecycleRaceCharacter(self.PlayerInstanceID)
      for _, info in ipairs(self.NPCInfoList) do
        if info.InstanceID and 0 ~= info.InstanceID then
          self.RaceCharacterManager:RecycleRaceCharacter(info.InstanceID)
        end
      end
      local HorseRaceInteractActorSystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceInteractActorSystem")
      if HorseRaceInteractActorSystem then
        _SP.Logger.Log("HorseRaceLog [GE] ClearAllInteractActor")
        HorseRaceInteractActorSystem:ClearAllInteractActor()
      end
    end
    if self.HorseRaceTrackData.ExtraFinishAnimID and #self.HorseRaceTrackData.ExtraFinishAnimID > 0 then
      local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
      if ScenarioSubModule then
        local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
        if nil ~= ScenarioSystem then
          local PlayerParams = ScenarioSystem.GetPlayerParams()
          PlayerParams.ScenarioInstanceIDs = self.HorseRaceTrackData.ExtraFinishAnimID
          PlayerParams.PlayReason = "HorseRacePlayScenarioList"
          PlayerParams.LuaObj = self
          PlayerParams.LuaCallBack = self.OnScenarioListPlayOver
          ScenarioSystem:ControllerPlay(PlayerParams)
        end
      end
    else
      self:OnScenarioListPlayOver()
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:UpdateHorseRaceState(NewState)
  if self.CurState == NewState then
    return
  end
  _SP.Logger.LogFormat("HorseRaceLog [State] UpdateHorseRaceState NewState=%d", NewState)
  if NewState == UE.ESPHorseRaceState.Start then
    self.CurRaceTime = self.CurRaceTime + 1
  end
  local oldIsGaming = self.CurState == UE.ESPHorseRaceState.Gaming
  local newIsGaming = NewState == UE.ESPHorseRaceState.Gaming
  if oldIsGaming ~= newIsGaming and NewState ~= UE.ESPHorseRaceState.Finish then
    self:SetCharacterInput(newIsGaming)
    self:SetAllNPCsCharacterInput(newIsGaming)
  end
  if NewState == UE.ESPHorseRaceState.Restarting then
    self:SetCharacterInput(false)
    self:SetAllNPCsCharacterInput(false)
  end
  self.Delegate_UpdateHorseRaceState:Broadcast(self.CurState, NewState)
  self.CurState = NewState
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if HorseRaceGamePlaySystem then
    HorseRaceGamePlaySystem:ChangeHorseRaceState(self.CurState)
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnHorRacePlayerEnterDestination()
  _SP.Logger.Log("HorseRaceLog [Finish] OnHorRacePlayerEnterDestination player entered destination")
  self:UpdateHorseRaceState(UE.ESPHorseRaceState.Finish)
  if _SP.NetWork:IsNetMode() then
    if self.ReqSubmitResultHandle then
      _SP.NetWork:UnRegisterNetHandler(self.ReqSubmitResultHandle)
      self.ReqSubmitResultHandle = nil
    end
    self.ReqSubmitResultHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_SUBMIT_HORSE_RACE_RESULT.cmd, self, self.OnHorseRaceResultSumitRsp)
    local ProcessSystem = self.GetSubModuleOtherSystem(self, "HorseRaceProcessSystem")
    if ProcessSystem then
      self:SubmitConfirmPak({
        MsgType = _SP.MsgInfo.MsgType.CS_REQ_SUBMIT_HORSE_RACE_RESULT,
        ReqBody = {
          track_id = self.RaceTrackID,
          finish_time = math.floor(ProcessSystem.CurProcessTime * 1000)
        },
        bReliable = false,
        bPlayerResult = true
      })
    else
      _SP.Logger.LogError("HorseRaceLog [Finish] OnHorRacePlayerEnterDestination ProcessSystem not found, player result not submitted")
    end
  end
  if not self.bIsTaskTrack then
    self:SetTimer(tonumber(self.HorseRacingConfig.BattleResultDelayTime))
  else
    self:PlayBattleResultShow()
  end
end

function s_HR_HR_HorseRaceGameplaySystem:PlayBattleResultShow()
  self:SetCharacterInput(false)
  self:SetAllNPCsCharacterInput(false)
  if self.HorseRacingTable[self.RuleID].FinishAnimID > 0 then
    local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
    if HorseRaceGamePlaySystem then
      HorseRaceGamePlaySystem:PlayCameraGE(self.HorseRacingTable[self.RuleID].FinishAnimID)
      _SP.Logger.Log(string.format("HorseRaceLog [GE] OnFinish PlayFinishGE ID=%d", self.HorseRacingTable[self.RuleID].FinishAnimID))
    end
  elseif #self.HorseRaceTrackData.ExtraFinishAnimID > 0 then
    if self.bIsTaskTrack then
      self.RaceCharacterManager:RecycleRaceCharacter(self.PlayerInstanceID)
      for _, info in ipairs(self.NPCInfoList) do
        if info.InstanceID and 0 ~= info.InstanceID then
          self.RaceCharacterManager:RecycleRaceCharacter(info.InstanceID)
        end
      end
      local HorseRaceInteractActorSystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceInteractActorSystem")
      if HorseRaceInteractActorSystem then
        _SP.Logger.Log("HorseRaceLog [GE] OnHorRacePlayerEnterDestination ClearAllInteractActor")
        HorseRaceInteractActorSystem:ClearAllInteractActor()
      end
    end
    local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
    if ScenarioSubModule then
      local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
      if nil ~= ScenarioSystem then
        local PlayerParams = ScenarioSystem.GetPlayerParams()
        PlayerParams.ScenarioInstanceIDs = self.HorseRaceTrackData.ExtraFinishAnimID
        PlayerParams.PlayReason = "HorseRacePlayScenarioList"
        PlayerParams.LuaObj = self
        PlayerParams.LuaCallBack = self.OnScenarioListPlayOver
        ScenarioSystem:ControllerPlay(PlayerParams)
      end
    end
  else
    self:OnScenarioListPlayOver()
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnHorseRaceResultSumitRsp(msg)
  if self.ReceResultPak == true then
    _SP.Logger.Log("HorseRaceLog [Network] OnHorseRaceResultSumitRsp Again")
    return
  end
  if _SP.NetWork:IsNetMode() then
    self.ReceResultPak = true
    self:ConfirmPlayerPendingPak()
    self.RewardMsg = msg
    if msg then
      _SP.Logger.Log(string.format("HorseRaceLog [Network] OnHorseRaceResultSumitRsp result=%d finish_time=%d track_id=%s is_cheat=%s itemCount=%d", msg.result, msg.finish_time, tostring(msg.track_id), tostring(msg.is_cheat), msg.items and #msg.items or 0))
      local OldPersonalBest = self.PersonalBest
      if 0 == OldPersonalBest or OldPersonalBest > msg.finish_time then
        self.PersonalBest = msg.finish_time
      end
      self.LastPersonalBest = OldPersonalBest
    end
    if self.ReqSubmitResultHandle then
      _SP.NetWork:UnRegisterNetHandler(self.ReqSubmitResultHandle)
      self.ReqSubmitResultHandle = nil
    end
    if self.CurState == UE.ESPHorseRaceState.Finish and true == self.WaitingEnterBattleResult then
      self.WaitingEnterBattleResult = false
      self:UpdateHorseRaceState(UE.ESPHorseRaceState.BattleResult)
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OpenMenu()
  self:UpdateHorseRaceState(UE.ESPHorseRaceState.Stop)
  self:GlobalTimeDilatio(true)
end

function s_HR_HR_HorseRaceGameplaySystem:ContinueRace()
  self:UpdateHorseRaceState(UE.ESPHorseRaceState.PreContinue)
  self:SetTimer(tonumber(self.HorseRacingConfig.ContinueWaitingTime) + 0.5, true)
  self.HorseRaceTrackSystem:SendMenuClick(4)
end

function s_HR_HR_HorseRaceGameplaySystem:RestartRace()
  _SP.Logger.Log("HorseRaceLog [Recovery] RestartRace")
  self.HorseRaceTrackSystem:SendMenuClick(3)
  self.HorseRaceTrackSystem:SendEndRace(2)
  self:UpdateHorseRaceState(UE.ESPHorseRaceState.Restarting)
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if not HorseRaceGamePlaySystem then
    _SP.Logger.LogError("HorseRaceLog [Recovery] RestartRace cant find HorseRaceGamePlaySystem")
    return
  end
  self:GlobalTimeDilatio(false)
  self:RequestStreamingSourceForReset(HorseRaceGamePlaySystem:GetPlayerStartTransform())
  self.BlackBoardTransitionID = _SP.UIManager:StartTransition(1, 0.5, "s_HR_HR_HorseRaceGameplaySystem:RestartRace")
  self.FadeInTime = 0.5
  self.RewardMsg = nil
  self.ReceResultPak = nil
  self:ClearPendingPaks()
end

function s_HR_HR_HorseRaceGameplaySystem:RelieveStagnate()
  _SP.Logger.Log("HorseRaceLog [Recovery] RelieveStagnate")
  self:GlobalTimeDilatio(false)
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if not HorseRaceGamePlaySystem then
    _SP.Logger.LogError("HorseRaceLog [Recovery] RelieveStagnate cant find HorseRaceGamePlaySystem")
    return
  end
  self:UpdateHorseRaceState(UE.ESPHorseRaceState.Gaming)
  self.BlackBoardTransitionID = _SP.UIManager:StartTransition(1, 0.5, "s_HR_HR_HorseRaceGameplaySystem:RelieveStagnate")
  self.FadeInTime = 0.5
  self.HorseRaceTrackSystem:SendMenuClick(1)
  self.HorseRaceTrackSystem:SendInterrupt()
end

function s_HR_HR_HorseRaceGameplaySystem:ReverseRocover()
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if not HorseRaceGamePlaySystem then
    _SP.Logger.LogError("HorseRaceLog [Recovery] ReverseRocover cant find HorseRaceGamePlaySystem")
    return
  end
  self:SetCharacterInput(false)
  self.BlackBoardTransitionID = _SP.UIManager:StartTransition(1, 0.5, "s_HR_HR_HorseRaceGameplaySystem:ReverseRocover")
  self.FadeInTime = 0.5
end

function s_HR_HR_HorseRaceGameplaySystem:ExitGame()
  if self.CurState ~= UE.ESPHorseRaceState.BattleResult then
    local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
    if ScenarioSubModule then
      local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
      if nil ~= ScenarioSystem and self.HorseRaceTrackData.ExtraFinishAnimID and #self.HorseRaceTrackData.ExtraFinishAnimID then
        for i, v in ipairs(self.HorseRaceTrackData.ExtraFinishAnimID) do
          ScenarioSystem:TryUnloadAssets(v)
        end
      end
    end
    self.HorseRaceTrackSystem:SendMenuClick(2)
    self.HorseRaceTrackSystem:SendEndRace(1)
  end
  self:UpdateHorseRaceState(UE.ESPHorseRaceState.TravelToBigWorld)
  self:GlobalTimeDilatio(false)
  _SP.Logger.Log("HorseRaceLog [Exit] ExitGame")
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    if self.HorseRaceTrackData.TeleportPointID and self.HorseRaceTrackData.TeleportPointID > 0 then
      WorldRegionModule:TravelToTeleportPoint(self.HorseRaceTrackData.TeleportPointID)
    else
      local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
      _SP.Logger.LogFormat("HorseRaceLog [Exit] ExitGame back to MapID=%d", FinishEnterMapMsg.world_map_id)
      WorldRegionModule:TravelToMapFormal(FinishEnterMapMsg.world_map_id, true, true, self, self.OnTravelToMapReady)
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnTravelToMapReady()
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("HorseRaceLog [Exit] OnTravelToMapReady back to MapID=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:ReleaseHoldForTravelToMap(FinishEnterMapMsg.world_map_id)
  end
end

function s_HR_HR_HorseRaceGameplaySystem:GlobalTimeDilatio(bRequest)
  local GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  local bHandleTimeDilatio = false
  if nil ~= GlobalTimeModule then
    if bRequest then
      if self.TimeDilationKey then
        GlobalTimeModule:RequestCancelGlobalTimeDilation(self.TimeDilationKey, self)
        self.TimeDilationKey = nil
      end
      self.TimeDilationKey = GlobalTimeModule:RequestGlobalTimeDilation(1, -1, 0, self)
      bHandleTimeDilatio = true
    elseif self.TimeDilationKey then
      GlobalTimeModule:RequestCancelGlobalTimeDilation(self.TimeDilationKey, self)
      self.TimeDilationKey = nil
      bHandleTimeDilatio = true
    end
  end
  if _SP.NetWork:IsNetMode() and bHandleTimeDilatio then
    local ReqBody = {
      track_id = self.RaceTrackID
    }
    if bRequest then
      self:SendPak(_SP.MsgInfo.MsgType.CS_REQ_PAUSE_HORSE_RACE, ReqBody, false)
    else
      self:SendPak(_SP.MsgInfo.MsgType.CS_REQ_UNPAUSE_HORSE_RACE, ReqBody, false)
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:SetTimer(Time, bNeedUI)
  self.Timer = Time
  if bNeedUI then
    self.Delegate_StartCountDown:Broadcast(Time)
  end
end

function s_HR_HR_HorseRaceGameplaySystem:SetCharacterInput(bEnable, InstanceID)
  if not self.RaceCharacterManager then
    _SP.Logger.LogError("HorseRaceLog [Character] SetCharacterInput not found RaceCharacterManager")
    return
  end
  local targetID = nil ~= InstanceID and InstanceID or self.PlayerInstanceID
  if self.CharacterInputState[targetID] == bEnable then
    return
  end
  if nil == InstanceID then
    local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
    if not InputSystemSubModule then
      _SP.Logger.LogError("HorseRaceLog [Character] SetCharacterInput cant find InputSystem")
      return
    end
    _SP.Logger.LogFormat("HorseRaceLog [Character] SetCharacterInput Player Enable=%s", tostring(bEnable))
    InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(bEnable, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.HorseRace, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look)
  end
  self.CharacterInputState[targetID] = bEnable
  if bEnable then
    self.RaceCharacterManager:EnableRaceCharacterInput(targetID)
  else
    self.RaceCharacterManager:DisableRaceCharacterInput(targetID)
  end
end

function s_HR_HR_HorseRaceGameplaySystem:SetAllNPCsCharacterInput(bEnable)
  if not self.NPCInfoList then
    return
  end
  for _, info in ipairs(self.NPCInfoList) do
    if info.InstanceID and 0 ~= info.InstanceID then
      self:SetCharacterInput(bEnable, info.InstanceID)
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:ResetCharLoc(NewTransform)
  self.RaceCharacterManager:ResetRaceCharacterTo(self.PlayerInstanceID, NewTransform)
  _SP.CameraSystem:ResetCameraRotation()
end

function s_HR_HR_HorseRaceGameplaySystem:ResetAllNPCLoc()
  if not self.NPCInfoList then
    return
  end
  for _, info in ipairs(self.NPCInfoList) do
    if info.InstanceID and 0 ~= info.InstanceID then
      self.RaceCharacterManager:ResetRaceCharacterTo(info.InstanceID, info.SpawnTransform)
    end
  end
end

function s_HR_HR_HorseRaceGameplaySystem:RequestStreamingSourceForReset(TargetTransform)
  if not TargetTransform then
    return
  end
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if not HorseRaceGamePlaySystem then
    return
  end
  if self.StreamingSourceLoadHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.StreamingSourceLoadHandle)
    self.StreamingSourceLoadHandle = nil
  end
  self.PendingResetTransform = TargetTransform
  self.bStreamingSourceReady = false
  self.bWaitFadeOut = false
  self.StreamingSourceLoadHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnLoadingActorStateUpdate, self, self.OnStreamingSourceLoadStateChange)
  HorseRaceGamePlaySystem:RequestPutStreamingSourceActor(TargetTransform, 10)
end

function s_HR_HR_HorseRaceGameplaySystem:OnStreamingSourceLoadStateChange(state)
  _SP.Logger.Log(string.format("HorseRaceLog [Streaming] OnStreamingSourceLoadStateChange state=%d bWaitFadeOut=%s", state, tostring(self.bWaitFadeOut)))
  if self.StreamingSourceLoadHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.StreamingSourceLoadHandle)
    self.StreamingSourceLoadHandle = nil
  end
  self.bStreamingSourceReady = true
  if self.bWaitFadeOut then
    self.bWaitFadeOut = false
    local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
    if HorseRaceGamePlaySystem then
      HorseRaceGamePlaySystem:RestartRace()
      if self.PendingResetTransform then
        self:ResetCharLoc(self.PendingResetTransform)
        self.PendingResetTransform = nil
      end
      self:ResetAllNPCLoc()
      HorseRaceGamePlaySystem:Reset()
    end
    if self.BlackBoardTransitionID then
      _SP.UIManager:EndTransition(self.BlackBoardTransitionID, 0.5, "s_HR_HR_HorseRaceGameplaySystem")
    end
    self.FadeOutTime = 0.5
  end
end

function s_HR_HR_HorseRaceGameplaySystem:OnGameStartCountDownOver()
  _SP.Logger.Log(string.format("HorseRaceLog [CountDown] OnGameStartCountDownOver CurState=%d", self.CurState))
  if self.CurState == UE.ESPHorseRaceState.PreStart then
    if _SP.NetWork:IsNetMode() then
      local ReqBody = {
        track_id = self.RaceTrackID
      }
      _SP.Logger.Log(string.format("HorseRaceLog [PendingPak] RaceStart TrackID=%d PendingCount=%d Pending=[%s]", self.RaceTrackID, #self.PendingPakList, self:_DumpPendingPaks()))
      self:SendPak(_SP.MsgInfo.MsgType.CS_REQ_START_HORSE_RACE, ReqBody, false)
    end
    self:UpdateHorseRaceState(UE.ESPHorseRaceState.Start)
    self:UpdateHorseRaceState(UE.ESPHorseRaceState.Gaming)
    _SP.CameraSystem:ResetCameraRotation()
  elseif self.CurState == UE.ESPHorseRaceState.PreContinue then
    self:UpdateHorseRaceState(UE.ESPHorseRaceState.Gaming)
    self:GlobalTimeDilatio(false)
  elseif self.CurState == UE.ESPHorseRaceState.Restarting then
    self:UpdateHorseRaceState(UE.ESPHorseRaceState.PreStart)
    self:SetTimer(tonumber(self.HorseRacingConfig.GameStartCountDownTime) + 0.5, true)
  elseif self.CurState == UE.ESPHorseRaceState.Gaming or self.CurState == UE.ESPHorseRaceState.Start then
    self:SetCharacterInput(true)
  elseif self.CurState == UE.ESPHorseRaceState.Finish then
    self:PlayBattleResultShow()
  end
end

return s_HR_HR_HorseRaceGameplaySystem
