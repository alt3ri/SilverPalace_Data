local s_HR_HRHS_HorseRaceHudSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HR_HRHS_HorseRaceHudSystem:OnConstruct()
  self.TrackInfoList = {}
  self.Delegate_CloseResetTip = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRankChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBuffChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLapChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HorseRaceTrackInfoEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_HORSE_TRACK_INFO.cmd, self, self.OnTrackInfoRsp)
  self.RANK_UPDATE_INTERVAL = 0.2
  self.LAP_UPDATE_INTERVAL = 0.5
  self._RankUpdateAccumulator = 1
  self._LapUpdateAccumulator = 1
end

function s_HR_HRHS_HorseRaceHudSystem:OnInitializeNetworkData()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_HORSE_TRACK_INFO, {}, false)
end

function s_HR_HRHS_HorseRaceHudSystem:OnInitialize()
  self.bShowBeginningUI = false
  self.HorseRaceModule = self:GetOtherSubModule("HorseRaceGameplay")
  if not self.HorseRaceModule then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:OnInitialize HorseRaceModule not found")
    return
  end
  self.HorseRaceGameplayStateChangeHandle = self.HorseRaceModule:RegisterHorseRaceGameplayStateChange(self, self.OnHorseRaceGameplayStateChange)
  self.TogglePlayerReverseHandle = self.HorseRaceModule:RegisterTogglePlayerReverse(self, self.OnTogglePlayerReverse)
  self.StartCountDownHandle = self.HorseRaceModule:RegisterStartCountDown(self, self.OnStartCountDown)
  self.RaceCharacterModule = self:GetOtherSubModule("RaceCharacterManager")
  if self.RaceCharacterModule then
    self.BuffChangedHandle = self.RaceCharacterModule:RegisterOnBuffAppliedDelegate(self, self.OnBuffChanged)
    self.BuffRemovedHandle = self.RaceCharacterModule:RegisterOnBuffRemovedDelegate(self, self.OnBuffRemoved)
  end
  self.ObserverHandle_CountDown = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceBigCountdown)
  if self.ObserverHandle_CountDown then
    self.ObserverHandle_CountDownActive = self.ObserverHandle_CountDown:RegisterOnSystemFunctionActive(self, self.UnInitPause)
    self.ObserverHandle_CountDownDeactive = self.ObserverHandle_CountDown:RegisterOnSystemFunctionDeActive(self, self.InitPause)
  end
  self.ParticipantInfoList = {}
  self.CurLap = 0
  self.RankSortBuffer = {}
  self.ChangedRanksBuffer = {}
end

function s_HR_HRHS_HorseRaceHudSystem:OnUnInitialize()
  if self.HorseRaceModule then
    self.HorseRaceModule:UnRegisterHorseRaceGameplayStateChange(self.HorseRaceGameplayStateChangeHandle)
    self.HorseRaceModule:UnRegisterTogglePlayerReverse(self.TogglePlayerReverseHandle)
    self.HorseRaceModule:UnRegisterStartCountDown(self.StartCountDownHandle)
    self.HorseRaceModule = nil
  end
  if self.RaceCharacterModule then
    if self.BuffChangedHandle then
      self.RaceCharacterModule:UnRegisterOnBuffAppliedDelegate(self.BuffChangedHandle)
      self.BuffChangedHandle = nil
    end
    if self.BuffRemovedHandle then
      self.RaceCharacterModule:UnRegisterOnBuffRemovedDelegate(self.BuffRemovedHandle)
      self.BuffRemovedHandle = nil
    end
    self.RaceCharacterModule = nil
  end
  self:UnInitPause()
  _SP.NetWork:UnRegisterNetHandler(self.HorseRaceTrackInfoEventID)
  if self.ObserverHandle_CountDown then
    self.ObserverHandle_CountDown:UnRegisterOnSystemFunctionActive(self.ObserverHandle_CountDownActive)
    self.ObserverHandle_CountDown:UnRegisterOnSystemFunctionDeActive(self.ObserverHandle_CountDownDeactive)
    self.ObserverHandle_CountDown = nil
  end
  self:_SetTickEnable(false)
  self.ParticipantInfoList = nil
  self.RankSortBuffer = nil
  self.TrackInfoList = nil
  self.ChangedRanksBuffer = nil
end

function s_HR_HRHS_HorseRaceHudSystem:GetParticipantIDList()
  local IDList = {}
  for ID, _ in pairs(self.ParticipantInfoList) do
    table.insert(IDList, ID)
  end
  return IDList
end

function s_HR_HRHS_HorseRaceHudSystem:GetParticipantNameByID(ParticipantID)
  if not self.ParticipantInfoList[ParticipantID] then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:GetParticipantNameByID ParticipantID:%q not found", ParticipantID)
    return ""
  end
  return self.ParticipantInfoList[ParticipantID].Name or ""
end

function s_HR_HRHS_HorseRaceHudSystem:OnTrackInfoRsp(MsgInfo)
  _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:OnTrackInfoRsp")
  if 0 == MsgInfo.result then
    _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:OnTrackInfoRsp Msg.result:%q", MsgInfo.result)
    self.TrackInfoList = MsgInfo.track_info
  else
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:OnTrackInfoRsp Msg.result:%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:GetParticipantInfoByID(ParticipantID)
  if not self.ParticipantInfoList[ParticipantID] then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:GetParticipantInfoByID ParticipantID:%q not found", ParticipantID)
    return nil
  end
  return self.ParticipantInfoList[ParticipantID]
end

function s_HR_HRHS_HorseRaceHudSystem:GetParticipantRankByID(ParticipantID)
  if not self.ParticipantInfoList[ParticipantID] then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:GetParticipantRankByID ParticipantID:%q not found", ParticipantID)
    return 0
  end
  return self.ParticipantInfoList[ParticipantID].Rank or 0
end

function s_HR_HRHS_HorseRaceHudSystem:GetPlayerBestRank()
  local HorseRaceModule = self:GetOtherSubModule("HorseRaceGameplay")
  if not HorseRaceModule then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:GetPlayerBestRank HorseRaceModule not found")
    return nil
  end
  for _, v in pairs(self.TrackInfoList or {}) do
    if v.track_id == HorseRaceModule:GetTrackID() then
      local ClaimedReward = v.claimed_reward
      if not ClaimedReward then
        return nil
      end
      local BestRank = 0
      for _, RewardType in pairs(ClaimedReward) do
        if RewardType > 0 and (0 == BestRank or RewardType < BestRank) then
          BestRank = RewardType
        end
      end
      if 0 == BestRank then
        return nil
      end
      return BestRank
    end
  end
  return nil
end

function s_HR_HRHS_HorseRaceHudSystem:GetAllRank()
  local RankList = {}
  for ID, ParticipantInfo in pairs(self.ParticipantInfoList) do
    RankList[ParticipantInfo.Rank] = ID
  end
  return RankList
end

function s_HR_HRHS_HorseRaceHudSystem:OnCoreTick(DeltaTime)
  self:_UpdateParticipantInfo()
  self._RankUpdateAccumulator = self._RankUpdateAccumulator + DeltaTime
  if self._RankUpdateAccumulator >= self.RANK_UPDATE_INTERVAL then
    self._RankUpdateAccumulator = 0
    self:_UpdateParticipantRank()
  end
  self._LapUpdateAccumulator = self._LapUpdateAccumulator + DeltaTime
  if self._LapUpdateAccumulator >= self.LAP_UPDATE_INTERVAL then
    self._LapUpdateAccumulator = 0
    self:_UpdateLap()
  end
end

function s_HR_HRHS_HorseRaceHudSystem:_UpdateParticipantInfo()
  if not self.HorseRaceModule then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:_UpdateParticipantInfo HorseRaceModule not found")
    return
  end
  local AllProcessData = self.HorseRaceModule:GetAllPlayerRacePathProcess()
  if not AllProcessData then
    _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:_UpdateParticipantInfo AllProcessData not found")
    return
  end
  for _, v in pairs(AllProcessData) do
    if not self.ParticipantInfoList[v.InstanceID] then
      _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:_UpdateParticipantInfo ParticipantInfoList[%q] not found", v.InstanceID)
    else
      self.ParticipantInfoList[v.InstanceID].Process = v.Process
      self.ParticipantInfoList[v.InstanceID].FinishTime = v.FinishTime
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:_UpdateParticipantRank()
  local Buffer = self.RankSortBuffer
  local Count = 0
  for _, Info in pairs(self.ParticipantInfoList) do
    Count = Count + 1
    Buffer[Count] = Info
  end
  for i = #Buffer, Count + 1, -1 do
    Buffer[i] = nil
  end
  table.sort(Buffer, self._CompareParticipantRank)
  local ChangedRanks = self.ChangedRanksBuffer
  local ChangedCount = 0
  for Rank = 1, Count do
    local Info = Buffer[Rank]
    if Info.Rank ~= Rank then
      Info.Rank = Rank
      ChangedCount = ChangedCount + 1
      local Item = ChangedRanks[ChangedCount] or {}
      Item.ID = Info.ID
      Item.NewRank = Rank
      ChangedRanks[ChangedCount] = Item
    end
  end
  for i = #ChangedRanks, ChangedCount + 1, -1 do
    ChangedRanks[i] = nil
  end
  if ChangedCount > 0 then
    _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:_UpdateParticipantRank RankChanged")
    self.OnRankChangedDelegate:Broadcast(ChangedRanks)
  end
end

function s_HR_HRHS_HorseRaceHudSystem._CompareParticipantRank(a, b)
  if (a.Process or 0) == (b.Process or 0) then
    return (a.FinishTime or math.huge) < (b.FinishTime or math.huge)
  else
    return (a.Process or 0) > (b.Process or 0)
  end
end

function s_HR_HRHS_HorseRaceHudSystem:_UpdateLap()
  if not self.HorseRaceModule then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:_UpdateLap HorseRaceModule not found")
    return
  end
  local CurLap = self.HorseRaceModule:GetCurCircle()
  if CurLap > self.CurLap then
    self.CurLap = CurLap
    _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:_UpdateLap LapChanged")
    self.OnLapChangedDelegate:Broadcast(self.CurLap)
  end
end

function s_HR_HRHS_HorseRaceHudSystem:OnHorseRaceGameplayStateChange(OldState, NewState)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:OnHorseRaceGameplayStateChange, OldState:%q, NewState:%q", OldState, NewState)
  if NewState == UE.ESPHorseRaceState.Ready then
    self:SetShowTrackIntro(true)
  elseif NewState == UE.ESPHorseRaceState.PreStart then
    self:InitHorseRaceInfo()
    self:UnInitPause()
    self:SetShowTrackIntro(false)
    self:SetShowHud(true)
    self:_SetTickEnable(true)
  elseif NewState == UE.ESPHorseRaceState.Gaming then
    self:InitPause()
  elseif NewState == UE.ESPHorseRaceState.PreContinue then
    self:UnInitPause()
  elseif NewState == UE.ESPHorseRaceState.Stop then
    self:UnInitPause()
  elseif NewState == UE.ESPHorseRaceState.Finish then
    self:SetShowFinishUI(true)
    self:UnInitPause()
  elseif NewState == UE.ESPHorseRaceState.BattleResult then
    self:_UpdateParticipantInfo()
    self:_UpdateParticipantRank()
    self:SetShowFinishUI(false)
    self:ShowSettlementUI()
    self:_SetTickEnable(false)
  end
end

function s_HR_HRHS_HorseRaceHudSystem:SetShowTrackIntro(bShow)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:SetShowTrackIntro bShow:%q", bShow)
  if bShow then
    self.bShowBeginningUI = true
    _SP.SystemFunctionController:SwitchMutexGroup("HorseRaceBeginningUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  else
    self.bShowBeginningUI = false
    local SwitchHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceBeginningUI)
    if SwitchHandle then
      SwitchHandle:OnSystemExit()
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:SetShowHud(bShow)
  _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:SetShowHud  bShow:%q", bShow)
  if bShow then
    local HorseRaceHUDModule = self:GetOtherSubModule("HorseRaceHUD")
    if HorseRaceHUDModule then
      HorseRaceHUDModule:PlayStartAnimation()
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:SetShowFinishUI(bShow)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:SetShowFinishUI bShow:%q", bShow)
  if bShow then
    _SP.SystemFunctionController:SwitchMutexGroup("HorseRaceEndUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  else
    local SwitchHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceEndUI)
    if SwitchHandle then
      SwitchHandle:OnSystemExit()
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:ShowSettlementUI()
  _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:ShowSettlementUI")
  local Handle = _SP.SystemFunctionController:SwitchGroupBySystemLogic("IntelSettlementUI", {}, "HorseRace")
  if not Handle then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:ShowSettlementUI SwitchFailed")
  end
end

function s_HR_HRHS_HorseRaceHudSystem:OnTogglePlayerReverse(bShow)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:OnTogglePlayerReverse bShow:%q", bShow)
  return self:SetShowForceResetTip(bShow)
end

function s_HR_HRHS_HorseRaceHudSystem:SetShowForceResetTip(bShow)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:SetShowForceResetTip bShow:%q", bShow)
  if bShow then
    self.bShowOutOfTrackTip = true
    local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
    if BottomPopupModule then
      local Info = {
        TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.HorseRaceOutOfTrack,
        Data = {TextID = 1830900025}
      }
      BottomPopupModule:PushNewTip(Info)
    end
  else
    self.bShowOutOfTrackTip = false
    self.Delegate_CloseResetTip:Broadcast()
  end
end

function s_HR_HRHS_HorseRaceHudSystem:OnStartCountDown(Time)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:OnStartCountDown Time:%q", Time)
  if nil == Time or Time <= 0 then
    return self:SetShowCountDown(false, Time)
  else
    return self:SetShowCountDown(true, Time)
  end
end

function s_HR_HRHS_HorseRaceHudSystem:OnBuffChanged(BuffID, BuffTypeID)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:OnBuffChanged Apply BuffID:%q, BuffTypeID:%q", BuffID, BuffTypeID)
  self.OnBuffChangedDelegate:Broadcast(BuffID, BuffTypeID, true)
end

function s_HR_HRHS_HorseRaceHudSystem:OnBuffRemoved(BuffID, BuffTypeID)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:OnBuffRemoved Remove BuffID:%q, BuffTypeID:%q", BuffID, BuffTypeID)
  self.OnBuffChangedDelegate:Broadcast(BuffID, BuffTypeID, false)
end

function s_HR_HRHS_HorseRaceHudSystem:SetShowCountDown(bShow, Time)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:SetShowCountDown bShow:%q, Time:%q", bShow, Time)
  if bShow then
    _SP.SystemFunctionController:SwitchMutexGroup("HorseRaceBigCountdown", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  else
    local SwitchHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceBigCountdown)
    if SwitchHandle then
      SwitchHandle:OnSystemExit()
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:InitPause()
  _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:InitPause")
  self.ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if self.ConfirmAndPauseModule and not self.ConfirmAndPauseModule:IsParamSet() then
    local PopupDialogParam = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.HorseRace,
      LuaObject = self,
      PauseButtonCallback = self.PauseButtonCallBack
    }
    self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParam)
  end
end

function s_HR_HRHS_HorseRaceHudSystem:UnInitPause()
  _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:UnInitPause")
  if self.ConfirmAndPauseModule and self.PauseHandle then
    self.ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
    self.PauseHandle = nil
  end
end

function s_HR_HRHS_HorseRaceHudSystem:PauseButtonCallBack(PauseButtonType)
  if PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Rechallenge then
    _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:PauseButtonCallBack PauseButtonType:Rechallenge")
    if self.HorseRaceModule then
      self.HorseRaceModule:RestartRace()
    end
  elseif PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:PauseButtonCallBack PauseButtonType:Quit")
    if self.HorseRaceModule then
      self.HorseRaceModule:ExitGame()
    end
  elseif PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Continue then
    _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:PauseButtonCallBack PauseButtonType:Continue")
    if self.HorseRaceModule then
      self.HorseRaceModule:ContinueRace()
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:InitHorseRaceInfo()
  _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:InitHorseRaceInfo")
  if not self.HorseRaceModule then
    _SP.Logger.LogWarn("s_HR_HRHS_HorseRaceHudSystem:InitHorseRaceInfo HorseRaceModule not found")
    return
  end
  self._RankUpdateAccumulator = 1
  self._LapUpdateAccumulator = 1
  self.CurLap = 0
  self.ParticipantInfoList = {}
  local AllProcessData = self.HorseRaceModule:GetAllPlayerRacePathProcess()
  if not AllProcessData then
    _SP.Logger.Log("s_HR_HRHS_HorseRaceHudSystem:InitHorseRaceInfo AllProcessData not found")
    return
  end
  local Count = 1
  for _, v in pairs(AllProcessData) do
    self.ParticipantInfoList[v.InstanceID] = {
      ID = v.InstanceID,
      bCurrentPlayer = v.IsPlayer,
      FinishTime = v.FinishTime,
      Process = 0,
      Rank = Count
    }
    Count = Count + 1
    if v.IsPlayer then
      local PlayerInfo = _SP.NetWork:GetPlayerInfo()
      self.ParticipantInfoList[v.InstanceID].Name = nil ~= PlayerInfo and PlayerInfo.role_name or "Player"
    else
      local HorseRaceRiderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceRiderTable, v.NPCID)
      if HorseRaceRiderData then
        self.ParticipantInfoList[v.InstanceID].Name = _SP.MultiLanguageManager:GetLanguageTransData(HorseRaceRiderData.PlayerName)
      else
        self.ParticipantInfoList[v.InstanceID].Name = tostring(v.NPCID)
      end
    end
  end
end

function s_HR_HRHS_HorseRaceHudSystem:_SetTickEnable(bEnable)
  _SP.Logger.LogFormat("s_HR_HRHS_HorseRaceHudSystem:_SetTickEnable bEnable:%q", bEnable)
  if bEnable and not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  elseif not bEnable and self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

return s_HR_HRHS_HorseRaceHudSystem
