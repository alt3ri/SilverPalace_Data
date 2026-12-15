local s_CSM_GR_GachaScenarioCeremonySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WAITING_LIST_KEY = "GachaScenarioCeremony_FirstScenario"

function s_CSM_GR_GachaScenarioCeremonySystem:OnConstruct()
  self.SessionToken = 0
  self.ScenarioIDs = {}
  self.CurrentIndex = 0
  self.CurrentScenarioID = nil
  self.QueuePlayingSessionToken = nil
  self.PreloadingScenarioID = nil
  self.LoadedScenarioID = nil
  self.WaitingListHandle = nil
  self.AssetPreparedDelegateHandle = nil
  self.ScenarioPlayOverDelegateHandle = nil
  self.CoreTickHandle = nil
  self.bStarted = false
  self.bCompleted = false
  self.bLoadFailed = false
  self.bStartingQueue = false
  self.bFirstScenarioStarted = false
  self.OnFirstScenarioStartedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._FirstScenarioStartID = nil
  self._FirstScenarioStartNodeID = nil
  self._FirstScenarioStartDelegateHandle = nil
  self.LoadTimeoutTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.SkipButtonTimer = _SP.DeclarationUtil:LuaTimerEvent()
end

function s_CSM_GR_GachaScenarioCeremonySystem:OnInitialize()
  self.ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  self.ScenarioSystem = self.ScenarioModule and self.ScenarioModule:GetSubModuleSystem("ScenarioSys") or nil
  self.GachaModule = self.ParentSubModule:GetOtherSubModule("Gacha")
end

function s_CSM_GR_GachaScenarioCeremonySystem:OnUnInitialize()
  self:ClearCeremony()
  if self.OnFirstScenarioStartedDelegate then
    self.OnFirstScenarioStartedDelegate:RemoveAll()
    self.OnFirstScenarioStartedDelegate = nil
  end
  if self.LoadTimeoutTimer then
    self.LoadTimeoutTimer:UnBind()
    self.LoadTimeoutTimer = nil
  end
  if self.SkipButtonTimer then
    self.SkipButtonTimer:UnBind()
    self.SkipButtonTimer = nil
  end
  self.ScenarioSystem = nil
  self.ScenarioModule = nil
  self.GachaModule = nil
end

function s_CSM_GR_GachaScenarioCeremonySystem:BuildScenarioIDs(CeremonyContext)
  if not CeremonyContext then
    return nil
  end
  local Config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
  if not Config then
    _SP.Logger.LogCfgError("C_GachaConstConfig", nil, nil, "[Gacha][Scenario] BuildScenarioIDs C_GachaConstConfig is nil")
    return nil
  end
  local StartID = tonumber(Config.CeremonyScenarioStart)
  local MiddleID
  if CeremonyContext.IsSingle then
    MiddleID = CeremonyContext.HasSSR and tonumber(Config.CeremonyScenarioSingle5Star) or tonumber(Config.CeremonyScenarioSingleNormal)
  else
    MiddleID = CeremonyContext.HasSSR and tonumber(Config.CeremonyScenarioMulti5Star) or tonumber(Config.CeremonyScenarioMultiNormal)
  end
  local EItemLevelType = self.ParentSubModule.SubModuleConfig.EItemLevelType
  local EndID
  if CeremonyContext.HighestRare == EItemLevelType.R then
    EndID = tonumber(Config.CeremonyScenarioEnd3Star)
  elseif CeremonyContext.HighestRare == EItemLevelType.SR then
    EndID = tonumber(Config.CeremonyScenarioEnd4Star)
  elseif CeremonyContext.HighestRare == EItemLevelType.SSR then
    EndID = tonumber(Config.CeremonyScenarioEnd5Star)
  end
  if not (StartID and not (StartID <= 0) and MiddleID and not (MiddleID <= 0) and EndID) or EndID <= 0 then
    _SP.Logger.LogError("[Gacha][Scenario] BuildScenarioIDs invalid IDs Start=%s Middle=%s End=%s", tostring(StartID), tostring(MiddleID), tostring(EndID))
    return nil
  end
  return {
    StartID,
    MiddleID,
    EndID
  }
end

function s_CSM_GR_GachaScenarioCeremonySystem:LoadCeremony(CeremonyContext, WaitingList)
  self:ClearCeremony()
  self.SessionToken = self.SessionToken + 1
  self.CeremonyContext = CeremonyContext
  self.ScenarioIDs = self:BuildScenarioIDs(CeremonyContext)
  self.bCompleted = false
  self.bLoadFailed = false
  _SP.Logger.LogFormat("[Gacha][Scenario] Load token=%d ScenarioIDs=%s", self.SessionToken, self.ScenarioIDs and table.concat(self.ScenarioIDs, ",") or "nil")
  if not self.ScenarioSystem or not self.ScenarioIDs then
    self:_HandleLoadError("Load", self.ScenarioIDs and self.ScenarioIDs[1] or nil)
    return
  end
  for _, ScenarioID in ipairs(self.ScenarioIDs) do
    if self.ScenarioSystem:GetScenarioType(ScenarioID) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
      _SP.Logger.LogError("[Gacha][Scenario] LoadCeremony ScenarioID=%s is not A type", tostring(ScenarioID))
      self:_HandleLoadError("Load", ScenarioID)
      return
    end
  end
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(WAITING_LIST_KEY)
  end
  self:_RegisterAssetPreparedDelegate(self.SessionToken)
  self:_RegisterScenarioPlayOverDelegate(self.SessionToken)
  self:_PrepareScenario(1, "Load")
end

function s_CSM_GR_GachaScenarioCeremonySystem:StartCeremony(CeremonyContext)
  self.CeremonyContext = CeremonyContext or self.CeremonyContext
  self.bStarted = true
  if self.bLoadFailed then
    self:_FinishCeremony(false)
    return
  end
  if not self.ScenarioIDs or 3 ~= #self.ScenarioIDs or self.LoadedScenarioID ~= self.ScenarioIDs[1] then
    self:_HandleLoadError("Active", self.ScenarioIDs and self.ScenarioIDs[1] or nil)
    return
  end
  _SP.Logger.LogFormat("[Gacha][Scenario] Start token=%d ScenarioIDs=%s", self.SessionToken, table.concat(self.ScenarioIDs, ","))
  self.CurrentIndex = 1
  local SessionToken = self.SessionToken
  if not self:_RegisterFirstScenarioStartedDelegate(SessionToken) then
    self:_HandleLoadError("FirstScenarioStart", self.ScenarioIDs[1])
    return
  end
  local bStarted = self:_PlayScenarioQueue()
  if bStarted and SessionToken == self.SessionToken and not self.bCompleted then
    self.ViewModel:OpenWidget("UMG_GachaUI_CeremonyResultShow")
  end
  if SessionToken == self.SessionToken and not self.bCompleted then
    self:_StartSkipButtonTimer()
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:SkipCeremony()
  if self.bCompleted then
    return
  end
  _SP.Logger.LogFormat("[Gacha][Scenario] Skip requested token=%d index=%d ScenarioID=%s", self.SessionToken, self.CurrentIndex, tostring(self.CurrentScenarioID))
  self:_FinishCeremony(true, true)
end

function s_CSM_GR_GachaScenarioCeremonySystem:ClearCeremony()
  if self.bStarted or self.WaitingListHandle or self.QueuePlayingSessionToken then
    _SP.Logger.LogFormat("[Gacha][Scenario] Clear token=%d started=%s completed=%s index=%d ScenarioID=%s", self.SessionToken, tostring(self.bStarted), tostring(self.bCompleted), self.CurrentIndex, tostring(self.CurrentScenarioID))
  end
  self.SessionToken = self.SessionToken + 1
  self:_UnregisterFirstScenarioStartedDelegate()
  self:_UnregisterAssetPreparedDelegate()
  self:_UnregisterScenarioPlayOverDelegate()
  self:_ResetTimer(self.LoadTimeoutTimer)
  self:_ResetTimer(self.SkipButtonTimer)
  self:_FinishWaitingList()
  self:_StopAndUnloadScenarios()
  self:_UnregisterCoreTick()
  self.CeremonyContext = nil
  self.ScenarioIDs = {}
  self.CurrentIndex = 0
  self.CurrentScenarioID = nil
  self.QueuePlayingSessionToken = nil
  self.PreloadingScenarioID = nil
  self.LoadedScenarioID = nil
  self.bStarted = false
  self.bCompleted = false
  self.bLoadFailed = false
  self.bStartingQueue = false
  self.bFirstScenarioStarted = false
end

function s_CSM_GR_GachaScenarioCeremonySystem:HasFirstScenarioStarted()
  return self.bFirstScenarioStarted
end

function s_CSM_GR_GachaScenarioCeremonySystem:_RegisterFirstScenarioStartedDelegate(SessionToken)
  self:_UnregisterFirstScenarioStartedDelegate()
  local FirstScenarioID = self.ScenarioIDs[1]
  local Player = self.ScenarioSystem and self.ScenarioSystem.Players and self.ScenarioSystem.Players[FirstScenarioID] or nil
  local StartNodeID = Player and Player:GetStartNode() or nil
  if not StartNodeID then
    _SP.Logger.LogError("[Gacha][Scenario] First start node missing ScenarioID=%s token=%d", tostring(FirstScenarioID), SessionToken)
    return false
  end
  self._FirstScenarioStartID = FirstScenarioID
  self._FirstScenarioStartNodeID = StartNodeID
  self._FirstScenarioStartDelegateHandle = self.ScenarioSystem:RegisterOnPlayNode(self, self._OnFirstScenarioStarted, FirstScenarioID, StartNodeID, true, SessionToken)
  return self._FirstScenarioStartDelegateHandle ~= nil
end

function s_CSM_GR_GachaScenarioCeremonySystem:_UnregisterFirstScenarioStartedDelegate()
  if self._FirstScenarioStartDelegateHandle and self.ScenarioSystem then
    self.ScenarioSystem:UnRegisterOnPlayNode(self._FirstScenarioStartID, self._FirstScenarioStartNodeID, self._FirstScenarioStartDelegateHandle)
  end
  self._FirstScenarioStartDelegateHandle = nil
  self._FirstScenarioStartID = nil
  self._FirstScenarioStartNodeID = nil
end

function s_CSM_GR_GachaScenarioCeremonySystem:_OnFirstScenarioStarted(SessionToken)
  if SessionToken ~= self.SessionToken or self.bCompleted or self.bFirstScenarioStarted then
    return
  end
  self._FirstScenarioStartDelegateHandle = nil
  self._FirstScenarioStartID = nil
  self._FirstScenarioStartNodeID = nil
  self.bFirstScenarioStarted = true
  _SP.Logger.LogFormat("[Gacha][Scenario] First scenario started token=%d", SessionToken)
  self.OnFirstScenarioStartedDelegate:Broadcast(SessionToken)
end

function s_CSM_GR_GachaScenarioCeremonySystem:_RegisterAssetPreparedDelegate(SessionToken)
  self:_UnregisterAssetPreparedDelegate()
  self.AssetPreparedDelegateHandle = self.ScenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self._OnScenarioAssetsPrepared, SessionToken)
end

function s_CSM_GR_GachaScenarioCeremonySystem:_UnregisterAssetPreparedDelegate()
  if self.AssetPreparedDelegateHandle and self.ScenarioSystem then
    self.ScenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.AssetPreparedDelegateHandle)
  end
  self.AssetPreparedDelegateHandle = nil
end

function s_CSM_GR_GachaScenarioCeremonySystem:_RegisterScenarioPlayOverDelegate(SessionToken)
  self:_UnregisterScenarioPlayOverDelegate()
  self.ScenarioPlayOverDelegateHandle = self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Register(self, self._OnScenarioPlayOver, SessionToken)
end

function s_CSM_GR_GachaScenarioCeremonySystem:_UnregisterScenarioPlayOverDelegate()
  if self.ScenarioPlayOverDelegateHandle and self.ScenarioSystem then
    self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.ScenarioPlayOverDelegateHandle)
  end
  self.ScenarioPlayOverDelegateHandle = nil
end

function s_CSM_GR_GachaScenarioCeremonySystem:_PrepareScenario(Index, Stage)
  local ScenarioID = self.ScenarioIDs and self.ScenarioIDs[Index]
  if not ScenarioID or not self.ScenarioSystem then
    self:_HandleLoadError(Stage, ScenarioID)
    return
  end
  local ScenarioType = self.ScenarioSystem:GetScenarioType(ScenarioID)
  if ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
    _SP.Logger.LogError("[Gacha][Scenario] Prepare failed: ScenarioID=%s is not A type", tostring(ScenarioID))
    self:_HandleLoadError(Stage, ScenarioID)
    return
  end
  self.PreloadingScenarioID = ScenarioID
  self.LoadedScenarioID = nil
  local PlayerParams = self.ScenarioSystem.GetPlayerParams()
  PlayerParams.ScenarioInstanceID = ScenarioID
  PlayerParams.IsAutoPlay = false
  PlayerParams.bPrepareCPPAssets = true
  self:_StartLoadTimeout(self.SessionToken, ScenarioID, Stage)
  self.ScenarioSystem:PrepareAssets(PlayerParams)
  _SP.Logger.LogFormat("[Gacha][Scenario] Prepare Stage=%s index=%d ScenarioID=%d token=%d", tostring(Stage), Index, ScenarioID, self.SessionToken)
end

function s_CSM_GR_GachaScenarioCeremonySystem:_OnScenarioAssetsPrepared(ScenarioID, SessionToken)
  if SessionToken ~= self.SessionToken or self.bCompleted or ScenarioID ~= self.PreloadingScenarioID then
    return
  end
  self:_ResetTimer(self.LoadTimeoutTimer)
  self.PreloadingScenarioID = nil
  self.LoadedScenarioID = ScenarioID
  _SP.Logger.LogFormat("[Gacha][Scenario] Prepared ScenarioID=%d token=%d index=%d", ScenarioID, SessionToken, self.CurrentIndex)
  if 0 == self.CurrentIndex then
    self:_FinishWaitingList()
  elseif ScenarioID == self.ScenarioIDs[2] and 2 == self.CurrentIndex then
    self:_TrackScenarioInternalPrepare(3)
  else
    self:_TryStopCoreTick()
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_TrackScenarioInternalPrepare(Index)
  local ScenarioID = self.ScenarioIDs and self.ScenarioIDs[Index]
  if not ScenarioID then
    return
  end
  self.PreloadingScenarioID = ScenarioID
  self.LoadedScenarioID = nil
  self:_StartLoadTimeout(self.SessionToken, ScenarioID, "Playing")
  _SP.Logger.LogFormat("[Gacha][Scenario] Track internal prepare index=%d ScenarioID=%d token=%d", Index, ScenarioID, self.SessionToken)
end

function s_CSM_GR_GachaScenarioCeremonySystem:_PlayScenarioQueue()
  if self.bCompleted then
    return false
  end
  local FirstScenarioID = self.ScenarioIDs[1]
  if self.LoadedScenarioID ~= FirstScenarioID then
    self:_HandleLoadError("Play", FirstScenarioID)
    return false
  end
  self.CurrentScenarioID = FirstScenarioID
  self.QueuePlayingSessionToken = self.SessionToken
  self.LoadedScenarioID = nil
  self:_TrackScenarioInternalPrepare(2)
  local PlayerParams = self.ScenarioSystem.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    self.ScenarioIDs[1],
    self.ScenarioIDs[2],
    self.ScenarioIDs[3]
  }
  PlayerParams.bPrepareCPPAssets = true
  PlayerParams.PlayReason = "GachaScenarioCeremony"
  PlayerParams.LuaObj = self
  PlayerParams.LuaCallBack = self._OnScenarioQueueFinished
  self.bStartingQueue = true
  local bStarted = self.ScenarioSystem:LightWeightPlay(PlayerParams)
  self.bStartingQueue = false
  if not bStarted then
    if not self.bCompleted then
      self:_HandleLoadError("LightWeightPlay", FirstScenarioID)
    end
    return false
  end
  _SP.Logger.LogFormat("[Gacha][Scenario] Mixed queue started ScenarioIDs=%s token=%d", table.concat(self.ScenarioIDs, ","), self.SessionToken)
  return true
end

function s_CSM_GR_GachaScenarioCeremonySystem:_OnScenarioPlayOver(ScenarioID, SessionToken)
  if SessionToken ~= self.SessionToken or self.bCompleted or ScenarioID ~= self.CurrentScenarioID then
    return
  end
  _SP.Logger.LogFormat("[Gacha][Scenario] Segment finished index=%d ScenarioID=%d token=%d", self.CurrentIndex, ScenarioID, SessionToken)
  if self.LoadedScenarioID == ScenarioID then
    self.LoadedScenarioID = nil
  end
  if self.CurrentIndex >= #self.ScenarioIDs then
    self.CurrentScenarioID = nil
    return
  end
  self.CurrentIndex = self.CurrentIndex + 1
  self.CurrentScenarioID = self.ScenarioIDs[self.CurrentIndex]
  if 2 == self.CurrentIndex and self.LoadedScenarioID == self.CurrentScenarioID then
    self:_TrackScenarioInternalPrepare(3)
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_OnScenarioQueueFinished()
  if self.bStartingQueue then
    return
  end
  local SessionToken = self.QueuePlayingSessionToken
  if SessionToken ~= self.SessionToken or self.bCompleted then
    return
  end
  self.QueuePlayingSessionToken = nil
  self.CurrentScenarioID = nil
  _SP.Logger.LogFormat("[Gacha][Scenario] Mixed queue finished token=%d", SessionToken)
  self:_FinishCeremony(false)
end

function s_CSM_GR_GachaScenarioCeremonySystem:_StartLoadTimeout(SessionToken, ScenarioID, Stage)
  self.LoadTimeoutTimer:Reset()
  self.LoadTimeoutTimer:UnBind()
  self.LoadTimeoutTimer:Bind(self, self._OnLoadTimeout, SessionToken, ScenarioID, Stage)
  local Timeout = self.ParentSubModule.SubModuleConfig.ScenarioCeremonyLoadTimeout
  self.LoadTimeoutTimer:Start(false, Timeout)
  _SP.Logger.LogFormat("[Gacha][Scenario] Load timeout started Stage=%s ScenarioID=%d timeout=%s token=%d", tostring(Stage), ScenarioID, tostring(Timeout), SessionToken)
  self:_EnsureCoreTick()
end

function s_CSM_GR_GachaScenarioCeremonySystem:_OnLoadTimeout(SessionToken, ScenarioID, Stage)
  if SessionToken ~= self.SessionToken or self.bCompleted or ScenarioID ~= self.PreloadingScenarioID then
    return
  end
  _SP.Logger.LogError("[Gacha][Scenario] Load timeout Stage=%s ScenarioID=%d token=%d", tostring(Stage), ScenarioID, SessionToken)
  self:_HandleLoadError(Stage .. "Timeout", ScenarioID)
end

function s_CSM_GR_GachaScenarioCeremonySystem:_StartSkipButtonTimer()
  local IsFirstGacha = self.CeremonyContext.IsSingle and self.GachaModule and self.GachaModule:IsFirstGacha()
  local IsFirstMultiGacha = not self.CeremonyContext.IsSingle and self.GachaModule and self.GachaModule:IsFirstMultiGacha()
  if IsFirstGacha or IsFirstMultiGacha then
    return
  end
  self.SkipButtonTimer:Reset()
  self.SkipButtonTimer:UnBind()
  self.SkipButtonTimer:Bind(self, self._OnSkipButtonTimer)
  local Config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
  self.SkipButtonTimer:Start(false, tonumber(Config and Config.BtnDisplayTime) or 0)
  self:_EnsureCoreTick()
end

function s_CSM_GR_GachaScenarioCeremonySystem:_OnSkipButtonTimer()
  local GachaResultSystem = self.ParentSubModule:GetGachaResultSystem()
  if GachaResultSystem and not self.bCompleted then
    _SP.Logger.LogFormat("[Gacha][Scenario] Show skip button token=%d index=%d ScenarioID=%s", self.SessionToken, self.CurrentIndex, tostring(self.CurrentScenarioID))
    GachaResultSystem:ShowSpecialTopSkipUI()
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_HandleLoadError(Stage, ScenarioID)
  _SP.Logger.LogError("[Gacha][Scenario] Failed Stage=%s ScenarioID=%s token=%d started=%s", tostring(Stage), tostring(ScenarioID), self.SessionToken, tostring(self.bStarted))
  self.bLoadFailed = true
  self:_ResetTimer(self.LoadTimeoutTimer)
  self:_FinishWaitingList()
  self:_UnregisterAssetPreparedDelegate()
  if self.bStarted then
    self:_FinishCeremony(false, true)
  else
    self:_UnregisterScenarioPlayOverDelegate()
    self:_StopAndUnloadScenarios()
    self:_TryStopCoreTick()
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_FinishCeremony(bSkip, bStopScenarios)
  if self.bCompleted then
    return
  end
  _SP.Logger.LogFormat("[Gacha][Scenario] Finish skip=%s stopScenarios=%s index=%d ScenarioID=%s token=%d", tostring(bSkip), tostring(bStopScenarios), self.CurrentIndex, tostring(self.CurrentScenarioID), self.SessionToken)
  self.bCompleted = true
  self:_UnregisterFirstScenarioStartedDelegate()
  if bStopScenarios then
    self:_StopAndUnloadScenarios()
  end
  self:_ResetTimer(self.LoadTimeoutTimer)
  self:_ResetTimer(self.SkipButtonTimer)
  self:_FinishWaitingList()
  self:_UnregisterAssetPreparedDelegate()
  self:_UnregisterScenarioPlayOverDelegate()
  self:_TryStopCoreTick()
  local GachaResultSystem = self.ParentSubModule:GetGachaResultSystem()
  if GachaResultSystem then
    GachaResultSystem:OnCeremonyFinished(true == bSkip)
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_StopAndUnloadScenarios()
  if not self.ScenarioSystem then
    return
  end
  if self.QueuePlayingSessionToken then
    _SP.Logger.LogFormat("[Gacha][Scenario] Stop mixed queue ScenarioIDs=%s token=%d", table.concat(self.ScenarioIDs, ","), self.SessionToken)
    self.QueuePlayingSessionToken = nil
    self.ScenarioSystem:StopPlayers(self.ScenarioIDs)
  else
    if self.CurrentScenarioID then
      _SP.Logger.LogFormat("[Gacha][Scenario] Stop player ScenarioID=%d token=%d", self.CurrentScenarioID, self.SessionToken)
      self.ScenarioSystem:StopPlayers({
        self.CurrentScenarioID
      })
    end
    if self.PreloadingScenarioID and self.PreloadingScenarioID ~= self.CurrentScenarioID then
      _SP.Logger.LogFormat("[Gacha][Scenario] Unload preparing ScenarioID=%d token=%d", self.PreloadingScenarioID, self.SessionToken)
      self.ScenarioSystem:TryUnloadAssets(self.PreloadingScenarioID)
    end
    if self.LoadedScenarioID and self.LoadedScenarioID ~= self.CurrentScenarioID then
      _SP.Logger.LogFormat("[Gacha][Scenario] Unload prepared ScenarioID=%d token=%d", self.LoadedScenarioID, self.SessionToken)
      self.ScenarioSystem:TryUnloadAssets(self.LoadedScenarioID)
    end
  end
  self.CurrentScenarioID = nil
  self.QueuePlayingSessionToken = nil
  self.PreloadingScenarioID = nil
  self.LoadedScenarioID = nil
end

function s_CSM_GR_GachaScenarioCeremonySystem:_FinishWaitingList()
  if self.WaitingListHandle then
    _SP.Logger.LogFormat("[Gacha][Scenario] Load waiting finished token=%d", self.SessionToken)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_ResetTimer(Timer)
  if Timer then
    Timer:Reset()
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_EnsureCoreTick()
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_TryStopCoreTick()
  local bLoadTimerRunning = self.LoadTimeoutTimer and self.LoadTimeoutTimer:IsStart()
  local bSkipTimerRunning = self.SkipButtonTimer and self.SkipButtonTimer:IsStart()
  if self.CoreTickHandle and not bLoadTimerRunning and not bSkipTimerRunning then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:_UnregisterCoreTick()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_GR_GachaScenarioCeremonySystem:OnCoreTick(DeltaTime)
  if self.LoadTimeoutTimer then
    self.LoadTimeoutTimer:TickEvent(DeltaTime)
  end
  if self.SkipButtonTimer then
    self.SkipButtonTimer:TickEvent(DeltaTime)
  end
  self:_TryStopCoreTick()
end

return s_CSM_GR_GachaScenarioCeremonySystem
