local s_HR_HR_HorseRaceProcessSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HR_HR_HorseRaceProcessSystem:OnConstruct()
  self.bStopTiming = true
  self.PlayerInstanceID = 0
  self.CurPlayerRacePathProcess = 0
  self.CurProcessTime = 0
  self.CurLaps = 0
  self.StartTime = 0
  self.LocReseting = false
  self.Delegate_PlayerReverse = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bShowingReverseUI = false
  self.GlobalTimeModule = nil
  self.HorseRacingConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceConfig)
  if not self.HorseRacingConfig then
    _SP.Logger.LogCfgError("C_HorseRaceConfig", nil, nil, "HorseRaceLog [Process] OnConstruct C_HorseRaceConfig table not found")
  end
  self.UpdateTime = 0.1
  self.DeltaTime = 0
  self.HorseRaceGamePlaySystem_UE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  if not self.HorseRaceGamePlaySystem_UE then
    _SP.Logger.LogWarn("HorseRaceLog [Process] OnConstruct not found HorseRaceGamePlaySystem_UE")
  end
  if not self.HorseRaceGamePlaySystem_UE then
    _SP.Logger.LogWarn("HorseRaceLog [Process] OnConstruct not found HorseRaceGamePlaySystem_UE")
  end
  self.FScenarioPlayTime = {}
  self.FScenarioPlayList = {}
  self.RaceProgressData = {}
  self.bPendingFinishRefresh = false
  local HRSubModule = self.GetSubModule(self)
  self.HRGameplayStateChangeHandle = HRSubModule:RegisterHorseRaceGameplayStateChange(self, self.OnHRGameplayStateChange)
  self.OnNPCFinishHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCHorseRaceFinish, self, self.OnNPCHorseRaceFinish)
  self.ReqSubmitNPCResultHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_REPORT_NPC_FINISH.cmd, self, self.OnHorseRaceNPCResultSumitRsp)
end

function s_HR_HR_HorseRaceProcessSystem:OnInitialize()
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
end

function s_HR_HR_HorseRaceProcessSystem:OnActive()
  local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem and HorseRaceGameplaySystem.HorseRaceTrackData then
    local TrackData = HorseRaceGameplaySystem.HorseRaceTrackData
    if TrackData.FScenarioPlayTime and TrackData.FScenarioPlayList then
      for i, v in ipairs(TrackData.FScenarioPlayTime) do
        self.FScenarioPlayTime[i] = v
      end
      for i, v in ipairs(TrackData.FScenarioPlayList) do
        self.FScenarioPlayList[i] = v
      end
    end
  else
    _SP.Logger.LogError("HorseRaceLog [Process] OnActive HorseRaceGameplaySystem or HorseRaceTrackData not found")
  end
end

function s_HR_HR_HorseRaceProcessSystem:OnHRGameplayStateChange(OldState, NewState)
  if NewState == UE.ESPHorseRaceState.Start or NewState == UE.ESPHorseRaceState.Gaming then
    self.bStopTiming = false
  else
    self.bStopTiming = true
  end
  if NewState == UE.ESPHorseRaceState.Restarting then
    self.CurProcessTime = 0
    self.DeltaTime = 0
    self.CurPlayerRacePathProcess = 0
    self.CurLaps = 0
    self.Delegate_PlayerReverse:Broadcast(false)
    self.bShowingReverseUI = false
    for _, entry in pairs(self.RaceProgressData) do
      entry.Process = 0
      entry.Distance = 0
      entry.IsFinished = false
      entry.FinishTime = nil
    end
    local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
    if HorseRaceGameplaySystem and HorseRaceGameplaySystem.HorseRaceTrackData then
      local TrackData = HorseRaceGameplaySystem.HorseRaceTrackData
      self.FScenarioPlayTime = {}
      self.FScenarioPlayList = {}
      if TrackData.FScenarioPlayTime and TrackData.FScenarioPlayList then
        for i, v in ipairs(TrackData.FScenarioPlayTime) do
          self.FScenarioPlayTime[i] = v
        end
        for i, v in ipairs(TrackData.FScenarioPlayList) do
          self.FScenarioPlayList[i] = v
        end
      end
    else
      _SP.Logger.LogWarn("HorseRaceLog [Process] OnHRGameplayStateChange Restarting HorseRaceGameplaySystem or TrackData not found")
    end
  end
  if NewState == UE.ESPHorseRaceState.Finish and self.RaceProgressData[0] then
    local playerEntry = self.RaceProgressData[0]
    playerEntry.IsFinished = true
    playerEntry.Process = 1.0
    playerEntry.FinishTime = self.CurProcessTime
    playerEntry.Distance = 0
    self.bPendingFinishRefresh = true
  end
  if NewState == UE.ESPHorseRaceState.Ready then
    self:BuildRaceProgressData()
  end
end

function s_HR_HR_HorseRaceProcessSystem:BuildRaceProgressData()
  local HRGameplaySys = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if not HRGameplaySys then
    _SP.Logger.LogError("HorseRaceLog [Process] BuildRaceProgressData HorseRaceGameplaySystem not found")
    return
  end
  self.RaceProgressData = {}
  local playerID = HRGameplaySys.PlayerInstanceID
  if playerID and 0 ~= playerID then
    self.RaceProgressData[0] = {
      InstanceID = playerID,
      Process = 0,
      Distance = 0,
      IsPlayer = true,
      IsFinished = false,
      FinishTime = nil
    }
  end
  local npcCount = 0
  if HRGameplaySys.NPCInfoList then
    for _, info in ipairs(HRGameplaySys.NPCInfoList) do
      if info.NPCID then
        self.RaceProgressData[info.NPCID] = {
          NPCID = info.NPCID,
          InstanceID = info.InstanceID,
          Process = 0,
          Distance = 0,
          IsPlayer = false,
          IsFinished = false,
          FinishTime = nil
        }
        npcCount = npcCount + 1
      end
    end
  end
  _SP.Logger.Log(string.format("HorseRaceLog [Process] BuildRaceProgressData PlayerID=%d NPCCount=%d", playerID or 0, npcCount))
end

function s_HR_HR_HorseRaceProcessSystem:OnCoreTick(DeltaTime)
  if not self.HorseRaceGamePlaySystem_UE then
    _SP.Logger.LogError("HorseRaceLog [Process] OnCoreTick HorseRaceGamePlaySystem_UE is nil")
    return
  end
  if self.bPendingFinishRefresh then
    self.bPendingFinishRefresh = false
    self:RefreshRaceProgressData()
  end
  if self.bStopTiming then
    return
  end
  if self.GlobalTimeModule then
    DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  self.CurProcessTime = self.CurProcessTime + DeltaTime
  self.DeltaTime = self.DeltaTime + DeltaTime
  if self.DeltaTime >= self.UpdateTime then
    self.DeltaTime = 0
    self.CurPlayerRacePathProcess = self.HorseRaceGamePlaySystem_UE:GetCurRacePathProcess()
    self.CurPlayerRacePathProcess = self.CurPlayerRacePathProcess > 1 and 1 or self.CurPlayerRacePathProcess
    self.CurLaps = self.HorseRaceGamePlaySystem_UE:GetCurFinishLap()
    local DeltaProcess = self.HorseRaceGamePlaySystem_UE:GetDeltaCurProcessAndRealProcess()
    if self.ParentSubModule.bDebug then
      _SP.Logger.Log(string.format("HorseRaceLog [Process] Tick CurProcessTime=%.3f DeltaProcess=%.2f", self.CurProcessTime, DeltaProcess))
    end
    if not self.HorseRacingConfig then
      _SP.Logger.LogWarn("HorseRaceLog [Process] OnCoreTick HorseRacingConfig is nil")
      return
    end
    if DeltaProcess < tonumber(self.HorseRacingConfig.PlayerReverseShowUIProcess) and self.bShowingReverseUI == true then
      self.Delegate_PlayerReverse:Broadcast(false)
      self.bShowingReverseUI = false
    end
    if DeltaProcess > tonumber(self.HorseRacingConfig.PlayerReverseShowUIProcess) and false == self.bShowingReverseUI and DeltaProcess < tonumber(self.HorseRacingConfig.PlayerReverseMaxProcess) then
      self.Delegate_PlayerReverse:Broadcast(true)
      self.bShowingReverseUI = true
    end
    if DeltaProcess > tonumber(self.HorseRacingConfig.PlayerReverseMaxProcess) and not self.LocReseting then
      self.Delegate_PlayerReverse:Broadcast(false)
      self.bShowingReverseUI = false
      local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
      if HorseRaceGameplaySystem then
        HorseRaceGameplaySystem:ReverseRocover()
        self.LocReseting = true
      else
        _SP.Logger.LogError("HorseRaceLog [Process] OnCoreTick cant find HorseRaceGameplaySystem for ReverseRocover")
      end
    end
    self:CheckScenarioTrigger()
    self:RefreshRaceProgressData()
  end
end

function s_HR_HR_HorseRaceProcessSystem:OnNPCHorseRaceFinish(npcInstanceID)
  local npcID
  for _, entry in pairs(self.RaceProgressData) do
    if not entry.IsPlayer and entry.InstanceID == npcInstanceID then
      npcID = entry.NPCID
      break
    end
  end
  if npcID then
    local entry = self.RaceProgressData[npcID]
    if entry and not entry.IsFinished then
      entry.IsFinished = true
      entry.FinishTime = self.CurProcessTime
      entry.Process = 1.0
      _SP.Logger.Log(string.format("HorseRaceLog [Process] NPCFinish NPCID=%d InstanceID=%d FinishTime=%.3f", npcID, npcInstanceID, self.CurProcessTime))
    else
      _SP.Logger.LogWarn(string.format("HorseRaceLog [Process] NPCFinish duplicated NPCID=%d InstanceID=%d AlreadyFinished=%s", npcID, npcInstanceID, tostring(nil ~= entry and entry.IsFinished)))
    end
  else
    _SP.Logger.LogWarn(string.format("HorseRaceLog [Process] OnNPCHorseRaceFinish cant resolve NPCID for InstanceID=%d", npcInstanceID))
  end
  if _SP.NetWork:IsNetMode() then
    local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
    if HorseRaceGameplaySystem then
      HorseRaceGameplaySystem:SubmitConfirmPak({
        MsgType = _SP.MsgInfo.MsgType.CS_REQ_REPORT_NPC_FINISH,
        ReqBody = {
          track_id = HorseRaceGameplaySystem.RaceTrackID,
          finish_time = math.floor(self.CurProcessTime * 1000),
          npc_id = npcInstanceID
        },
        bReliable = false,
        NPCInstanceID = npcInstanceID
      })
    else
      _SP.Logger.LogError(string.format("HorseRaceLog [Process] NPCFinish HorseRaceGameplaySystem not found NPCID=%d InstanceID=%d, report dropped", npcID or 0, npcInstanceID))
    end
  end
end

function s_HR_HR_HorseRaceProcessSystem:OnHorseRaceNPCResultSumitRsp(msg)
  if not msg then
    _SP.Logger.LogError("HorseRaceLog [Network] OnHorseRaceNPCResultSumitRsp msg is nil")
    return
  end
  _SP.Logger.Log(string.format("HorseRaceLog [Network] OnHorseRaceNPCResultSumitRsp result=%s track_id=%s npc_id=%s", tostring(msg.result), tostring(msg.track_id), tostring(msg.npc_id)))
  local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    HorseRaceGameplaySystem:ConfirmNPCPendingPak(msg.npc_id)
  end
end

function s_HR_HR_HorseRaceProcessSystem:RefreshRaceProgressData()
  local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if not HorseRaceGameplaySystem then
    _SP.Logger.LogError("HorseRaceLog [Process] RefreshRaceProgressData HorseRaceGameplaySystem not found")
    return
  end
  local playerEntry = self.RaceProgressData[0]
  if playerEntry then
    if not playerEntry.IsFinished then
      playerEntry.Process = self.CurPlayerRacePathProcess
    end
    playerEntry.Distance = 0
  end
  for _, entry in pairs(self.RaceProgressData) do
    if not entry.IsPlayer and entry.InstanceID and 0 ~= entry.InstanceID then
      local Process, Distance = self.HorseRaceGamePlaySystem_UE:GetNPCTotalProcess(entry.InstanceID)
      entry.Process = Process
      entry.Distance = Distance
    end
  end
end

function s_HR_HR_HorseRaceProcessSystem:GetRaceProgressData()
  return self.RaceProgressData
end

function s_HR_HR_HorseRaceProcessSystem:CheckScenarioTrigger()
  if not self.FScenarioPlayTime or 0 == #self.FScenarioPlayTime then
    return
  end
  for i = #self.FScenarioPlayTime, 1, -1 do
    if self.CurPlayerRacePathProcess >= self.FScenarioPlayTime[i] then
      local ScenarioID = self.FScenarioPlayList[i]
      local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
      if ScenarioSubModule then
        local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
        if ScenarioSystem then
          local PlayerParams = ScenarioSystem:GetPlayerParams()
          PlayerParams.PlayReason = "HorseRaceProcessFScenario"
          PlayerParams.ScenarioInstanceIDs = {ScenarioID}
          ScenarioSystem:ControllerPlay(PlayerParams)
          _SP.Logger.Log(string.format("HorseRaceLog [Process] ScenarioTrigger ScenarioID=%d Process=%.2f", ScenarioID, self.CurPlayerRacePathProcess))
        else
          _SP.Logger.LogError(string.format("HorseRaceLog [Process] CheckScenarioTrigger ScenarioSystem not found ScenarioID=%d", ScenarioID))
        end
      else
        _SP.Logger.LogError(string.format("HorseRaceLog [Process] CheckScenarioTrigger ScenarioModule not found ScenarioID=%d", ScenarioID))
      end
      table.remove(self.FScenarioPlayTime, i)
      table.remove(self.FScenarioPlayList, i)
    end
  end
end

function s_HR_HR_HorseRaceProcessSystem:OnUnInitialize()
  self.HorseRaceGamePlaySystem_UE = nil
  self.GlobalTimeModule = nil
  if self.HRGameplayStateChangeHandle then
    local HRSubModule = self.GetSubModule(self)
    HRSubModule:UnRegisterHorseRaceGameplayStateChange(self.HRGameplayStateChangeHandle)
  end
  self.HRGameplayStateChangeHandle = nil
  if self.OnNPCFinishHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCFinishHandle)
    self.OnNPCFinishHandle = nil
  end
  self.RaceProgressData = {}
  self.HorseRacingConfig = nil
  if self.ReqSubmitNPCResultHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReqSubmitNPCResultHandle)
    self.ReqSubmitNPCResultHandle = nil
  end
end

return s_HR_HR_HorseRaceProcessSystem
