local ScenarioCppObjectCache = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Utility/ScenarioCppObjectCache")
local ScenarioPrepareManager = require("Module/CommonSubModule/SubModule_Scenario/Manager/ScenarioPrepareManager")
local ScenarioPrepareSet = require("Module/CommonSubModule/SubModule_Scenario/Manager/ScenarioPrepareSet")
local ScenarioPlayerBase = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/ScenarioPlayerBase")
local s_Common_Scenario = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_Common_Scenario.LogVerbosity = {
  Log = 1,
  Warning = 2,
  Error = 3
}
local MusicEvent = require("Global/GlobalSystem/MusicManager/MusicDefine").Event
s_Common_Scenario.SpeakerInstanceInitData = UE.FSpeakerInstanceInitData()
s_Common_Scenario.OnlyPlayingStateEnum = {Waiting = 1, Playing = 2}
s_Common_Scenario.MultiLanguageCode = {
  [_SP.MultiLanguageManager.Config.LanguageType.c_zh] = "ZH",
  [_SP.MultiLanguageManager.Config.LanguageType.c_en] = "EN",
  [_SP.MultiLanguageManager.Config.LanguageType.c_ko] = "KO",
  [_SP.MultiLanguageManager.Config.LanguageType.c_ja] = "JA"
}
s_Common_Scenario.RoleInScenarioStatus = {
  OneShotOutPrepare = 0,
  OneShotOutStartBattle = 1,
  OneShotOutPreStart = 2,
  OneShotOutStart = 3,
  OneShotOutEnd = 4,
  ScenarioStart = 5,
  ScenarioEnd = 6
}
local bEnableMemoryStat = true
s_Common_Scenario.ScenarioInstanceTableList = {
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable,
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D,
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_E1,
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_F
}
s_Common_Scenario.TmpTables = {}

function s_Common_Scenario.GetTmpTable(TableName)
  local Temp = s_Common_Scenario.TmpTables[TableName]
  if nil == Temp then
    Temp = {}
    s_Common_Scenario.TmpTables[TableName] = Temp
  else
    for K, _ in pairs(Temp) do
      Temp[K] = nil
    end
  end
  return Temp
end

s_Common_Scenario.PlayerParamsPool = {}

function s_Common_Scenario.GetPlayerParams()
  local PlayerParams = next(s_Common_Scenario.PlayerParamsPool)
  if not PlayerParams then
    PlayerParams = {}
  else
    s_Common_Scenario.PlayerParamsPool[PlayerParams] = nil
  end
  return PlayerParams
end

function s_Common_Scenario.RecyclePlayerParams(PlayerParams, Source)
  if not PlayerParams then
    return
  end
  local bAlreadyInPool = s_Common_Scenario.PlayerParamsPool[PlayerParams] == true
  if bAlreadyInPool then
    _SP.Logger.Log(string.format("s_Common_Scenario:RecyclePlayerParams source=%s table=%s ScenarioInstanceID=%s AlreadyInPool=%s", tostring(Source), tostring(PlayerParams), tostring(PlayerParams.ScenarioInstanceID), tostring(bAlreadyInPool)))
  end
  for K, _ in pairs(PlayerParams) do
    PlayerParams[K] = nil
  end
  s_Common_Scenario.PlayerParamsPool[PlayerParams] = true
end

function s_Common_Scenario:_ProcessCommonScenarioPlayerParams(ScenarioInstanceID, ScenarioType, PlayerParams, bSaveToCommonParams)
  local bInputDisableScenarioUI = PlayerParams.bDisableScenarioUI
  if bSaveToCommonParams then
    if PlayerParams.PlotActorTransMode then
      self.CommonScenarioPlayerParams[ScenarioInstanceID] = self.CommonScenarioPlayerParams[ScenarioInstanceID] or {}
      self.CommonScenarioPlayerParams[ScenarioInstanceID].PlotActorTransMode = PlayerParams.PlotActorTransMode
    end
    local bAllowCPlotActorReplace = PlayerParams.bAllowCPlotActorReplace == true
    if PlayerParams.PlotActorHandles or PlayerParams.PlotActorSlots then
      self.CommonScenarioPlayerParams[ScenarioInstanceID] = self.CommonScenarioPlayerParams[ScenarioInstanceID] or {}
      if ScenarioType and ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C and not bAllowCPlotActorReplace then
        self:LogDetail(string.format("s_Common_Scenario:PlayerParams %d, Skip PlotActorHandles for C", ScenarioInstanceID))
      else
        self.CommonScenarioPlayerParams[ScenarioInstanceID].PlotActorHandles = PlayerParams.PlotActorHandles
        self.CommonScenarioPlayerParams[ScenarioInstanceID].PlotActorSlots = PlayerParams.PlotActorSlots
        if ScenarioType and ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
          self:LogDetail(string.format("s_Common_Scenario:PlayerParams %d, Cache PlotActorHandles for C (bAllowCPlotActorReplace)", ScenarioInstanceID))
        end
      end
    elseif self.CommonScenarioPlayerParams[ScenarioInstanceID] ~= nil then
      self.CommonScenarioPlayerParams[ScenarioInstanceID].PlotActorHandles = nil
      self.CommonScenarioPlayerParams[ScenarioInstanceID].PlotActorSlots = nil
    end
    if PlayerParams.OverrideClapperPos or PlayerParams.OverrideClapperRot then
      self.CommonScenarioPlayerParams[ScenarioInstanceID] = self.CommonScenarioPlayerParams[ScenarioInstanceID] or {}
      self.CommonScenarioPlayerParams[ScenarioInstanceID].OverrideClapperPos = PlayerParams.OverrideClapperPos
      self.CommonScenarioPlayerParams[ScenarioInstanceID].OverrideClapperRot = PlayerParams.OverrideClapperRot
    end
    if PlayerParams.bDisableScenarioUI == true then
      self.CommonScenarioPlayerParams[ScenarioInstanceID] = self.CommonScenarioPlayerParams[ScenarioInstanceID] or {}
      self.CommonScenarioPlayerParams[ScenarioInstanceID].bDisableScenarioUI = true
    elseif self.CommonScenarioPlayerParams[ScenarioInstanceID] ~= nil then
      self.CommonScenarioPlayerParams[ScenarioInstanceID].bDisableScenarioUI = nil
    end
    if PlayerParams.FPendingStartHandler or PlayerParams.FPendingEndHandler then
      self.CommonScenarioPlayerParams[ScenarioInstanceID] = self.CommonScenarioPlayerParams[ScenarioInstanceID] or {}
      self.CommonScenarioPlayerParams[ScenarioInstanceID].FPendingStartHandler = PlayerParams.FPendingStartHandler
      self.CommonScenarioPlayerParams[ScenarioInstanceID].FPendingEndHandler = PlayerParams.FPendingEndHandler
    elseif self.CommonScenarioPlayerParams[ScenarioInstanceID] ~= nil then
      self.CommonScenarioPlayerParams[ScenarioInstanceID].FPendingStartHandler = nil
      self.CommonScenarioPlayerParams[ScenarioInstanceID].FPendingEndHandler = nil
    end
    local CommonParams = self.CommonScenarioPlayerParams[ScenarioInstanceID]
    _SP.Logger.LogWithGFrameNumber("s_Common_Scenario:_ProcessCommonScenarioPlayerParams Stage=Save ScenarioInstanceID=%s InputDisableUI=%s CachedDisableUI=%s", tostring(ScenarioInstanceID), tostring(bInputDisableScenarioUI), tostring(CommonParams and CommonParams.bDisableScenarioUI))
    return
  end
  local CommonScenarioPlayerParams = self.CommonScenarioPlayerParams[ScenarioInstanceID]
  if nil ~= CommonScenarioPlayerParams then
    PlayerParams.PlotActorTransMode = PlayerParams.PlotActorTransMode or CommonScenarioPlayerParams.PlotActorTransMode
    PlayerParams.OverrideClapperPos = PlayerParams.OverrideClapperPos or CommonScenarioPlayerParams.OverrideClapperPos
    PlayerParams.OverrideClapperRot = PlayerParams.OverrideClapperRot or CommonScenarioPlayerParams.OverrideClapperRot
    PlayerParams.PlotActorHandles = PlayerParams.PlotActorHandles or CommonScenarioPlayerParams.PlotActorHandles
    PlayerParams.PlotActorSlots = PlayerParams.PlotActorSlots or CommonScenarioPlayerParams.PlotActorSlots
    if PlayerParams.bDisableScenarioUI == nil then
      PlayerParams.bDisableScenarioUI = CommonScenarioPlayerParams.bDisableScenarioUI
    end
    PlayerParams.FPendingStartHandler = PlayerParams.FPendingStartHandler or CommonScenarioPlayerParams.FPendingStartHandler
    PlayerParams.FPendingEndHandler = PlayerParams.FPendingEndHandler or CommonScenarioPlayerParams.FPendingEndHandler
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_Scenario:_ProcessCommonScenarioPlayerParams Stage=Prepare ScenarioInstanceID=%s InputDisableUI=%s CachedDisableUI=%s FinalDisableUI=%s", tostring(ScenarioInstanceID), tostring(bInputDisableScenarioUI), tostring(CommonScenarioPlayerParams and CommonScenarioPlayerParams.bDisableScenarioUI), tostring(PlayerParams.bDisableScenarioUI))
end

function s_Common_Scenario:GetParamTable()
  local targetTab
  if not self.ParamTablePool or #self.ParamTablePool < 1 then
    targetTab = {}
  else
    local count = #self.ParamTablePool
    targetTab = self.ParamTablePool[count]
    self.ParamTablePool[count] = nil
    self.ParamMap[targetTab] = nil
  end
  return targetTab
end

function s_Common_Scenario:RecycleParamTable(param)
  if not param then
    return
  end
  if type(param) ~= "table" then
    self:LogDetail("s_Common_Scenario:RecycleParamTable,param is error.", self.LogVerbosity.Warning)
    return
  end
  if not self.ParamMap then
    self.ParamMap = {}
  end
  if self.ParamMap[param] then
    self:LogDetail("s_Common_Scenario:RecycleParamTable,recycle repeat.", self.LogVerbosity.Warning)
    return
  end
  self.ParamMap[param] = true
  if not self.ParamTablePool then
    self.ParamTablePool = {}
  end
  local key = next(param)
  while key do
    rawset(param, key, nil)
    key = next(param)
  end
  local index = #self.ParamTablePool + 1
  self.ParamTablePool[index] = param
end

function s_Common_Scenario:OnConstruct()
  print("============>s_Common_Scenario:OnConstruct")
  self.IsCTypeAutoPlay = false
  local LocalCacheManager = _SP.LocalCacheManager
  if LocalCacheManager.CurUserId ~= nil and LocalCacheManager.CurUserId ~= "" and nil ~= LocalCacheManager.SystemType.Scenario then
    self.IsCTypeAutoPlay = _SP.LocalCacheManager:GetLCUserSetting(1, LocalCacheManager.SystemType.Scenario, "CTypeAutoPlay") == "true"
  end
  self.IsCTypeAutoChoose = nil
  self.Players = {}
  self.DPlayers = {}
  self.NotDPlayers = {}
  self.PendingAddDPlayers = {}
  self.PendingAddNotDPlayers = {}
  self.DPool = {}
  self.DPoolNum = 0
  self.OnlyPlayingState = self.OnlyPlayingStateEnum.Waiting
  self.OnlyPlayingPlayer = nil
  self.OnlyPlayingPlayerF = nil
  self.BlackPreparePlayer = nil
  self.PlayQueue = nil
  self.PendingScenarioInstanceIdF = -1
  self.NextFloatingInstanceID = -1
  self.CommonScenarioPlayerParams = {}
  self.PlayScenarioCallbacks = {}
  self.PlayedCScenarioIDs = {}
  self.PlayEndWithNodeHistoryCallbacks = {}
  self.MultiCastDelegate_OnScenarioAssetsPrepared = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnScenarioPlayOver = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnScenarioListPlayOver = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnScenarioWorldStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnScenarioBlackFadeOut = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnNodeEndWaitForResume = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bLightWeightPlaying = false
  self.bLightWeightSetRoleState = false
  self.LightWeightQueue = nil
  self.LightWeightCurrentID = nil
  self.bNodeEndWait = false
  self.OnScenarioListPlayOverBindIDs = {}
  self.ScenarioGameplaySystemDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.PlayerTemplate = self:GetPlayerTemplateBase()
  self.ScenarioAssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScenarioAssetsPrepared, self, self.CPPCallBack_OnScenarioAssetsPrepared)
  self.ScenarioAssetsPrepareErrorID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScenarioAssetsPrepareError, self, self.CPPCallBack_OnScenarioAssetsPrepareError)
  self.RolePlayScenarioAlreadyID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRolePlayScenarioAlready, self, self.CPPCallBack_OnRolePlayScenarioAlready)
  local ScenarioConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "ScenarioConfigPath")
  self:GetScenarioPlayerManager():SetScenarioConfigPath(ScenarioConfigPath)
  local ScenarioResPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "ScenarioResPath")
  self:GetScenarioPlayerManager():SetScenarioResPath(ScenarioResPath)
  self:GetScenarioPlayerManager():EnableSystem()
  for _, v in pairs(s_Common_Scenario.ScenarioInstanceTableList) do
    _SP.DataManager:LoadTable(v, nil, nil)
  end
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D_Task, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_AScenarioTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_BScenarioTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_CScenarioTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_DScenarioTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_FScenarioTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_E1ScenarioTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_GScenarioTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioPOIVisibilityConfig, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioHardIconConfig, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioSpeakerNameConfig, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.P_TaskPersistentTable_QuestMain, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioDynamicUMGTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_ScenarioDynamicImageTable, nil, nil)
  self.PrepareBlackBoardFadeInTime = 0
  self.PrepareBlackBoardFadeOutTime = 0.1
  self.PrepareCheckLoopTime = 0.5
  self.bBlackBoardFullBlack = false
  self.bGameplaySystemBlack = false
  self.bInGameplaySystemControl = false
  self.bGameplaySystemActiveBlack = false
  self.bWaitPlayerExitForDeActive = false
  self.bHasNextF = false
  self.bEnableResetPhysicsOnPreClick = true
  self.bEnablebChangeContentTime = nil
  self.bEnablePrintAudioTransStatus = false
  self.TaskPersistentCreateDataRecord = nil
  self.PreparedA = nil
  self.TaskId2PrepareQueueId = {}
  self.PrepareQueue = {}
  self.QueueCounter = 0
  self.CurScenarioScaleLevel = nil
  self.CurScaleDistanceLevelConfig = nil
  self.CurScaleLevelConfig = nil
  self.ScenarioCppObjectCaches = ScenarioCppObjectCache.New()
  self.bEnableNewDPlayerManager = true
  self.ScenarioRoleStateData = {}
  self.bLogWithFrameNumber = false
end

function s_Common_Scenario:SetScenarioAutoPlayButtonAudioMuted(bMuted)
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.SetScenarioAutoPlayButtonAudioMuted then
    ScenarioUISys:SetScenarioAutoPlayButtonAudioMuted(bMuted)
  end
end

function s_Common_Scenario:IsCScenarioPlayed(ScenarioInstanceID)
  return nil ~= ScenarioInstanceID and self.PlayedCScenarioIDs[ScenarioInstanceID] == true
end

function s_Common_Scenario:MarkCScenarioPlayed(ScenarioInstanceID)
  if nil ~= ScenarioInstanceID then
    self.PlayedCScenarioIDs[ScenarioInstanceID] = true
  end
end

function s_Common_Scenario:OnInitialize()
  self.PrepareManager = ScenarioPrepareManager.New(2)
  self.PrepareManager:OnInitialize()
  self.PrepareManager:BindOnAssetNeedPrepare(self, self._OnAssetNeedPrepare)
  self.PrepareManager:BindOnAssetNeedUnload(self, self._OnAssetNeedUnload)
  self.ScenarioCppObjectCaches:OnInitialize()
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemUpdate(self, self.OnGameSystemUpdate)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
  self.MutexSwitcherHandle = nil
  self.FloatSwitcherHandle = nil
  self.ControllerFloatingHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioFloating)
  if nil ~= self.ControllerFloatingHandle then
    self.ControllerFloatingHandle:RegisterOnSystemFunctionActive(self, self.OnFloatingActive)
    self.ControllerFloatingHandle:RegisterOnSystemFunctionDeActive(self, self.OnFloatingDeActive)
    self.ControllerFloatingHandle:RegisterOnSystemFunctionUpdate(self, self.OnFloatingUpdate)
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.ScenarioEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
    InstanceSystem:RegisterDynamicSystemNameIndex(self.SystemNameIndex)
    self.DynamicInstanceStateChangeBindID = InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if TaskInfoSystem then
      self.OnTaskFailedHandle = TaskInfoSystem.MultiCastDelegate_OnTaskFailed:Register(self, self.OnTaskFailed)
      self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
      self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
    end
  end
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    self.AllCharacterDeadInBattleHandle = NPCEnterBattleSubModule:RegisterOnAllCharacterDeadInBattle(self, self.OnAllRolesDieBegin)
  end
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.Slomo = 1.0
  self.GlobalTimeModule = self.ParentSubModule.MainModule:GetSubModule("GlobalTime")
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnectingEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.NetReconnectAckEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReconnectAck)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.TaskStreamingScenarioConfig = {}
  self.TaskStreamingScenarioIDs = {}
  self.DynamicStreamingScenarioIDs = {}
  self.bTickEnabled = true
  self.bClearing = false
  if self.bEnableNewDPlayerManager then
    self.DPlayerManager = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerManager/DScenarioPlayerManagerNew").New(self.ParentSubModule)
  end
  self.OnlyFPlayerManager = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerManager/OnlyFScenarioPlayerManager").New(self.ParentSubModule)
  self.OnlyPlayerManager = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerManager/OnlyScenarioPlayerManager").New(self.ParentSubModule)
  self.DynamicUIManager = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerComponent/ScenarioPlayerDynamicUIManager").New(self.ParentSubModule)
  self.PostProcessManager = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerComponent/ScenarioPostProcessManager").New(self.ParentSubModule)
  self.DPlayerManager:OnInitialize()
  self.OnlyFPlayerManager:OnInitialize()
  self.OnlyPlayerManager:OnInitialize()
  self.DynamicUIManager:OnInitialize()
  self.PostProcessManager:OnInitialize()
  self:ParseTaskStreamingScenarioConfig()
  self.PlatformScaleLevels = {}
  self.CurrentPOIVisibility = {}
  self.DefaultPOIVisibilityConfig = {}
  self:ParsePOIVisibilityConfig()
  self:SwitchScenarioScaleLevel(_SP.DynamicScaleSystem:GetCurrentScaleLevel())
  self:GMAddDebugPanel()
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.DTypeScenarioEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, self, self.OnDTypeScenarioStateChanged)
  end
end

function s_Common_Scenario:_OnAssetNeedPrepare(Params, PrepareType)
  if nil == Params then
    self:LogDetail("s_Common_Scenario:OnAssetNeedPrepare: AssetParams is nil", self.LogVerbosity.Warning)
    return
  end
  if nil == Params.ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:OnAssetNeedPrepare: ScenarioInstanceID is nil", self.LogVerbosity.Warning)
    return
  end
  if nil == PrepareType then
    self:LogDetail("s_Common_Scenario:OnAssetNeedPrepare: PrepareType is nil", self.LogVerbosity.Warning)
    return
  end
  if PrepareType == ScenarioPrepareSet.PrepareType.None then
    return
  end
  self:_InternalPrepareAssets(Params, false, nil, Params.bPrepareCPPAssets)
end

function s_Common_Scenario:_OnAssetNeedUnload(ScenarioInstanceID)
  if nil == ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:OnAssetNeedUnload: AssetParams is nil", self.LogVerbosity.Warning)
    return
  end
  self:LogDetail(string.format("s_Common_Scenario:OnAssetNeedUnload: ScenarioInstanceID: %d", ScenarioInstanceID))
  self:UnloadAssets(ScenarioInstanceID)
end

function s_Common_Scenario:ControllerPlay(ControllerPlayParams)
  if self.bLightWeightPlaying then
    self:LogDetail(string.format("s_Common_Scenario:ControllerPlay: rejected, raw play in progress. ScenarioInstanceIDs: %s", ControllerPlayParams.ScenarioInstanceIDs and table.concat(ControllerPlayParams.ScenarioInstanceIDs, ",") or "nil"), self.LogVerbosity.Warning, true)
    if ControllerPlayParams.LuaCallBack then
      ControllerPlayParams.LuaCallBack(ControllerPlayParams.LuaObj)
    end
    s_Common_Scenario.RecyclePlayerParams(ControllerPlayParams, "ControllerPlay:RejectedLightWeight")
    return nil
  end
  if not ControllerPlayParams or "table" ~= type(ControllerPlayParams.ScenarioInstanceIDs) then
    self:LogDetail(string.format("s_Common_Scenario:ControllerPlay: ControllerPlayParams has no ScenarioInstanceIDs, PlayReason: %s", ControllerPlayParams.PlayReason), self.LogVerbosity.Warning)
    return
  end
  if 0 == #ControllerPlayParams.ScenarioInstanceIDs then
    self:LogDetail(string.format("s_Common_Scenario:ControllerPlay: ControllerPlayParams ScenarioInstanceIDs has no Key, PlayReason: %s", ControllerPlayParams.PlayReason), self.LogVerbosity.Warning)
    return
  end
  local ScenarioInstanceID = ControllerPlayParams.ScenarioInstanceIDs[1]
  _SP.Logger.LogWithGFrameNumber("s_Common_Scenario:ControllerPlay ScenarioInstanceIDs=%s PlayReason=%s bDisableScenarioUI=%s", table.concat(ControllerPlayParams.ScenarioInstanceIDs, ","), tostring(ControllerPlayParams.PlayReason), tostring(ControllerPlayParams.bDisableScenarioUI))
  local SwitcherHandle, bFloatingGroup
  if 1 == #ControllerPlayParams.ScenarioInstanceIDs then
    local ScenarioType = self:GetScenarioType(ScenarioInstanceID)
    if nil == ScenarioType then
      self:LogDetail(string.format("s_Common_Scenario:ControllerPlay: Try to Play Not Exist Scenario: %d", ScenarioInstanceID), self.LogVerbosity.Warning, true)
      return nil
    elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
      if ControllerPlayParams.LuaCallBack then
        self.PlayScenarioCallbacks[ScenarioInstanceID] = self.PlayScenarioCallbacks[ScenarioInstanceID] or {}
        self.PlayScenarioCallbacks[ScenarioInstanceID].End = self.PlayScenarioCallbacks[ScenarioInstanceID].End or {}
        table.insert(self.PlayScenarioCallbacks[ScenarioInstanceID].End, {
          LuaObj = ControllerPlayParams.LuaObj,
          LuaCallBack = ControllerPlayParams.LuaCallBack
        })
      end
      SwitcherHandle = _SP.SystemFunctionController:SwitchFloatingGroup("ScenarioFloating", ControllerPlayParams.PlayReason or "Default", {
        ScenarioInstanceID = ScenarioInstanceID,
        ResumeNodeID = ControllerPlayParams.ResumeNodeID,
        FPendingStartHandler = ControllerPlayParams.FPendingStartHandler,
        FPendingEndHandler = ControllerPlayParams.FPendingEndHandler
      }, false)
      bFloatingGroup = true
    elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      self:LogDetail(string.format("s_Common_Scenario:ControllerPlay: Try to Play Type D Scenario: %d", ScenarioInstanceID), self.LogVerbosity.Warning, true)
      if ControllerPlayParams.LuaCallBack then
        ControllerPlayParams.LuaCallBack(ControllerPlayParams.LuaObj)
      end
      s_Common_Scenario.RecyclePlayerParams(ControllerPlayParams, "ControllerPlay:TypeD")
      return nil
    end
    self:_ProcessCommonScenarioPlayerParams(ScenarioInstanceID, ScenarioType, ControllerPlayParams, true)
  end
  if not bFloatingGroup then
    if self.bGMBlockControllerPlayNonFScenario then
      s_Common_Scenario.RecyclePlayerParams(ControllerPlayParams, "ControllerPlay:Blocked")
      self:LogDetail("s_Common_Scenario:ControllerPlay: Block ControllerPlay Non F Scenario", self.LogVerbosity.Log)
      return
    end
    local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
    if GameplaySystemDispatcher then
      GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex, {
        ScenarioInstanceIDs = ControllerPlayParams.ScenarioInstanceIDs,
        LuaObj = ControllerPlayParams.LuaObj,
        LuaCallBack = ControllerPlayParams.LuaCallBack
      })
      local StartInCurrentFrame = false
      if ScenarioInstanceID then
        local Player = self.Players[ScenarioInstanceID]
        if Player then
          StartInCurrentFrame = Player.bEnterImmediately
          Player.IsPendingAutoPlay = true
        end
      end
      GameplaySystemDispatcher:Start(StartInCurrentFrame)
    else
      self:LogDetail("s_Common_Scenario:ControllerPlay: Can't Find GameplaySystemDispatcher SubModule", self.LogVerbosity.Warning, true)
    end
  end
  s_Common_Scenario.RecyclePlayerParams(ControllerPlayParams, "ControllerPlay:Accepted")
  return SwitcherHandle
end

function s_Common_Scenario:LightWeightPlay(LightWeightPlayParams)
  if self.bInGameplaySystemControl and not self:_IsAllFScenario(LightWeightPlayParams and LightWeightPlayParams.ScenarioInstanceIDs) then
    self:LogDetail("s_Common_Scenario:LightWeightPlay: rejected, bInGameplaySystemControl", self.LogVerbosity.Warning, true)
    if LightWeightPlayParams and LightWeightPlayParams.LuaCallBack then
      LightWeightPlayParams.LuaCallBack(LightWeightPlayParams.LuaObj)
    end
    s_Common_Scenario.RecyclePlayerParams(LightWeightPlayParams, "LightWeightPlay:Rejected")
    return false
  end
  if not LightWeightPlayParams or type(LightWeightPlayParams.ScenarioInstanceIDs) ~= "table" or 0 == #LightWeightPlayParams.ScenarioInstanceIDs then
    self:LogDetail("s_Common_Scenario:LightWeightPlay: ScenarioInstanceIDs is empty", self.LogVerbosity.Warning, true)
    s_Common_Scenario.RecyclePlayerParams(LightWeightPlayParams, "LightWeightPlay:Invalid")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_Scenario:LightWeightPlay ScenarioInstanceIDs=%s bSetRoleState=%s bDisableScenarioUI=%s", table.concat(LightWeightPlayParams.ScenarioInstanceIDs, ","), tostring(LightWeightPlayParams.bSetRoleState), tostring(LightWeightPlayParams.bDisableScenarioUI))
  if LightWeightPlayParams.LuaObj or LightWeightPlayParams.LuaCallBack then
    self:AddPlayListOverCallback(LightWeightPlayParams.LuaObj, LightWeightPlayParams.LuaCallBack)
  end
  if self.bInGameplaySystemControl then
    self:LogDetail("s_Common_Scenario:LightWeightPlay: overlay F, skip role state", self.LogVerbosity.Warning)
  else
    self.bLightWeightSetRoleState = self.bLightWeightSetRoleState or LightWeightPlayParams.bSetRoleState == true
    self:OnScenarioStateStart(LightWeightPlayParams, LightWeightPlayParams.bSetRoleState == true)
  end
  self:AddLightWeightPlayList(LightWeightPlayParams.ScenarioInstanceIDs, LightWeightPlayParams)
  s_Common_Scenario.RecyclePlayerParams(LightWeightPlayParams, "LightWeightPlay:Accepted")
  self:LightWeightPlayQueue()
  return true
end

function s_Common_Scenario:_IsAllFScenario(ScenarioInstanceIDs)
  local ScenarioTypeEnum = _SP.DataManager.DataEnumTypeConfig.ScenarioType
  if type(ScenarioInstanceIDs) ~= "table" or 0 == #ScenarioInstanceIDs then
    return false
  end
  for _, v in ipairs(ScenarioInstanceIDs) do
    if self:GetScenarioType(v) ~= ScenarioTypeEnum.F then
      return false
    end
  end
  return true
end

function s_Common_Scenario:AddLightWeightPlayList(ScenarioInstanceIDs, Params)
  self.LightWeightQueue = self.LightWeightQueue or {}
  local ScenarioTypeEnum = _SP.DataManager.DataEnumTypeConfig.ScenarioType
  local bAccepted = false
  for _, v in ipairs(ScenarioInstanceIDs) do
    local ScenarioType = self:GetScenarioType(v)
    if nil == ScenarioType then
      self:LogDetail("s_Common_Scenario:AddLightWeightPlayList: Try to Add Not Exist Scenario to PlayList. ID:" .. v, self.LogVerbosity.Warning, true)
    elseif ScenarioType == ScenarioTypeEnum.D then
      self:LogDetail(v .. ": D-type Scenario can not be placed in the LightWeightPlayList.", self.LogVerbosity.Warning, true)
    elseif ScenarioType == ScenarioTypeEnum.F then
      self:_ProcessCommonScenarioPlayerParams(v, ScenarioType, Params, true)
      self:PlayLightWeight(v)
      bAccepted = true
    elseif self.LightWeightQueue[#self.LightWeightQueue] == v then
      self:LogDetail("s_Common_Scenario:AddLightWeightPlayList: Try to Add Same Scenario Next To Each Other. ID:" .. v, self.LogVerbosity.Warning, true)
    else
      table.insert(self.LightWeightQueue, v)
      self:_ProcessCommonScenarioPlayerParams(v, ScenarioType, Params, true)
      bAccepted = true
    end
  end
  return bAccepted
end

function s_Common_Scenario:LightWeightPlayQueue()
  _SP.Logger.LogWithGFrameNumber("[LW] Queue.Enter bClearing=%s CurrentID=%s queueLen=%s", tostring(self.bClearing), tostring(self.LightWeightCurrentID), self.LightWeightQueue and #self.LightWeightQueue or -1)
  if self.bClearing or self.LightWeightCurrentID ~= nil then
    return
  end
  while self.LightWeightQueue and #self.LightWeightQueue > 0 do
    local ScenarioInstanceID = self.LightWeightQueue[1]
    local Player = self.Players[ScenarioInstanceID]
    _SP.Logger.LogWithGFrameNumber("[LW] Queue.Try ID=%s PlayerStatus=%s ConstructFailure=%s", tostring(ScenarioInstanceID), tostring(Player and Player.Status), tostring(Player and Player.ConstructFailure))
    if Player and Player.ConstructFailure then
      self:LogDetail(string.format("s_Common_Scenario:LightWeightPlayQueue: Scenario %d construct failure, skip", ScenarioInstanceID), self.LogVerbosity.Warning, true)
      self:OnScenarioPlayOverInternal(ScenarioInstanceID)
      if Player.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
        self.PreparedA = nil
      end
      Player:UnloadTables()
      self.Players[ScenarioInstanceID] = nil
      table.remove(self.LightWeightQueue, 1)
    elseif self:PlayLightWeight(ScenarioInstanceID) then
      self.LightWeightCurrentID = ScenarioInstanceID
      self.bLightWeightPlaying = true
      local CurPlayer = self.Players[ScenarioInstanceID]
      if CurPlayer and CurPlayer.Status and CurPlayer.Status >= self.PlayerTemplate.StatusEnum.AssetsPrepared then
        self:_PrepareNextLightWeight()
      end
      return
    else
      table.remove(self.LightWeightQueue, 1)
    end
  end
  if self:_IsLightWeightFinished() then
    self:_FinishLightWeightPlay()
  end
end

function s_Common_Scenario:_PrepareNextLightWeight()
  local NextScenarioID = self.LightWeightQueue and self.LightWeightQueue[2]
  if NextScenarioID and not self.Players[NextScenarioID] then
    self:LogDetail("s_Common_Scenario:_PrepareNextLightWeight: Prepare Assets for Next Scenario: " .. NextScenarioID)
    local PlayerParams = self:GetPlayerParams()
    PlayerParams.ScenarioInstanceID = NextScenarioID
    PlayerParams.IsAutoPlay = false
    self:_InternalPrepareAssets(PlayerParams, true)
    local NextPlayer = self.Players[NextScenarioID]
    _SP.Logger.LogWithGFrameNumber("[LW] PrepareNext ID=%s Player=%s Status=%s PreparedA=%s", tostring(NextScenarioID), tostring(nil ~= NextPlayer), tostring(NextPlayer and NextPlayer.Status), tostring(self.PreparedA))
  else
    _SP.Logger.LogWithGFrameNumber("[LW] PrepareNext skip NextID=%s Exists=%s", tostring(NextScenarioID), tostring(NextScenarioID and self.Players[NextScenarioID] ~= nil))
  end
end

function s_Common_Scenario:_HasLightWeightPlaying()
  for _, Player in pairs(self.Players) do
    if Player.PlayerParams and Player.PlayerParams.bFromLightWeightPlay then
      return true
    end
  end
  return false
end

function s_Common_Scenario:_IsLightWeightFinished()
  return self.LightWeightCurrentID == nil and (not self.LightWeightQueue or 0 == #self.LightWeightQueue) and not self:_HasLightWeightPlaying()
end

function s_Common_Scenario:_FinishLightWeightPlay()
  if not self.bLightWeightPlaying and not self.bLightWeightSetRoleState then
    return
  end
  self.bLightWeightPlaying = false
  if self.bInGameplaySystemControl and not self.bLightWeightSetRoleState then
    return
  end
  self:OnScenarioStateEnd(self.bLightWeightSetRoleState)
  self.bLightWeightSetRoleState = false
  self:BroadcastScenarioQueueFinish()
end

function s_Common_Scenario:PlayLightWeight(ScenarioInstanceID)
  local PlayerParams = self:GetPlayerParams()
  PlayerParams.ScenarioInstanceID = ScenarioInstanceID
  PlayerParams.IsAutoPlay = true
  PlayerParams.bFromLightWeightPlay = true
  self.bLightWeightPlaying = true
  self:_InternalPrepareAssets(PlayerParams, true)
  local Player = self.Players[ScenarioInstanceID]
  _SP.Logger.LogWithGFrameNumber("[LW] PlayLightWeight ID=%s Player=%s Status=%s IsAutoPlay=%s PreparedA=%s", tostring(ScenarioInstanceID), tostring(nil ~= Player), tostring(Player and Player.Status), tostring(Player and Player.IsAutoPlay), tostring(self.PreparedA))
  return nil ~= Player
end

function s_Common_Scenario:IsLightWeightPlayingID(ScenarioInstanceID)
  local Player = self.Players[ScenarioInstanceID]
  return nil ~= Player and nil ~= Player.PlayerParams and Player.PlayerParams.bFromLightWeightPlay == true
end

function s_Common_Scenario:_CleanupLightWeightPlayState()
  if self.bLightWeightSetRoleState then
    self.bLightWeightSetRoleState = false
    self:OnScenarioStateEnd(true)
  end
  self.LightWeightQueue = nil
  self.LightWeightCurrentID = nil
  self.bLightWeightPlaying = false
end

function s_Common_Scenario:ResumeNextNode()
  if not self.OnlyPlayingPlayer then
    self:LogDetail("s_Common_Scenario:ResumeNextNode: no OnlyPlayingPlayer", self.LogVerbosity.Warning, true)
    return
  end
  if self.OnlyPlayingPlayer.Status ~= self.PlayerTemplate.StatusEnum.Playing then
    self:LogDetail(string.format("s_Common_Scenario:ResumeNextNode: ScenarioInstanceID: %d, Status is not Playing: %d", self.OnlyPlayingPlayer.ScenarioInstanceID, self.OnlyPlayingPlayer.Status), self.LogVerbosity.Warning, true)
    return
  end
  self:LogDetail(string.format("s_Common_Scenario:ResumeNextNode: ScenarioInstanceID: %d, resuming next node", self.OnlyPlayingPlayer.ScenarioInstanceID))
  self.OnlyPlayingPlayer:PlayNextNode()
end

function s_Common_Scenario:SelectCurrentScenarioOption(OptionIndex, ScenarioInstanceID)
  local Player
  if nil ~= ScenarioInstanceID then
    Player = self.Players and self.Players[ScenarioInstanceID]
  else
    Player = self.OnlyPlayingPlayer
  end
  if not Player then
    self:LogDetail("s_Common_Scenario:SelectCurrentScenarioOption: Player not found", self.LogVerbosity.Warning, true)
    return false
  end
  if Player.Status ~= self.PlayerTemplate.StatusEnum.Playing then
    self:LogDetail(string.format("s_Common_Scenario:SelectCurrentScenarioOption: ScenarioInstanceID: %s, Status is not Playing", tostring(Player.ScenarioInstanceID)), self.LogVerbosity.Warning, true)
    return false
  end
  if Player.IsInOption ~= true then
    self:LogDetail(string.format("s_Common_Scenario:SelectCurrentScenarioOption: ScenarioInstanceID: %s, not waiting for option", tostring(Player.ScenarioInstanceID)), self.LogVerbosity.Warning, true)
    return false
  end
  OptionIndex = tonumber(OptionIndex)
  if not (OptionIndex and not (OptionIndex < 1) and OptionIndex == math.floor(OptionIndex) and Player.OptionNodes) or not Player.OptionNodes[OptionIndex] then
    self:LogDetail(string.format("s_Common_Scenario:SelectCurrentScenarioOption: invalid OptionIndex: %s", tostring(OptionIndex)), self.LogVerbosity.Warning, true)
    return false
  end
  if Player.ScenarioUISys and Player.ScenarioUISys.HideOptions then
    Player.ScenarioUISys:HideOptions()
  end
  Player:OnPlayerChoose(OptionIndex)
  return true
end

function s_Common_Scenario:OnFloatingActive(Params)
  if self.ControllerFloatingHandle ~= nil then
    self.ControllerFloatingHandle:OnSystemFunctionActiveFinish()
  end
  if not Params.ActiveParams then
    self:LogDetail("s_Common_Scenario:OnFloatingActive no ActiveParams")
    return
  end
  local ScenarioInstanceID, ResumeNodeID, FPendingStartHandler, FPendingEndHandler
  for ActiveReason, ScenarioInfo in pairs(Params.ActiveParams) do
    self:LogDetail("s_Common_Scenario:OnFloatingActive Params ActiveReason: " .. (ActiveReason or ""))
    ScenarioInstanceID = ScenarioInfo.ScenarioInstanceID
    ResumeNodeID = ScenarioInfo.ResumeNodeID
    FPendingStartHandler = ScenarioInfo.FPendingStartHandler
    FPendingEndHandler = ScenarioInfo.FPendingEndHandler
  end
  if nil == ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:OnFloatingActive Params has no key ScenarioInstanceID")
    return
  end
  self.FloatSwitcherHandle = Params.SwitcherHandle
  local PlayerParams = s_Common_Scenario.GetPlayerParams()
  PlayerParams.ScenarioInstanceID = ScenarioInstanceID
  PlayerParams.IsAutoPlay = true
  PlayerParams.ResumeNodeID = ResumeNodeID
  PlayerParams.FPendingStartHandler = FPendingStartHandler
  PlayerParams.FPendingEndHandler = FPendingEndHandler
  self:PrepareAndPlay(PlayerParams)
end

function s_Common_Scenario:OnFloatingDeActive(Params)
  if self.ControllerFloatingHandle ~= nil then
    self.ControllerFloatingHandle:OnSystemFunctionDeActiveFinish()
  end
  for DeActiveReason, ScenarioInfo in pairs(Params.DeActiveParams) do
    self:LogDetail("s_Common_Scenario:OnFloatingDeActive Params DeActiveReason: " .. (DeActiveReason or ""))
  end
  if self.OnlyPlayingPlayerF then
    self.OnlyPlayingPlayerF:StopExit()
  end
end

function s_Common_Scenario:OnFloatingUpdate(Params, Reason)
  if Reason == _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupUpdateReason.Active then
    if not Params.ActiveParams then
      self:LogDetail("s_Common_Scenario:OnFloatingUpdate no ActiveParams")
      return
    end
    local ScenarioInstanceID, ResumeNodeID, FPendingStartHandler, FPendingEndHandler
    for ActiveReason, ScenarioInfo in pairs(Params.ActiveParams) do
      self:LogDetail("s_Common_Scenario:OnFloatingUpdate Params ActiveReason: " .. (ActiveReason or ""))
      ScenarioInstanceID = ScenarioInfo.ScenarioInstanceID
      ResumeNodeID = ScenarioInfo.ResumeNodeID
      FPendingStartHandler = ScenarioInfo.FPendingStartHandler
      FPendingEndHandler = ScenarioInfo.FPendingEndHandler
    end
    if nil == ScenarioInstanceID then
      self:LogDetail("s_Common_Scenario:OnFloatingUpdate Params has no key ScenarioInstanceID")
      return
    end
    local PlayerParams = s_Common_Scenario.GetPlayerParams()
    PlayerParams.ScenarioInstanceID = ScenarioInstanceID
    PlayerParams.IsAutoPlay = true
    PlayerParams.ResumeNodeID = ResumeNodeID
    PlayerParams.FPendingStartHandler = FPendingStartHandler
    PlayerParams.FPendingEndHandler = FPendingEndHandler
    self:PrepareAndPlay(PlayerParams)
    self.NextFloatingInstanceID = ScenarioInstanceID
  end
end

function s_Common_Scenario:OnClear(WaitingList)
  self:LogDetail("s_Common_Scenario:OnClear")
  self.bTickEnabled = false
  self.bClearing = true
  if self.PrepareManager ~= nil then
    self.PrepareManager:SetSysClearing(true)
  end
  if nil ~= self.ControllerMutexHandle then
    self.ControllerMutexHandle:UnRegisterOnSystemFunctionActive()
    self.ControllerMutexHandle:UnRegisterOnSystemFunctionDeActive()
    self.ControllerMutexHandle = nil
  end
  if nil ~= self.ControllerFloatingHandle then
    self.ControllerFloatingHandle:UnRegisterOnSystemFunctionActive()
    self.ControllerFloatingHandle:UnRegisterOnSystemFunctionUpdate()
    self.ControllerFloatingHandle:UnRegisterOnSystemFunctionDeActive()
    self.ControllerFloatingHandle = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if TaskInfoSystem then
      if self.OnTaskFailedHandle then
        TaskInfoSystem.MultiCastDelegate_OnTaskFailed:UnRegister(self.OnTaskFailedHandle)
        self.OnTaskFailedHandle = nil
      end
      if nil ~= self.OnTaskPersistentCreateBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
        self.OnTaskPersistentCreateBindID = nil
      end
      if nil ~= self.OnTaskPersistentDestroyBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
        self.OnTaskPersistentDestroyBindID = nil
      end
    end
  end
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule and nil ~= self.AllCharacterDeadInBattleHandle then
    NPCEnterBattleSubModule:UnRegisterOnAllCharacterDeadInBattle(self.AllCharacterDeadInBattleHandle)
    self.AllCharacterDeadInBattleHandle = nil
  end
  _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
  _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    if nil ~= self.InstanceStateChangeBindID then
      InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
      self.InstanceStateChangeBindID = nil
    end
    InstanceSystem:UnregisterDynamicSystemNameIndex(self.SystemNameIndex)
    if nil ~= self.DynamicInstanceStateChangeBindID then
      InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.ScenarioAssetsPreparedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.ScenarioAssetsPrepareErrorID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RolePlayScenarioAlreadyID)
  self:StopAll()
  if nil ~= self.ScenarioCppObjectCaches then
    self.ScenarioCppObjectCaches:ReleaseAll()
  end
  self:GetScenarioPlayerManager():DisableSystem()
  self:LogDetail("============>Scenario OnClear Stop BlackBoard")
  self:_EndScenarioBlackBoard(0, "Scenario OnClear Stop BlackBoard")
  self.BlackBoardTimer = nil
  self.bGameplaySystemBlack = false
  self.bGameplaySystemActiveBlack = false
  self.bInGameplaySystemControl = false
  self.bWaitPlayerExitForDeActive = false
  self.GameplaySystemHandle = nil
  self:SetScenarioSessionMusic(false)
  if nil ~= self.GameSystemLoopTimer then
    self:OnScenarioStateEnd(true)
    self.GameSystemLoopTimer = nil
  end
  if self.DPlayerManager then
    self.DPlayerManager:OnClear()
  end
  if self.OnlyFPlayerManager then
    self.OnlyFPlayerManager:OnClear()
  end
  if self.OnlyPlayerManager then
    self.OnlyPlayerManager:OnClear()
  end
  if self.DynamicUIManager then
    self.DynamicUIManager:OnClear()
  end
  if self.PostProcessManager then
    self.PostProcessManager:OnClear()
  end
  if self.PrepareManager ~= nil then
    self.PrepareManager:Clear()
  end
  s_Common_Scenario.TmpTables = {}
  s_Common_Scenario.PlayerParamsPool = {}
  self.ParamTablePool = nil
  self.ParamMap = nil
end

function s_Common_Scenario:OnCoreTick(DeltaTime)
end

function s_Common_Scenario:OnFastCoreTick(DeltaTime)
  if not self.bTickEnabled then
    return
  end
  local RawDeltaTime = DeltaTime
  DeltaTime = self.Slomo * DeltaTime
  if self.GlobalTimeModule then
    DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  if self.BlackBoardTimer then
    self.BlackBoardTimer:TickEvent(RawDeltaTime)
  end
  if self.GameSystemLoopTimer then
    self.GameSystemLoopTimer:TickEvent(RawDeltaTime)
  end
  for ScenarioID, Player in pairs(self.PendingAddDPlayers) do
    if not Player.bRecycled then
      self.DPlayers[ScenarioID] = Player
    end
    self.PendingAddDPlayers[ScenarioID] = nil
  end
  for ScenarioID, Player in pairs(self.PendingAddNotDPlayers) do
    if not Player.bRecycled then
      self.NotDPlayers[ScenarioID] = Player
    end
    self.PendingAddNotDPlayers[ScenarioID] = nil
  end
  for _, Player in pairs(self.NotDPlayers) do
    if Player.Status ~= self.PlayerTemplate.StatusEnum.Pause then
      Player:Tick(RawDeltaTime, DeltaTime)
    end
  end
  if self.ParentSubModule and self.ParentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) == false then
    self.DPlayerManager:OnCoreTick(DeltaTime)
  end
  self.PostProcessManager:OnCoreTick(DeltaTime)
end

function s_Common_Scenario:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  self:OnDScenarioStateChange(InstanceState, InstanceIDs)
end

function s_Common_Scenario:UpdateDScenarioState(InstanceState, InstanceIDs)
  self:OnDScenarioStateChange(InstanceState, InstanceIDs)
end

function s_Common_Scenario:OnDScenarioStateChange(InstanceState, InstanceIDs)
  local SwitchState = UE.ESPLEInstancesState
  for _, ScenarioID in pairs(InstanceIDs) do
    if InstanceState == SwitchState.Active then
      if self.bEnableNewDPlayerManager then
        local InstanceConfig = self:GetScenarioInstanceConfig(ScenarioID)
        if InstanceConfig then
          self.DPlayerManager.ScenarioFrameManager:AddScenario(ScenarioID, InstanceConfig.Position.x, InstanceConfig.Position.y)
        end
      end
    else
      if self.bEnableNewDPlayerManager then
        self.DPlayerManager.ScenarioFrameManager:RemoveScenario(ScenarioID)
      end
      if (InstanceState == SwitchState.Unload or nil == InstanceState) and self.Players[ScenarioID] then
        self:StopAndUnload(ScenarioID)
      end
    end
  end
  if self.ParentSubModule.bEnableDebug then
    self:LogDetail(string.format("s_Common_Scenario:DScenarioStateChange, state=%d, ids=%s", tonumber(InstanceState), _SP.SPUtil.print_r_dump(InstanceIDs)))
  end
end

function s_Common_Scenario:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  for _, ScenarioID in pairs(InstanceIDs) do
    if InstanceState == SwitchState.Load or InstanceState == SwitchState.Active then
      self:LogDetail("s_Common_Scenario:OnDynamicInstanceStateChange Load or Active" .. ScenarioID, self.LogVerbosity.Log, false, ScenarioID)
      self.DynamicStreamingScenarioIDs[ScenarioID] = true
      if self.bEnableNewDPlayerManager and self.TaskPersistentCreateDataRecord and self.TaskPersistentCreateDataRecord[ScenarioID] then
        local Data = self.TaskPersistentCreateDataRecord[ScenarioID]
        self.DPlayerManager.ScenarioFrameManager:AddScenario(ScenarioID, Data.Position.x, Data.Position.y)
        self.TaskPersistentCreateDataRecord[ScenarioID] = nil
      end
    elseif InstanceState == SwitchState.Unload or nil == InstanceState or InstanceState == SwitchState.Deactive then
      self:LogDetail("s_Common_Scenario:OnDynamicInstanceStateChange Unload or Deactive" .. ScenarioID, self.LogVerbosity.Log, false, ScenarioID)
      self.DynamicStreamingScenarioIDs[ScenarioID] = nil
      if self.Players[ScenarioID] then
        self:StopAndUnload(ScenarioID)
      end
    end
  end
  if self.ParentSubModule.bEnableDebug then
    self:LogDetail(string.format("s_Common_Scenario:OnDynamicInstanceStateChange, state=%d, ids=%s", tonumber(InstanceState), _SP.SPUtil.print_r_dump(InstanceIDs)))
  end
end

function s_Common_Scenario:OnEnterWorldState(fromState, toState)
  self:LogDetail("s_Common_Scenario:OnEnterWorldState: fromState:" .. fromState.EWS .. ", toState:" .. toState.EWS)
  if toState.EWS ~= UE.EWorldState.EWS_Normal then
    self:ClearRecordF()
  end
  if toState.EWS == UE.EWorldState.EWS_Dialogue then
    self.DPlayerManager:OnWorldStateEnterDialogue()
    self:StopCurrentF()
  elseif toState.EWS == UE.EWorldState.EWS_PreFight then
    self:StopCurrentF()
  elseif toState.EWS == UE.EWorldState.EWS_PostFight then
    self:StopCurrentF()
  elseif toState.EWS == UE.EWorldState.EWS_LittleGame then
    self:StopCurrentF()
  elseif toState.EWS == UE.EWorldState.EWS_UISystem then
    if fromState.EWS == UE.EWorldState.EWS_Normal then
      self:RecordCurrentF()
    end
    self:StopCurrentF()
  elseif toState.EWS == UE.EWorldState.EWS_Normal then
    if fromState.EWS == UE.EWorldState.EWS_UISystem then
      self:RePlayCurrentF()
    end
    self:ClearRecordF()
  end
end

function s_Common_Scenario:RecordCurrentF()
  local OnlyPlayingPlayerF = self.OnlyPlayingPlayerF
  if OnlyPlayingPlayerF and OnlyPlayingPlayerF.bNotRePlay == true then
    self:ClearRecordF()
    return
  end
  if OnlyPlayingPlayerF then
    self.InterruptFScenarioInstanceID = OnlyPlayingPlayerF.ScenarioInstanceID
    self.InterruptFScenarioNodeID = OnlyPlayingPlayerF.CurrentNode
    self.InterruptFPendingEndHandler = OnlyPlayingPlayerF.FPendingEndHandler
  end
end

function s_Common_Scenario:ClearRecordF()
  self.InterruptFScenarioInstanceID = nil
  self.InterruptFScenarioNodeID = nil
  self.InterruptFPendingEndHandler = nil
end

function s_Common_Scenario:RePlayCurrentF()
  if not self.InterruptFScenarioInstanceID or not self.InterruptFScenarioNodeID then
    return
  end
  local Params = self:GetPlayerParams()
  Params.ScenarioInstanceIDs = {
    self.InterruptFScenarioInstanceID
  }
  Params.ResumeNodeID = self.InterruptFScenarioNodeID
  Params.FPendingEndHandler = self.InterruptFPendingEndHandler
  Params.PlayReason = "s_Common_Scenario:RePlayCurrentF"
  self:ControllerPlay(Params)
end

function s_Common_Scenario:OnLeaveWorldState(fromState, toState)
  self:LogDetail("s_Common_Scenario:OnLeaveWorldState: fromState:" .. fromState.EWS .. ", toState:" .. toState.EWS)
  if fromState.EWS == UE.EWorldState.EWS_LittleGame then
    self:StopCurrentF()
  end
  if fromState.EWS == UE.EWorldState.EWS_UISystem and self.OnlyPlayingPlayerF then
    self:ClearRecordF()
  end
  if fromState.EWS == UE.EWorldState.EWS_PostFight and toState.EWS ~= UE.EWorldState.EWS_Dialogue or toState.EWS == UE.EWorldState.EWS_Normal then
    self:DTypeRestartOutFight()
    if self.SystemStateObserver then
      self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, false, "s_Common_Scenario")
    end
  end
  if fromState.EWS == UE.EWorldState.EWS_Dialogue then
    self:PlayAudioAt2DOnExit()
    self:CleanSetIgnoreCameraTrace()
    self.DPlayerManager:OnWorldStateLeaveDialogue()
  end
end

function s_Common_Scenario:PlayAudioAt2DOnExit()
  if not self.OnlyPlayingPlayerScenarioType then
    return
  end
  if self.OnlyPlayingPlayerScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A or self.OnlyPlayingPlayerScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B or self.OnlyPlayingPlayerScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(MusicEvent.AKE_Set_State_SFX_Normal)
end

function s_Common_Scenario:OnAllRolesDieBegin()
  self:LogDetail("s_Common_Scenario:OnAllRolesDieBegin")
  self:StopCurrentF()
end

function s_Common_Scenario:GetPlayerTemplateBase()
  return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/ScenarioPlayerBase")
end

function s_Common_Scenario:GetPlayerTemplate(ScenarioType)
  if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
    return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/AScenarioPlayer")
  elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B then
    return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/BScenarioPlayer")
  elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
    return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/CScenarioPlayer")
  elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/DScenarioPlayer")
  elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/FScenarioPlayer")
  elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 then
    return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/E1ScenarioPlayer")
  elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
    return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/GScenarioPlayer")
  end
  return require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/ScenarioPlayerBase")
end

function s_Common_Scenario:StopCurrentF()
  if self.OnlyFPlayerManager then
    self.OnlyFPlayerManager:StopCurrentF()
  end
end

function s_Common_Scenario:GetScenarioPlayerManager()
  if self.ScenarioPlayerManager == nil then
    self.ScenarioPlayerManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UScenarioPlayerManager.StaticClass())
    if self.ScenarioPlayerManager == nil then
      self:LogDetail(string.format("ScenarioPlayerManager is nil"), self.LogVerbosity.Error)
    end
  end
  return self.ScenarioPlayerManager
end

function s_Common_Scenario:RegisterFadeOut(luaobject, callback, ScenarioInstanceID, ...)
  if self.Players[ScenarioInstanceID] then
    return self.Players[ScenarioInstanceID]:RegisterFadeOut(luaobject, callback, ...)
  else
    self:LogDetail("ScenarioPlayer not found for ScenarioInstanceID:" .. ScenarioInstanceID, self.LogVerbosity.Warning)
    return nil
  end
end

function s_Common_Scenario:UnRegisterFadeOut(ScenarioInstanceID, bindId)
  if self.Players[ScenarioInstanceID] then
    self.Players[ScenarioInstanceID]:UnRegisterFadeOut(bindId)
  else
    self:LogDetail("ScenarioPlayer not found for ScenarioInstanceID:" .. ScenarioInstanceID, self.LogVerbosity.Warning)
  end
end

function s_Common_Scenario:RegisterOnPlayNode(luaobject, callback, ScenarioInstanceID, NodeId, IsAutoUnregister, ...)
  if not self.PlayScenarioCallbacks[ScenarioInstanceID] then
    self.PlayScenarioCallbacks[ScenarioInstanceID] = {}
  end
  if not self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId] then
    self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId] = {}
  end
  if not self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].Delegate then
    self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].Delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  if not self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].events then
    self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].events = {}
  end
  local bindId = self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].Delegate:Register(luaobject, callback, ...)
  local event = {bindId = bindId, IsAutoUnregister = IsAutoUnregister}
  table.insert(self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].events, event)
  if self.Players[ScenarioInstanceID] then
    self.Players[ScenarioInstanceID].PlayNodeCallbacks = self.PlayScenarioCallbacks[ScenarioInstanceID]
    self.Players[ScenarioInstanceID].PlayerParams.PlayNodeCallbacks = self.PlayScenarioCallbacks[ScenarioInstanceID]
  end
  return bindId
end

function s_Common_Scenario:UnRegisterOnPlayNode(ScenarioInstanceID, NodeId, bindId)
  if self.PlayScenarioCallbacks and self.PlayScenarioCallbacks[ScenarioInstanceID] and self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId] and self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].Delegate then
    local events = self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].events
    for i = #events, 1, -1 do
      if events[i].bindId == bindId then
        table.remove(events, i)
      end
    end
    self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].Delegate:UnRegister(bindId)
    if 0 == #self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId].events then
      self.PlayScenarioCallbacks[ScenarioInstanceID][NodeId] = nil
    end
  end
end

function s_Common_Scenario:RegisterOnPlayEndWithNodeHistory(luaobject, callback, ScenarioInstanceID, ...)
  if not self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID] then
    self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  local bindId = self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID]:Register(luaobject, callback, ...)
  if self.Players[ScenarioInstanceID] then
    self.Players[ScenarioInstanceID].PlayEndWithNodeHistoryCallback = self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID]
    self.Players[ScenarioInstanceID].PlayerParams.PlayEndWithNodeHistoryCallback = self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID]
  end
  return bindId
end

function s_Common_Scenario:UnRegisterOnPlayEndWithNodeHistory(ScenarioInstanceID, bindId)
  if self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID] then
    self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID]:UnRegister(bindId)
  end
end

function s_Common_Scenario:OnAppPause()
  if self.OnlyPlayingPlayer then
    if self.ParentSubModule.SubSystems.ScenarioUISys:GetSkipUIOpenState() == true then
      return
    end
    self.OnlyPlayingPlayer:SetPlayerPause(true, self.PlayerTemplate.PlayerPauseReason.Application)
  end
  if self.OnlyPlayingPlayerF then
    self.OnlyPlayingPlayerF:SetPlayerPause(true, self.PlayerTemplate.PlayerPauseReason.Application)
  end
end

function s_Common_Scenario:OnAppResume()
  if self.OnlyPlayingPlayer then
    self.OnlyPlayingPlayer:SetPlayerPause(false, self.PlayerTemplate.PlayerPauseReason.Application)
  end
  if self.OnlyPlayingPlayerF then
    self.OnlyPlayingPlayerF:SetPlayerPause(false, self.PlayerTemplate.PlayerPauseReason.Application)
  end
end

function s_Common_Scenario:Pause(bInstantly)
  for k, v in pairs(self.Players) do
    v:Pause(bInstantly)
  end
end

function s_Common_Scenario:PausePlayer(ScenarioInstanceID, bInstantly)
  local Player = self.Players[ScenarioInstanceID]
  if Player then
    Player:Pause(bInstantly)
  end
end

function s_Common_Scenario:Resume(bInstantly)
  for k, v in pairs(self.Players) do
    v:Resume(bInstantly)
  end
end

function s_Common_Scenario:ResumePlayer(ScenarioInstanceID, bInstantly)
  local Player = self.Players[ScenarioInstanceID]
  if Player then
    Player:Resume(bInstantly)
  end
end

function s_Common_Scenario:PauseOrResumeGM(ScenarioInstanceIDs, bInstantly)
  local function HandleFunc(v)
    if v.Status == v.StatusEnum.Playing then
      v:Pause(bInstantly)
    elseif v.Status == v.StatusEnum.Pause then
      v:Resume(bInstantly)
    end
  end
  
  if nil == ScenarioInstanceIDs or 0 == #ScenarioInstanceIDs then
    for _, v in pairs(self.Players) do
      HandleFunc(v)
    end
  else
    for _, ScenarioInstanceID in ipairs(ScenarioInstanceIDs) do
      local Player = self.Players[ScenarioInstanceID]
      if nil ~= Player then
        HandleFunc(Player)
      end
    end
  end
end

function s_Common_Scenario:PrepareFullAssetsForGM(PlayerParams)
  local ScenarioInstanceID = PlayerParams.ScenarioInstanceID
  if nil == ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:PrepareFullAssetsForGM: No ScenarioInstanceID", self.LogVerbosity.Warning)
    return
  end
  local ScenarioType = self:GetScenarioType(ScenarioInstanceID)
  if nil == ScenarioType then
    self:LogDetail("s_Common_Scenario:PrepareFullAssetsForGM: No ScenarioType", self.LogVerbosity.Warning)
    return
  end
  self:_InternalPrepareAssets(PlayerParams, false, ScenarioType, true)
end

function s_Common_Scenario:StopPlayers(ScenarioInstanceIDs)
  self.PlayQueue = nil
  if nil == ScenarioInstanceIDs or 0 == #ScenarioInstanceIDs then
    for _, v in pairs(self.Players) do
      v:StopExit()
    end
  else
    for _, ScenarioInstanceID in ipairs(ScenarioInstanceIDs) do
      local Player = self.Players[ScenarioInstanceID]
      if nil ~= Player then
        Player:StopExit()
      end
    end
  end
  if nil == ScenarioInstanceIDs or 0 == #ScenarioInstanceIDs then
    self:_CleanupLightWeightPlayState()
  else
    if self.LightWeightQueue then
      for i = #self.LightWeightQueue, 1, -1 do
        for _, ScenarioInstanceID in ipairs(ScenarioInstanceIDs) do
          if self.LightWeightQueue[i] == ScenarioInstanceID then
            table.remove(self.LightWeightQueue, i)
            break
          end
        end
      end
    end
    for _, ScenarioInstanceID in ipairs(ScenarioInstanceIDs) do
      if self.LightWeightCurrentID == ScenarioInstanceID then
        self.LightWeightCurrentID = nil
      end
    end
    if self:_IsLightWeightFinished() then
      self:_CleanupLightWeightPlayState()
    end
  end
end

function s_Common_Scenario:PrepareAndPlay(PlayerParams)
  if not PlayerParams or type(PlayerParams) ~= "table" then
    self:LogDetail("s_Common_Scenario:PrepareAndPlay: No PlayerParams", self.LogVerbosity.Warning)
    return
  end
  local ScenarioInstanceID = PlayerParams.ScenarioInstanceID
  local ScenarioType = ScenarioInstanceID and self:GetScenarioType(ScenarioInstanceID) or nil
  if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
    PlayerParams.IsAutoPlay = self:GetIsCTypeAutoPlay() == true
  else
    PlayerParams.IsAutoPlay = true
  end
  if self.bEnableNewDPlayerManager then
    if nil == ScenarioInstanceID then
      self:LogDetail("s_Common_Scenario:PrepareAndPlay: No ScenarioInstanceID", self.LogVerbosity.Warning)
      return
    end
    if nil == ScenarioType then
      self:LogDetail("s_Common_Scenario:PrepareAndPlay: No ScenarioType", self.LogVerbosity.Warning)
      return
    end
    if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      local InstanceConfig = self:GetScenarioInstanceConfig(ScenarioInstanceID)
      if nil ~= InstanceConfig then
        self.DPlayerManager.ScenarioFrameManager:AddScenario(ScenarioInstanceID, InstanceConfig.Position.x, InstanceConfig.Position.y)
      end
    end
  end
  self:_InternalPrepareAssets(PlayerParams, true)
end

function s_Common_Scenario:Preview(ScenarioInstanceID, clapperPos, clapperRot)
  self.Players = {}
  self.IsPreview = true
  local PlayerParams = s_Common_Scenario.GetPlayerParams()
  PlayerParams.ScenarioInstanceID = ScenarioInstanceID
  PlayerParams.IsAutoPlay = true
  self:_InternalPrepareAssets(PlayerParams, true)
end

function s_Common_Scenario:IsStreamingScenario(ScenarioInstanceID)
  return self:GetScenarioType(ScenarioInstanceID) == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
end

function s_Common_Scenario:GetEscapePointsFromObjectParam(InstanceId, TaskStreamingObjectParam)
  if not TaskStreamingObjectParam or "" == TaskStreamingObjectParam then
    return nil
  end
  local EscapePoints = {}
  local StrPostionList = _SP.SPUtil.split(TaskStreamingObjectParam, "#")
  for Index, StrPostion in ipairs(StrPostionList) do
    local PostionList = _SP.SPUtil.split(string.gsub(StrPostion, "%$", "#"), "#")
    if nil == PostionList or 3 ~= #PostionList then
      self:LogDetail("s_Common_Scenario:GetEscapePointsFromObjectParam: Invalid ObjectParam" .. tostring(InstanceId), self.LogVerbosity.Warning, true)
      return nil
    end
    local x = tonumber(PostionList[1])
    local y = tonumber(PostionList[2])
    local z = tonumber(PostionList[3])
    if nil == x or nil == y or nil == z then
      self:LogDetail("s_Common_Scenario:GetEscapePointsFromObjectParam: Invalid ObjectParam" .. tostring(InstanceId), self.LogVerbosity.Warning, true)
      return nil
    end
    EscapePoints[Index] = _SP.BaseType.FVector:new(x, y, z)
  end
  return EscapePoints
end

function s_Common_Scenario:ParseTaskStreamingScenarioConfig()
  local QuestMainTaskScenario = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TaskPersistentTable_QuestMain)
  if nil == QuestMainTaskScenario then
    return
  end
  local ScenarioInstanceTable_D_Task = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D_Task)
  for _, TaskStreaming in pairs(QuestMainTaskScenario) do
    if TaskStreaming.SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.ScenarioNPC then
      local InstanceId = self:GetTaskScenarioInstanceID(TaskStreaming.TaskID, TaskStreaming.TaskType, TaskStreaming.Index)
      local TemplateID = TaskStreaming.TemplateID
      local ScenarioType = _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
      local TableId = TemplateID
      local EscapePoints = self:GetEscapePointsFromObjectParam(InstanceId, TaskStreaming.ObjectParam)
      self.TaskStreamingScenarioConfig[InstanceId] = {
        ID = InstanceId,
        ScenarioType = ScenarioType,
        TableId = TableId,
        bHaveBarrierAtTop = ScenarioInstanceTable_D_Task and ScenarioInstanceTable_D_Task[InstanceId] and ScenarioInstanceTable_D_Task[InstanceId].bHaveBarrierAtTop,
        Position = TaskStreaming.Position,
        Rotation = TaskStreaming.Rotation,
        EscapePoints = EscapePoints,
        SecondaryTableId = tonumber(TaskStreaming.ObjectParam2)
      }
    end
  end
end

function s_Common_Scenario:ParsePOIVisibilityConfig()
  local POIVisibilityConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioPOIVisibilityConfig)
  self.DefaultPOIVisibilityConfig[_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal] = {}
  local BigWorldConfig = self.DefaultPOIVisibilityConfig[_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal]
  for _, POIVisibility in pairs(_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility) do
    if POIVisibility ~= _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.All then
      BigWorldConfig[POIVisibility] = true
    end
  end
  for k, v in pairs(BigWorldConfig) do
    self.CurrentPOIVisibility[k] = v
  end
  for _, POIVisibilityInfo in pairs(POIVisibilityConfig) do
    self.DefaultPOIVisibilityConfig[POIVisibilityInfo.ScenarioPhase] = {}
    local NewConfig = self.DefaultPOIVisibilityConfig[POIVisibilityInfo.ScenarioPhase]
    for ScenarioPOIVisibility, _ in pairs(BigWorldConfig) do
      NewConfig[ScenarioPOIVisibility] = false
    end
    if POIVisibilityInfo.VisiblePOIs then
      local bAll
      for _, VisiblePOI in pairs(POIVisibilityInfo.VisiblePOIs) do
        if VisiblePOI == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.All then
          bAll = true
          break
        end
        NewConfig[VisiblePOI] = true
      end
      if bAll then
        for ScenarioPOIVisibility, _ in pairs(BigWorldConfig) do
          NewConfig[ScenarioPOIVisibility] = true
        end
      end
    end
  end
end

function s_Common_Scenario:GetScenarioInstanceConfig(ScenarioInstanceID)
  local ScenarioInstanceConfig
  for _, v in pairs(s_Common_Scenario.ScenarioInstanceTableList) do
    if not ScenarioInstanceConfig then
      local ScenarioInstanceTable = _SP.DataManager:GetTable(v)
      if ScenarioInstanceTable then
        ScenarioInstanceConfig = ScenarioInstanceTable[ScenarioInstanceID]
      end
    end
  end
  if not ScenarioInstanceConfig then
    ScenarioInstanceConfig = self.TaskStreamingScenarioConfig[ScenarioInstanceID] or self.TaskStreamingScenarioIDs[ScenarioInstanceID]
    if not ScenarioInstanceConfig then
      self:LogDetail("No config found for ScenarioInstanceID: " .. tostring(ScenarioInstanceID), self.LogVerbosity.Warning, true)
    end
  end
  return ScenarioInstanceConfig
end

function s_Common_Scenario:GetDScenarioInstanceConfigObserve(ScenarioInstanceID, SpeakerID)
  local ScenarioInstanceTableTypes = {
    _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D,
    _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D_Task
  }
  for _, TableType in ipairs(ScenarioInstanceTableTypes) do
    local ScenarioInstanceTable = _SP.DataManager:GetTable(TableType)
    local ScenarioInstanceConfig = ScenarioInstanceTable and ScenarioInstanceTable[ScenarioInstanceID]
    if ScenarioInstanceConfig and ScenarioInstanceConfig.Observe then
      local Observe = ScenarioInstanceConfig.Observe
      for index = 1, #Observe, 3 do
        local SpeakerIndex = index
        local SubRegionIDIndex = index + 1
        local AvatarGroupIndex = index + 2
        if nil == Observe[SpeakerIndex] or nil == Observe[SubRegionIDIndex] or nil == Observe[AvatarGroupIndex] then
          break
        end
        if Observe[SpeakerIndex] == SpeakerID then
          return {
            SubRegionID = Observe[SubRegionIDIndex],
            AvatarGroupID = Observe[AvatarGroupIndex]
          }
        end
      end
    end
  end
  return nil
end

function s_Common_Scenario:CheckDuplicateScenarioInstanceID(ExtraTableTypes, bLogDetail)
  if nil == bLogDetail then
    bLogDetail = true
  end
  local IDToTableTypes = {}
  local TotalCount = 0
  
  local function CollectTableType(TableType)
    local ScenarioInstanceTable = _SP.DataManager:GetTable(TableType)
    if not ScenarioInstanceTable then
      self:LogDetail("CheckDuplicateScenarioInstanceID: table not loaded, skip: " .. tostring(TableType), self.LogVerbosity.Warning, true)
      return
    end
    for ScenarioInstanceID, _ in pairs(ScenarioInstanceTable) do
      TotalCount = TotalCount + 1
      local TableTypes = IDToTableTypes[ScenarioInstanceID]
      if nil == TableTypes then
        IDToTableTypes[ScenarioInstanceID] = {TableType}
      else
        TableTypes[#TableTypes + 1] = TableType
      end
    end
  end
  
  for _, TableType in pairs(s_Common_Scenario.ScenarioInstanceTableList) do
    CollectTableType(TableType)
  end
  for _, TableType in pairs(ExtraTableTypes or {}) do
    CollectTableType(TableType)
  end
  local DuplicateInstanceIDs = {}
  local DuplicateCount = 0
  for ScenarioInstanceID, TableTypes in pairs(IDToTableTypes) do
    if #TableTypes > 1 then
      DuplicateInstanceIDs[ScenarioInstanceID] = TableTypes
      DuplicateCount = DuplicateCount + 1
      if bLogDetail then
        self:LogDetail(string.format("Duplicate ScenarioInstanceID: %s, tables: %s", tostring(ScenarioInstanceID), table.concat(TableTypes, ", ")), self.LogVerbosity.Error, true)
      end
    end
  end
  if bLogDetail then
    self:LogDetail(string.format("CheckDuplicateScenarioInstanceID finished: duplicate=%d, total=%d", DuplicateCount, TotalCount), DuplicateCount > 0 and self.LogVerbosity.Error or self.LogVerbosity.Log, true)
  end
  return DuplicateInstanceIDs, DuplicateCount, TotalCount
end

function s_Common_Scenario:GetScenarioType(ScenarioInstanceID)
  local ScenarioInstanceConfig = self:GetScenarioInstanceConfig(ScenarioInstanceID)
  if ScenarioInstanceConfig then
    return ScenarioInstanceConfig.ScenarioType
  end
  return nil
end

function s_Common_Scenario:GetPlayerBindingSpeakerInitialWorldLocation(ScenarioInstanceID)
  local Player = self.Players and self.Players[ScenarioInstanceID]
  if not Player or not self.PlayerTemplate then
    return nil
  end
  if not Player.Status or Player.Status < self.PlayerTemplate.StatusEnum.AssetsPrepared then
    return nil
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager or not ScenarioPlayerManager.GetPlayerBindingSpeakerInitialWorldLocation then
    return nil
  end
  local bSuccess, InitialLocation = ScenarioPlayerManager:GetPlayerBindingSpeakerInitialWorldLocation(ScenarioInstanceID)
  if true ~= bSuccess or nil == InitialLocation then
    return nil
  end
  return InitialLocation
end

function s_Common_Scenario:PrepareQueueAssets(CurrentScenarioInstanceID, Stage)
  for queueID, queue in pairs(self.PrepareQueue) do
    if queue.ScenarioTypes[CurrentScenarioInstanceID] ~= nil then
      local NextScenarioIDToPrepare
      local HasScenarioToPrepare = false
      for _, ScenarioID in ipairs(queue.ScenarioIDs) do
        if queue.IsPrepared[ScenarioID] == false then
          HasScenarioToPrepare = true
          if queue.ScenarioTypes[ScenarioID] == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
            self:CheckPreparedAIsValid()
            if not self.PreparedA then
              NextScenarioIDToPrepare = ScenarioID
              break
            end
          elseif Stage == self.PlayerTemplate.StatusEnum.Playing then
            NextScenarioIDToPrepare = ScenarioID
            break
          end
        end
      end
      if NextScenarioIDToPrepare then
        local PlayerParams = s_Common_Scenario.GetPlayerParams()
        PlayerParams.ScenarioInstanceID = NextScenarioIDToPrepare
        PlayerParams.IsAutoPlay = false
        local IsPrepareCPPAssets = queue.IsPrepareCPPAssets
        if not IsPrepareCPPAssets or nil == IsPrepareCPPAssets[NextScenarioIDToPrepare] then
          self:_InternalPrepareAssets(PlayerParams, true)
        else
          self:_InternalPrepareAssets(PlayerParams, IsPrepareCPPAssets[NextScenarioIDToPrepare])
        end
      end
      if not HasScenarioToPrepare then
        self.PrepareQueue[queueID] = nil
        local TaskIdToClear = queue.TaskId
        if TaskIdToClear then
          self.TaskId2PrepareQueueId[TaskIdToClear] = nil
        end
      end
    end
  end
end

function s_Common_Scenario:SetQueueAssetsPrepared(PreparedScenarioID)
  for _, Queue in pairs(self.PrepareQueue) do
    if Queue.ScenarioTypes[PreparedScenarioID] ~= nil then
      Queue.IsPrepared[PreparedScenarioID] = true
    end
  end
end

function s_Common_Scenario:IsQueueScenarioID(ScenarioID)
  for _, Queue in pairs(self.PrepareQueue) do
    if Queue.ScenarioTypes[ScenarioID] ~= nil then
      return true
    end
  end
  return false
end

function s_Common_Scenario:PrepareTaskScenario(TaskType, TaskIdInTaskType, ScenarioID, bPrepareCPPAssets)
  local TaskId = TaskIdInTaskType * 1000 + TaskType
  self:LogDetail(string.format("s_Common_Scenario:PrepareTaskScenario: TaskId %d ScenarioID %d", TaskId, ScenarioID))
  if not self.TaskId2PrepareQueueId[TaskId] then
    self.QueueCounter = self.QueueCounter + 1
    local queueID = self.QueueCounter
    self.TaskId2PrepareQueueId[TaskId] = queueID
    self.PrepareQueue[queueID] = {
      ScenarioIDs = {ScenarioID},
      ScenarioTypes = {
        [ScenarioID] = self:GetScenarioType(ScenarioID)
      },
      IsPrepared = {
        [ScenarioID] = false
      },
      IsPrepareCPPAssets = {
        [ScenarioID] = bPrepareCPPAssets
      },
      TaskId = TaskId
    }
    self:StartPreparingQueue(queueID, not bPrepareCPPAssets)
  else
    local QueueID = self.TaskId2PrepareQueueId[TaskId]
    if self.PrepareQueue[QueueID] and self.PrepareQueue[QueueID].ScenarioIDs and self.PrepareQueue[QueueID].ScenarioTypes[ScenarioID] == nil then
      local ScenarioIDs = self.PrepareQueue[QueueID].ScenarioIDs
      table.insert(ScenarioIDs, ScenarioID)
      local ScenarioTypes = self.PrepareQueue[QueueID].ScenarioTypes
      ScenarioTypes[ScenarioID] = self:GetScenarioType(ScenarioID)
      local IsPrepared = self.PrepareQueue[QueueID].IsPrepared
      IsPrepared[ScenarioID] = false
      local IsPrepareCPPAssets = self.PrepareQueue[QueueID].IsPrepareCPPAssets
      IsPrepareCPPAssets[ScenarioID] = bPrepareCPPAssets
      local PrepareQueueIsPrepared = _SP.SPUtil.print_r_dump(self.PrepareQueue[QueueID].IsPrepared)
      local PrepareQueueScenarioIDs = _SP.SPUtil.print_r_dump(self.PrepareQueue[QueueID].ScenarioIDs)
      self:LogDetail(string.format("s_Common_Scenario:PrepareTaskScenario: PrepareQueueContent IsPrepared %s ScenarioIDs %s", PrepareQueueIsPrepared, PrepareQueueScenarioIDs))
    else
      self:LogDetail("s_Common_Scenario:PrepareTaskScenario: PrepareQueue TaskId not found: " .. TaskId)
    end
    self.MultiCastDelegate_OnScenarioAssetsPrepared:Broadcast(ScenarioID)
  end
end

function s_Common_Scenario:PrepareTaskScenarios(TaskType, TaskIdInTaskType, ScenarioIDs, bPrepareCPPAssets)
  local TaskId = TaskIdInTaskType * 1000 + TaskType
  if not self.TaskId2PrepareQueueId[TaskId] then
    self.QueueCounter = self.QueueCounter + 1
    local QueueID = self.QueueCounter
    self.TaskId2PrepareQueueId[TaskId] = QueueID
    self.PrepareQueue[QueueID] = {
      ScenarioIDs = ScenarioIDs,
      ScenarioTypes = {},
      IsPrepared = {},
      TaskId = TaskId
    }
    for _, ScenarioID in ipairs(ScenarioIDs) do
      self.PrepareQueue[QueueID].ScenarioTypes[ScenarioID] = self:GetScenarioType(ScenarioID)
      self.PrepareQueue[QueueID].IsPrepared[ScenarioID] = false
      self.PrepareQueue[QueueID].IsPrepareCPPAssets[ScenarioID] = bPrepareCPPAssets
    end
    local PrepareQueueIsPrepared = _SP.SPUtil.print_r_dump(self.PrepareQueue[QueueID].IsPrepared)
    local PrepareQueueScenarioIDs = _SP.SPUtil.print_r_dump(self.PrepareQueue[QueueID].ScenarioIDs)
    self:LogDetail(string.format("s_Common_Scenario:PrepareTaskScenario: PrepareQueueContent IsPrepared %s ScenarioIDs %s", PrepareQueueIsPrepared, PrepareQueueScenarioIDs))
    self:StartPreparingQueue(QueueID)
  end
end

function s_Common_Scenario:OnTaskFailed(TaskType, TaskIdInTaskType)
  self:ClearPrepareTaskScenario(TaskType, TaskIdInTaskType)
end

function s_Common_Scenario:ClearPrepareTaskScenario(TaskType, TaskIdInTaskType)
  local TaskId = TaskIdInTaskType * 1000 + TaskType
  self:LogDetail(string.format("s_Common_Scenario:ClearPrepareTaskScenario: TaskId %d", TaskId))
  if self.TaskId2PrepareQueueId[TaskId] then
    local QueueID = self.TaskId2PrepareQueueId[TaskId]
    if self.PrepareQueue[QueueID] then
      self.PrepareQueue[QueueID] = nil
    else
      self:LogDetail("s_Common_Scenario:ClearPrepareTaskScenario: queue not exist")
    end
    self.TaskId2PrepareQueueId[TaskId] = nil
  end
end

function s_Common_Scenario:CreatePrepareQueue(ScenarioIDs)
  self.QueueCounter = self.QueueCounter + 1
  local queueID = self.QueueCounter
  local ScenarioTypes = {}
  local IsPrepared = {}
  for _, ScenarioID in ipairs(ScenarioIDs) do
    ScenarioTypes[ScenarioID] = self:GetScenarioType(ScenarioID)
    IsPrepared[ScenarioID] = false
  end
  self.PrepareQueue[queueID] = {
    ScenarioIDs = ScenarioIDs,
    ScenarioTypes = ScenarioTypes,
    IsPrepared = IsPrepared
  }
  self:StartPreparingQueue(queueID)
  return queueID
end

function s_Common_Scenario:StartPreparingQueue(queueID, bNotPrepareCPPAssets)
  local queue = self.PrepareQueue[queueID]
  if not queue or 0 == #queue.ScenarioIDs then
    self.PrepareQueue[queueID] = nil
    return
  end
  local ScenarioID = queue.ScenarioIDs[1]
  local PlayerParams = s_Common_Scenario.GetPlayerParams()
  PlayerParams.ScenarioInstanceID = ScenarioID
  PlayerParams.IsAutoPlay = false
  self:_InternalPrepareAssets(PlayerParams, not bNotPrepareCPPAssets)
end

function s_Common_Scenario:AddToPrepareQueue(queueID, ScenarioID)
  local queue = self.PrepareQueue[queueID]
  if not queue then
    self:LogDetail("Scenario:Prepare queue not found: " .. queueID, self.LogVerbosity.Warning)
    return false
  end
  table.insert(queue.ScenarioIDs, ScenarioID)
  self:LogDetail("Scenario:Added ScenarioID " .. ScenarioID .. " to PrepareQueue " .. queueID)
  return true
end

function s_Common_Scenario:GetDPlayer(InitData)
  local DPlayer = next(self.DPool)
  if not DPlayer then
    local PlayerTemplate = self:GetPlayerTemplate(_SP.DataManager.DataEnumTypeConfig.ScenarioType.D)
    DPlayer = PlayerTemplate.New(InitData)
  else
    DPlayer:OnConstruct(InitData)
    self.DPool[DPlayer] = nil
    self.DPoolNum = self.DPoolNum - 1
  end
  return DPlayer
end

function s_Common_Scenario:RecycleDPlayer(DPlayer)
  if not DPlayer or not DPlayer.RecycleSelf then
    return
  end
  DPlayer:RecycleSelf()
  self.DPool[DPlayer] = true
  self.DPoolNum = self.DPoolNum + 1
end

function s_Common_Scenario:PrepareAssets(PlayerParams)
  if not PlayerParams then
    self:LogDetail("s_Common_Scenario:PrepareAssets: No PlayerParams", self.LogVerbosity.Warning)
    return
  end
  local ScenarioInstanceID = PlayerParams.ScenarioInstanceID
  if nil == ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:PrepareAssets: No ScenarioInstanceID", self.LogVerbosity.Warning)
    return
  end
  local ScenarioType = self:GetScenarioType(ScenarioInstanceID)
  if nil == ScenarioType then
    self:LogDetail("s_Common_Scenario:PrepareAssets: No ScenarioType", self.LogVerbosity.Warning)
    return
  end
  if not bEnableMemoryStat then
    self:_InternalPrepareAssets(PlayerParams, false, ScenarioType, PlayerParams.bPrepareCPPAssets)
    return
  end
  if not self.PrepareManager:AddPrepare(ScenarioType, PlayerParams) then
    self.MultiCastDelegate_OnScenarioAssetsPrepared:Broadcast(ScenarioInstanceID)
  end
end

function s_Common_Scenario:CheckPreparedAIsValid()
  local PreparedAPlayer = self.PreparedA and self.Players[self.PreparedA]
  if not PreparedAPlayer or self.OnlyPlayingPlayer == PreparedAPlayer or PreparedAPlayer.Status >= self.PlayerTemplate.StatusEnum.Playing then
    self.PreparedA = nil
    return false
  end
  return true
end

function s_Common_Scenario:_InternalPrepareAssets(PlayerParams, bInternalCall, ScenarioType, bPrepareCPPAssets)
  if not PlayerParams or type(PlayerParams) ~= "table" then
    self:LogDetail("s_Common_Scenario:PrepareAssets: No PlayerParams", self.LogVerbosity.Warning)
    return
  end
  local ScenarioInstanceID = PlayerParams.ScenarioInstanceID
  if nil == ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:PrepareAssets: No ScenarioInstanceID", self.LogVerbosity.Warning)
    return
  end
  
  local function Guard()
    self.MultiCastDelegate_OnScenarioAssetsPrepared:Broadcast(ScenarioInstanceID)
  end
  
  ScenarioType = ScenarioType or self:GetScenarioType(ScenarioInstanceID)
  local EnableLog = self.ParentSubModule.bEnableDebug or nil ~= ScenarioType and ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
  if EnableLog then
  end
  local bNotBidWorld = _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.BigWorld
  PlayerParams.bPrepareCPPAssets = bPrepareCPPAssets or bInternalCall or bNotBidWorld or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
  self:_ProcessCommonScenarioPlayerParams(ScenarioInstanceID, ScenarioType, PlayerParams, false)
  local IsAutoPlay = PlayerParams.IsAutoPlay
  if nil == IsAutoPlay then
    IsAutoPlay = false
  end
  if PlayerParams.WithBlackBoard then
    if self.OnlyPlayingPlayer then
      self:LogDetail("Scenario Status: current OnlyPlayingPlayer " .. self.OnlyPlayingPlayer.ScenarioInstanceID .. " can not pull up black board " .. ScenarioInstanceID)
      PlayerParams.WithBlackBoard = false
    elseif self.BlackPreparePlayer then
      self:LogDetail("Scenario Status: current BlackPreparePlayer " .. self.BlackPreparePlayer.ScenarioInstanceID .. " can not pull up black board " .. ScenarioInstanceID)
      PlayerParams.WithBlackBoard = false
    end
  end
  local WithBlackBoard = PlayerParams.WithBlackBoard
  if nil == WithBlackBoard then
    WithBlackBoard = false
  end
  local Player
  if not self.Players[ScenarioInstanceID] then
    if not ScenarioType then
      self:LogDetail("s_Common_Scenario:PrepareAssets: No ScenarioType for ScenarioInstanceID: " .. ScenarioInstanceID, self.LogVerbosity.Warning)
      Guard()
      return
    end
    if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
      self:CheckPreparedAIsValid()
      if not IsAutoPlay and PlayerParams.bPrepareCPPAssets then
        if not self.PreparedA then
          self.PreparedA = ScenarioInstanceID
        elseif self.PreparedA ~= ScenarioInstanceID then
          self:LogDetail("s_Common_Scenario:PrepareAssets: cur PreparedAPlayer: " .. tostring(self.PreparedA))
          Guard()
          return
        end
      end
    end
    PlayerParams.ScenarioInstanceID = ScenarioInstanceID
    PlayerParams.ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
    PlayerParams.ScenarioType = ScenarioType
    PlayerParams.IsAutoPlay = IsAutoPlay
    PlayerParams.PlayNodeCallbacks = self.PlayScenarioCallbacks[ScenarioInstanceID]
    PlayerParams.PlayEndWithNodeHistoryCallback = self.PlayEndWithNodeHistoryCallbacks[ScenarioInstanceID]
    if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      Player = self:GetDPlayer(PlayerParams)
    else
      local PlayerTemplate = self:GetPlayerTemplate(ScenarioType)
      Player = PlayerTemplate.New(PlayerParams)
    end
    self.Players[ScenarioInstanceID] = Player
    if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      self.PendingAddDPlayers[ScenarioInstanceID] = Player
    else
      self.PendingAddNotDPlayers[ScenarioInstanceID] = Player
    end
  else
    Player = self.Players[ScenarioInstanceID]
    local NewPlayerParams = Player.PlayerParams
    for K, V in pairs(PlayerParams) do
      NewPlayerParams[K] = V
    end
    Player:SetPlayerParams(NewPlayerParams)
  end
  if not Player or not Player.Status then
    self:LogDetail("Scenario:PrepareAssets: No Valid Player", self.LogVerbosity.Log, true)
    return
  end
  if WithBlackBoard and not self.BlackPreparePlayer then
    self:_StartScenarioBlackBoard(self.PrepareBlackBoardFadeInTime, nil, "s_Common_Scenario")
    if self.PrepareBlackBoardFadeInTime >= 0 then
      self.BlackBoardTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
      self.BlackBoardTimer:Bind(self, self.BlackBoardTimerEnd)
      self.BlackBoardTimer:Start(false, self.PrepareBlackBoardFadeInTime)
      self.AlreadyBlack = false
    else
      self.AlreadyBlack = true
      self.bBlackBoardFullBlack = true
    end
    self:LogDetail(string.format("ScenarioBlackBoard: %d BlackIn %f Because Of Assets not Prepared", ScenarioInstanceID, self.PrepareBlackBoardFadeInTime))
    self.BlackPreparePlayer = Player
  end
  if Player.Status == self.PlayerTemplate.StatusEnum.None then
    self:LogDetail("s_Common_Scenario:PrepareAssetsLua: None Status Player" .. ScenarioInstanceID)
  elseif Player.Status == self.PlayerTemplate.StatusEnum.Instanced or Player.Status == self.PlayerTemplate.StatusEnum.UnLoadAssets then
    Player:PrepareAssets()
  elseif Player.Status == self.PlayerTemplate.StatusEnum.AssetsLoadingLua then
    self:LogDetail("s_Common_Scenario:PrepareAssetsLua: Lua Already is Loading " .. ScenarioInstanceID)
    if Player.bLuaAssetsPrepared then
      if PlayerParams.bPrepareCPPAssets then
        if EnableLog then
          self:LogDetail("s_Common_Scenario:PrepareAssetsLua: Continue Load CPP " .. ScenarioInstanceID)
        end
        Player:PrepareAssets()
      else
        Guard()
      end
    end
  elseif Player.Status == self.PlayerTemplate.StatusEnum.AssetsLoadingCPP then
    self:LogDetail("s_Common_Scenario:PrepareAssetsLua: CPP Already is Loading " .. ScenarioInstanceID)
  else
    Guard()
    if Player.Status == self.PlayerTemplate.StatusEnum.AssetsPrepared then
      if IsAutoPlay then
        self:LogDetail("s_Common_Scenario:PrepareAssets: AssetsPrepared and AutoPlay: " .. ScenarioInstanceID)
        Player.IsAutoPlay = IsAutoPlay
        if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
          self.DPlayerManager:Play(ScenarioInstanceID)
        else
          self:Play(ScenarioInstanceID)
        end
      end
    else
      self:LogDetail(string.format(" s_Common_Scenario:PrepareAssets: ScenarioInstanceID: %d, Exception Status: %d", ScenarioInstanceID, Player.Status))
    end
  end
  if PlayerParams.bPrepareCPPAssets then
    self:SetQueueAssetsPrepared(ScenarioInstanceID)
  end
  if bInternalCall then
    self.PrepareManager:EmplaceSlot(ScenarioType, ScenarioInstanceID)
  end
end

function s_Common_Scenario:_StartScenarioBlackBoard(duration, transitionStyleID, tag)
  self:_EndScenarioBlackBoard(0, "Scenario:ReplaceBlackBoard")
  self.ScenarioBlackBoardTransitionID = _SP.UIManager:StartTransition(transitionStyleID or 1, duration, tag or "s_Common_Scenario")
end

function s_Common_Scenario:_EndScenarioBlackBoard(duration, tag)
  if not self.ScenarioBlackBoardTransitionID then
    return
  end
  _SP.UIManager:EndTransition(self.ScenarioBlackBoardTransitionID, duration, tag or "s_Common_Scenario:EndBlackBoard")
  self.ScenarioBlackBoardTransitionID = nil
end

function s_Common_Scenario:BlackBoardTimerEnd()
  self.AlreadyBlack = true
  self.bBlackBoardFullBlack = true
  self:LogDetail("Scenario :BlackBoardTimerEnd AlreadyBlack true ")
  if self.BlackPreparePlayer and self.BlackPreparePlayer.Status >= self.PlayerTemplate.StatusEnum.AssetsPrepared then
    self:_EndScenarioBlackBoard(self.PrepareBlackBoardFadeOutTime, "s_Common_Scenario:BlackBoardTimerEnd")
    self.BlackPreparePlayer = nil
    self.bBlackBoardFullBlack = false
  end
end

function s_Common_Scenario:CPPCallBack_OnScenarioAssetsPrepareError(ScenarioInstanceID)
  if self.LightWeightCurrentID == ScenarioInstanceID then
    self.LightWeightCurrentID = nil
    if self.LightWeightQueue and self.LightWeightQueue[1] == ScenarioInstanceID then
      table.remove(self.LightWeightQueue, 1)
    end
    self:LightWeightPlayQueue()
  elseif self:IsLightWeightPlayingID(ScenarioInstanceID) and self.LightWeightCurrentID == nil and (not self.LightWeightQueue or 0 == #self.LightWeightQueue) then
    self:_FinishLightWeightPlay()
  end
  local Msg = self:GetScenarioPlayerManager():GetScenarioErrorMsg(ScenarioInstanceID)
  if nil == Msg then
    return
  end
  self:LogDetail(string.format("s_Common_Scenario:CPPCallBack_OnScenarioAssetsPrepare: Msg: %s", Msg), self.LogVerbosity.Log, true, ScenarioInstanceID)
  self:PrepareBlackFadeOut(ScenarioInstanceID)
end

function s_Common_Scenario:CPPCallBack_OnScenarioAssetsPrepared(ScenarioInstanceID)
  self:LogDetail("s_Common_Scenario:CPPCallBack_OnScenarioAssetsPrepared" .. ScenarioInstanceID, self.LogVerbosity.Log, false, ScenarioInstanceID)
  if self.Players[ScenarioInstanceID] and self.Players[ScenarioInstanceID].Status == self.PlayerTemplate.StatusEnum.AssetsLoadingCPP and self.Players[ScenarioInstanceID].bLuaAssetsPrepared then
    self.Players[ScenarioInstanceID]:OnAssetsPrepared()
    self.MultiCastDelegate_OnScenarioAssetsPrepared:Broadcast(ScenarioInstanceID)
    if self.PlayQueue and #self.PlayQueue > 0 and self.PlayQueue[1] == ScenarioInstanceID then
      self:PlayScenarioQueue()
      return
    end
    if self.Players[ScenarioInstanceID].IsAutoPlay then
      self:Play(ScenarioInstanceID)
    end
    if self.LightWeightCurrentID == ScenarioInstanceID then
      self:_PrepareNextLightWeight()
    end
    self:PrepareBlackFadeOut(ScenarioInstanceID)
  else
    local Status = self.Players[ScenarioInstanceID] ~= nil and self.Players[ScenarioInstanceID].Status or "No Player"
    local bLuaAssetsPrepared = self.Players[ScenarioInstanceID] ~= nil and self.Players[ScenarioInstanceID].bLuaAssetsPrepared or false
    self:LogDetail(string.format("s_Common_Scenario:CPPCallBack_OnScenarioAssetsPrepared: ScenarioInstanceID: %d, Status: %s, bLuaAssetsPrepared: %s", ScenarioInstanceID, tostring(Status), tostring(bLuaAssetsPrepared)))
  end
end

function s_Common_Scenario:PlayList(ScenarioInstanceIDs, Luaobject, Callback)
  if not ScenarioInstanceIDs or 0 == #ScenarioInstanceIDs then
    self:LogDetail("AutoPlayList: No ScenarioInstanceIDs provided", self.LogVerbosity.Warning)
    return false
  end
  if Luaobject or Callback then
    self:AddPlayListOverCallback(Luaobject, Callback)
  end
  self:AddPlayList(ScenarioInstanceIDs)
  self:PlayScenarioQueue()
  return true
end

function s_Common_Scenario:GetCurrentPlayIDInQueue()
  if self.PlayQueue then
    return self.PlayQueue[1]
  end
  return nil
end

function s_Common_Scenario:IsLastScenarioInQueue(ScenarioInstanceID)
  if self.PlayQueue and 1 == #self.PlayQueue then
    return self.PlayQueue[1] == ScenarioInstanceID
  end
  return false
end

function s_Common_Scenario:PlayScenarioQueue()
  if self.bClearing then
    self:LogDetail("s_Common_Scenario:PlayScenarioQueue when clearing")
    return
  end
  self:LogDetail("s_Common_Scenario:PlayScenarioQueue: PlayQueue: " .. table.concat(self.PlayQueue, ", "))
  if self.OnlyPlayingPlayer ~= nil then
    self:LogDetail("s_Common_Scenario:PlayScenarioQueue when playing exclusive player.")
    return
  end
  if not self.PlayQueue or 0 == #self.PlayQueue then
    self:LogDetail("PlayScenarioQueue: All scenarios played")
    if self.bLightWeightPlaying and not self.bInGameplaySystemControl then
      self:BroadcastScenarioQueueFinish()
    elseif self.bInGameplaySystemControl then
      self.bPendingBroadcastScenarioQueueFinish = true
    else
      self:BroadcastScenarioQueueFinish()
    end
    self.PlayQueue = nil
    self.OnlyPlayingState = self.OnlyPlayingStateEnum.Waiting
    if self:_IsLightWeightFinished() then
      self:_CleanupLightWeightPlayState()
    end
    if -1 ~= self.PendingScenarioInstanceIdF then
      self:LogDetail("s_Common_Scenario:PlayScenarioQueue: Play F Class Scenario: " .. self.PendingScenarioInstanceIdF)
      local Params = self:GetPlayerParams()
      Params.ScenarioInstanceIDs = {
        self.PendingScenarioInstanceIdF
      }
      self:ControllerPlay(Params)
      self.PendingScenarioInstanceIdF = -1
    end
    return
  end
  self:PlayAndPrepareNext()
end

function s_Common_Scenario:BroadcastScenarioQueueFinish()
  self:LogDetail(string.format("s_Common_Scenario:BroadcastScenarioQueueFinish bLightWeightPlaying=%s,bInGameplaySystemControl = %s", self.bLightWeightPlaying, self.bInGameplaySystemControl))
  if self.Delegate_OnScenarioListPlayOver then
    self.Delegate_OnScenarioListPlayOver:Broadcast()
    for BindID, _ in pairs(self.OnScenarioListPlayOverBindIDs) do
      self.Delegate_OnScenarioListPlayOver:UnRegister(BindID)
      self.OnScenarioListPlayOverBindIDs[BindID] = nil
    end
  end
end

function s_Common_Scenario:PlayAndPrepareNext()
  if not self.PlayQueue then
    self:LogDetail("s_Common_Scenario:PlayAndPrepareNext: All scenarios played")
    return
  end
  local ScenarioInstanceID = self.PlayQueue[1]
  if self:CheckConstructFailurePlayer(ScenarioInstanceID) then
    return
  end
  if ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:PlayAndPrepareNext: Play Next Scenario: " .. ScenarioInstanceID)
    self:Play(ScenarioInstanceID)
  end
  self:PrepareNext()
end

function s_Common_Scenario:PrepareNext()
  if not self.PlayQueue then
    self:LogDetail("s_Common_Scenario:PrepareNext: All scenarios played")
    return
  end
  local NextScenarioID = self.PlayQueue[2]
  if NextScenarioID and not self.Players[NextScenarioID] then
    self:LogDetail("s_Common_Scenario:PrepareNext: Prepare Assets for Next Scenario: " .. NextScenarioID)
    local PlayerParams = s_Common_Scenario.GetPlayerParams()
    PlayerParams.ScenarioInstanceID = NextScenarioID
    PlayerParams.IsAutoPlay = false
    self:_InternalPrepareAssets(PlayerParams, true)
  end
end

function s_Common_Scenario:Play(ScenarioInstanceID)
  self:LogDetail("ScenarioLog " .. "Scenario Try Play " .. ScenarioInstanceID, self.LogVerbosity.Log, false, ScenarioInstanceID)
  if self.bClearing then
    self:LogDetail("s_Common_Scenario:Play when clearing")
    return
  end
  if self.Players[ScenarioInstanceID] and self.Players[ScenarioInstanceID].Status == self.PlayerTemplate.StatusEnum.TransitionIn then
    self:LogDetail(string.format("Scenario Status Exception, Player Status TransitionIn, ScenarioInstanceID: %d", ScenarioInstanceID))
  elseif self.Players[ScenarioInstanceID] and self.Players[ScenarioInstanceID].Status == self.PlayerTemplate.StatusEnum.Playing then
    self:LogDetail(string.format("Scenario Status Exception, Player Status Playing, ScenarioInstanceID: %d", ScenarioInstanceID))
  elseif self.Players[ScenarioInstanceID] and self.Players[ScenarioInstanceID].Status == self.PlayerTemplate.StatusEnum.AssetsPrepared then
    self:LogDetail("s_Common_Scenario:Play: AssetsPrepared, Play Directly: " .. ScenarioInstanceID, nil, nil, ScenarioInstanceID)
    local ScenarioType = self.Players[ScenarioInstanceID].ScenarioType
    if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
      self.OnlyPlayingState = self.OnlyPlayingStateEnum.Playing
      if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
        local Player = self.Players[ScenarioInstanceID]
        Player.bReopenStartPlayback = self:IsCScenarioPlayed(ScenarioInstanceID)
        self:MarkCScenarioPlayed(ScenarioInstanceID)
      end
      self.OnlyPlayerManager:Play(ScenarioInstanceID)
      self:AddSetIgnoreCameraTrace(ScenarioInstanceID, ScenarioType)
    elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      self.DPlayerManager:Play(ScenarioInstanceID)
    elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
      self.OnlyFPlayerManager:Play(ScenarioInstanceID, self:IsLightWeightPlayingID(ScenarioInstanceID))
    else
      self.Players[ScenarioInstanceID]:Play()
    end
    self:PrepareQueueAssets(ScenarioInstanceID, self.PlayerTemplate.StatusEnum.Playing)
  else
    local bWithBlackBoard = self:IsWithBlackBoardDefault(ScenarioInstanceID)
    local PlayerParams = s_Common_Scenario.GetPlayerParams()
    PlayerParams.ScenarioInstanceID = ScenarioInstanceID
    PlayerParams.WithBlackBoard = bWithBlackBoard
    self:LogDetail(string.format("Scenario Status Exception, Player Not Prepared, ScenarioInstanceID: %d, bWithBlackBoard: %s", ScenarioInstanceID, bWithBlackBoard and "true" or "false"))
    self:PrepareAndPlay(PlayerParams)
  end
end

function s_Common_Scenario:IsWithBlackBoardDefault(ScenarioInstanceID)
  local ScenarioType = self:GetScenarioType(ScenarioInstanceID)
  if (ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C) and not self.OnlyPlayingPlayer and not self.BlackPreparePlayer and not self.bGameplaySystemBlack then
    return true
  end
  return false
end

function s_Common_Scenario:PrepareBlackFadeOut(ScenarioInstanceID)
  if self.BlackPreparePlayer and self.BlackPreparePlayer.ScenarioInstanceID == ScenarioInstanceID and self.AlreadyBlack then
    self:LogDetail("Scenario :OnlyBlackPreparePlayer PrepareBlackFadeOut")
    self:_EndScenarioBlackBoard(self.PrepareBlackBoardFadeOutTime, "s_Common_Scenario:PrepareBlackFadeOut")
    self.BlackPreparePlayer = nil
    self.bBlackBoardFullBlack = false
  end
end

function s_Common_Scenario:BroadcastScenarioBlackFadeOut()
  if not self.BlackFadeOutScenarioInstanceID then
    return
  end
  self.MultiCastDelegate_OnScenarioBlackFadeOut:Broadcast(self.BlackFadeOutScenarioInstanceID)
  self.BlackFadeOutScenarioInstanceID = nil
end

function s_Common_Scenario:TryStartBlackFadeOut(Player)
  if self.OnlyPlayingPlayer and self.OnlyPlayingPlayer == Player then
    self.BlackFadeOutScenarioInstanceID = Player.ScenarioInstanceID
    if self.bInGameplaySystemControl and self.PlayQueue and 1 == #self.PlayQueue and self.GameplaySystemHandle then
      self.GameplaySystemHandle:TryExit()
      return true
    end
    if self.OnlyPlayingPlayer.BlackFadeOutTime and type(self.OnlyPlayingPlayer.BlackFadeOutTime) == "table" and 3 == #self.OnlyPlayingPlayer.BlackFadeOutTime then
      self.BlackTimeList = self.OnlyPlayingPlayer.BlackFadeOutTime
      self:StartBlackBoardSequentialTimers(Player.ScenarioInstanceID, self.OnlyPlayingPlayer.bVideoUIForceTopLayer)
      return true
    end
    self:BroadcastScenarioBlackFadeOut()
  end
  return false
end

function s_Common_Scenario:StartBlackBoardSequentialTimers(ScenarioInstanceID, bVideoUIForceTopLayer)
  self:LogDetail(string.format("============>Scenario %d StartBlackBoardSequentialTimers", ScenarioInstanceID))
  local fadeInTime = 0.0
  if self.bBlackBoardNoBlack or not self.bBlackBoardFullBlack and not self.BlackPreparePlayer then
    if 0 == self.BlackTimeList[1] and 0 == self.BlackTimeList[2] and 0 == self.BlackTimeList[3] then
      self.bBlackBoardNoBlack = true
      self:LogDetail(string.format("============>StartBlackBoardSequentialTimers skip %d", ScenarioInstanceID))
    else
      self:_StartScenarioBlackBoard(self.BlackTimeList[1], bVideoUIForceTopLayer and 6 or 1, bVideoUIForceTopLayer and "GachaCeremony" or "s_Common_Scenario")
      self.bBlackBoardNoBlack = false
    end
    fadeInTime = self.BlackTimeList[1]
  else
    fadeInTime = 0.01
    self.bBlackBoardNoBlack = false
  end
  self.BlackPreparePlayer = nil
  if fadeInTime > 0 then
    self.BlackBoardTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
    self.BlackBoardTimer:Bind(self, self.OnFadeInEnd, ScenarioInstanceID)
    self.BlackBoardTimer:Start(false, fadeInTime)
  else
    self:OnFadeInEnd(ScenarioInstanceID)
  end
end

function s_Common_Scenario:OnFadeInEnd(ScenarioInstanceID)
  self:LogDetail(string.format("============>Scenario %d OnFadeInEnd", ScenarioInstanceID))
  self.bBlackBoardFullBlack = true
  self.BlackBoardTimer = nil
  if not self.OnlyPlayingPlayer or self.OnlyPlayingPlayer.ScenarioInstanceID ~= ScenarioInstanceID or self.OnlyPlayingPlayer.Status == self.PlayerTemplate.StatusEnum.AssetsPrepared then
  elseif self.OnlyPlayingPlayer.Status == self.PlayerTemplate.StatusEnum.Playing or self.OnlyPlayingPlayer.Status == self.PlayerTemplate.StatusEnum.TransitionOut then
    if self.OnlyPlayingPlayer.bStopExit then
      self.OnlyPlayingPlayer:Stop()
    end
    self.OnlyPlayingPlayer:Exit()
  else
    self:LogDetail(string.format("s_Common_Scenario:OnFadeInEnd: ScenarioInstanceID: %d, Exception Status: %d", self.OnlyPlayingPlayer.ScenarioInstanceID, self.OnlyPlayingPlayer.Status), self.LogVerbosity.Warning)
  end
  if not self.bBlackBoardNoBlack then
    self:ManualScriptGC()
  end
  if not self.BlackBoardTimer then
    local fadeLoopTime = self.BlackTimeList and self.BlackTimeList[2] or 0
    if fadeLoopTime > 0 then
      self.BlackBoardTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
      self.BlackBoardTimer:Bind(self, self.OnFadeLoopEnd, ScenarioInstanceID)
      self.BlackBoardTimer:Start(false, fadeLoopTime)
    else
      self:OnFadeLoopEnd(ScenarioInstanceID)
    end
  else
    self:BroadcastScenarioBlackFadeOut()
    if self.OnlyPlayingPlayer and self.OnlyPlayingPlayer.ScenarioInstanceID == ScenarioInstanceID and self.OnlyPlayingPlayer.Status == self.PlayerTemplate.StatusEnum.AssetsPrepared then
      self:LogDetail(string.format("s_Common_Scenario:OnFadeInEnd UnExpect New BlackBoard, Force Play Scenario %d", self.OnlyPlayingPlayer.ScenarioInstanceID))
      self.OnlyPlayingPlayer:Play()
    end
    self:LogDetail(string.format("============>Scenario %d Cancel Previous FadeLoop, because of New BlackBoard", ScenarioInstanceID))
  end
end

function s_Common_Scenario:OnFadeLoopEnd(ScenarioInstanceID)
  self:LogDetail(string.format("============>Scenario %d OnFadeLoopEnd", ScenarioInstanceID))
  self:BroadcastScenarioBlackFadeOut()
  if self.OnlyPlayingPlayer then
    if self.OnlyPlayingPlayer.Status == self.PlayerTemplate.StatusEnum.AssetsPrepared then
      self.OnlyPlayingPlayer:Play()
    end
  else
    self:LogDetail("\229\137\167\230\131\133\229\183\178\232\162\171\229\141\184\232\189\189: OnlyPlayingPlayer: nil, ScenarioInstanceID: " .. ScenarioInstanceID, self.LogVerbosity.Warning)
  end
  local fadeOutTime = self.BlackTimeList and self.BlackTimeList[3] or 0
  self:_EndScenarioBlackBoard(fadeOutTime, "s_Common_Scenario:OnFadeLoopEnd")
  self.bBlackBoardFullBlack = false
  if fadeOutTime > 0 then
    self.BlackBoardTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
    self.BlackBoardTimer:Bind(self, self.OnFadeOutEnd, ScenarioInstanceID)
    self.BlackBoardTimer:Start(false, fadeOutTime)
  else
    self:OnFadeOutEnd(ScenarioInstanceID)
  end
end

function s_Common_Scenario:OnFadeOutEnd(ScenarioInstanceID)
  self:LogDetail(string.format("============>Scenario %d OnFadeOutEnd", ScenarioInstanceID))
end

function s_Common_Scenario:OnFFadeOutEnd()
  if self.OnlyPlayingPlayerF then
    if self.OnlyPlayingPlayerF.Status == self.PlayerTemplate.StatusEnum.Exit then
      self:OnRealPlayerEnd(self.OnlyPlayingPlayerF.ScenarioInstanceID)
    else
      self:LogDetail(string.format("s_Common_Scenario:OnFFadeOutEnd: ScenarioInstanceID: %d, Exception Status: %d", self.OnlyPlayingPlayerF.ScenarioInstanceID, self.OnlyPlayingPlayerF.Status), self.LogVerbosity.Warning)
    end
  end
end

function s_Common_Scenario:StopCurrent()
  if not self.OnlyPlayingPlayer then
    self:LogDetail("Scenario error,OnlyPlayingPlayer no exist ")
    return
  end
  self.OnlyPlayingPlayer:StopExit()
end

function s_Common_Scenario:DTypeStartToEscape()
  self.DPlayerManager:StartToEscape()
end

function s_Common_Scenario:DTypeRestartOutFight()
  self.DPlayerManager:RestartOutFight()
end

function s_Common_Scenario:DTypeHideInScenarioState(bInstantly)
  self:LogDetail(string.format("s_Common_Scenario:DTypeHideInScenarioState bInstantly: %s", bInstantly and "True" or "False"))
  self.DPlayerManager:HideInScenarioState(bInstantly)
end

function s_Common_Scenario:DTypeShowOutScenarioState(bInstantly)
  self:LogDetail(string.format("s_Common_Scenario:DTypeShowOutScenarioState bInstantly: %s", bInstantly and "True" or "False"))
  self.DPlayerManager:ShowOutScenarioState(bInstantly)
end

function s_Common_Scenario:OnPlayerEnd(ScenarioInstanceID)
  local Player = self.Players[ScenarioInstanceID]
  if not Player then
    self:LogDetail("s_Common_Scenario:OnPlayerEnd Player not exist")
    return
  end
  if Player:EnableLog() then
    self:LogDetail("s_Common_Scenario:OnPlayerEnd " .. ScenarioInstanceID, self.LogVerbosity.Log, false, ScenarioInstanceID)
  end
  if Player.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    self.DPlayerManager:FadeOutScenarioInstanceDBubble(Player.ScenarioInstanceID)
  end
  self:CleanSetIgnoreCameraTrace(ScenarioInstanceID, Player.ScenarioType)
  if self.OnlyPlayingPlayerF == Player and self.OnlyPlayingPlayerF.BlackFadeInOutTime and type(self.OnlyPlayingPlayerF.BlackFadeInOutTime) == "table" and 2 == #self.OnlyPlayingPlayerF.BlackFadeInOutTime then
    self:LogDetail("s_Common_Scenario:OnPlayerEnd: FadeOut BlackBoard for F Class Scenario, ScenarioInstanceID: " .. self.OnlyPlayingPlayerF.ScenarioInstanceID)
    local fadeOutTime = self.OnlyPlayingPlayerF.BlackFadeInOutTime[2]
    self:_EndScenarioBlackBoard(fadeOutTime, "s_Common_Scenario:OnPlayerEnd")
    if fadeOutTime > 0 then
      self.BlackBoardTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      self.BlackBoardTimer:Bind(self, self.OnFFadeOutEnd)
      self.BlackBoardTimer:Start(false, fadeOutTime)
    else
      self:OnFFadeOutEnd()
    end
    return
  end
  self:OnRealPlayerEnd(ScenarioInstanceID)
end

function s_Common_Scenario:OnRealPlayerEnd(ScenarioInstanceID)
  local Player = self.Players[ScenarioInstanceID]
  local bFromLightWeightPlay = nil ~= Player and nil ~= Player.PlayerParams and Player.PlayerParams.bFromLightWeightPlay == true
  if not Player then
    self:LogDetail("Scenario error,player no exist " .. ScenarioInstanceID, self.LogVerbosity.Warning)
  end
  if Player:EnableLog() then
    self:LogDetail("ScenarioLog " .. "s_Common_Scenario:OnRealPlayerEnd " .. ScenarioInstanceID, self.LogVerbosity.Log, false, ScenarioInstanceID)
  end
  local bOnlyPlayingPlayerEnded = false
  if self.OnlyPlayingPlayer == Player then
    bOnlyPlayingPlayerEnded = true
    self.OnlyPlayingPlayer = nil
  end
  if bOnlyPlayingPlayerEnded and self.bWaitPlayerExitForDeActive then
    self.bWaitPlayerExitForDeActive = false
    self:LogDetail("s_Common_Scenario:OnRealPlayerEnd WaitPlayerExitForDeActive -> GameSystemDeActiveFinish")
    self:GameSystemDeActiveFinish()
  end
  local bCheckFFinish = bOnlyPlayingPlayerEnded
  if self.OnlyPlayingPlayerF == Player then
    self.OnlyPlayingPlayerF = nil
    bCheckFFinish = true
  end
  if self.NextFloatingInstanceID == ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:OnRealPlayerEnd Reset NextFloatingInstanceID.")
    self.NextFloatingInstanceID = -1
  end
  if bCheckFFinish and not bFromLightWeightPlay and not self.OnlyPlayingPlayerF and not self.bHasNextF and self.FloatSwitcherHandle and -1 == self.NextFloatingInstanceID then
    self:LogDetail("s_Common_Scenario:OnRealPlayerEnd FloatSwitcherHandle OnSystemExit.")
    self.FloatSwitcherHandle:OnSystemExit()
    self.FloatSwitcherHandle = nil
  end
  if not bFromLightWeightPlay and (not self.PlayQueue or #self.PlayQueue < 1 or 1 == #self.PlayQueue and self.PlayQueue[1] == ScenarioInstanceID) and self.bInGameplaySystemControl then
    if self.PlayOverScenarioInstanceID then
      self:OnScenarioPlayOverInternal(self.PlayOverScenarioInstanceID)
    end
    self.PlayOverScenarioInstanceID = ScenarioInstanceID
  else
    self:OnScenarioPlayOverInternal(ScenarioInstanceID)
  end
  self:UnloadAssets(ScenarioInstanceID, not self.bClearing)
  if self.PlayQueue and #self.PlayQueue > 0 then
    if self.PlayQueue[1] == ScenarioInstanceID then
      table.remove(self.PlayQueue, 1)
    end
    if bOnlyPlayingPlayerEnded then
      self:PlayScenarioQueue()
    end
  elseif bOnlyPlayingPlayerEnded then
    self.OnlyPlayingState = self.OnlyPlayingStateEnum.Waiting
  end
  _SP.Logger.LogWithGFrameNumber("[LW] RealEnd ID=%s CurrentID=%s queueLen=%s OnlyPlayingPlayer=%s PlayQueueLen=%s", tostring(ScenarioInstanceID), tostring(self.LightWeightCurrentID), self.LightWeightQueue and #self.LightWeightQueue or -1, tostring(self.OnlyPlayingPlayer and self.OnlyPlayingPlayer.ScenarioInstanceID), self.PlayQueue and #self.PlayQueue or -1)
  if self.LightWeightCurrentID == ScenarioInstanceID then
    self.LightWeightCurrentID = nil
    if self.LightWeightQueue and self.LightWeightQueue[1] == ScenarioInstanceID then
      table.remove(self.LightWeightQueue, 1)
    end
    self:LightWeightPlayQueue()
  elseif bFromLightWeightPlay and self:_IsLightWeightFinished() then
    self:_FinishLightWeightPlay()
  end
end

function s_Common_Scenario:OnScenarioPlayOverInternal(ScenarioInstanceID)
  self.MultiCastDelegate_OnScenarioPlayOver:Broadcast(ScenarioInstanceID)
  if self.PlayScenarioCallbacks[ScenarioInstanceID] then
    local EndCallBacks = self.PlayScenarioCallbacks[ScenarioInstanceID].End
    if EndCallBacks then
      self.PlayScenarioCallbacks[ScenarioInstanceID].End = nil
      for _, Handler in ipairs(EndCallBacks) do
        local LuaObj = Handler.LuaObj
        local LuaCallBack = Handler.LuaCallBack
        if LuaCallBack then
          LuaCallBack(LuaObj)
        end
      end
    end
  end
  if self.CommonScenarioPlayerParams[ScenarioInstanceID] then
    self.CommonScenarioPlayerParams[ScenarioInstanceID] = nil
  end
  if self.ParentSubModule.SubSystems.ScenarioUISys then
    self.ParentSubModule.SubSystems.ScenarioUISys:ClearScenarioPOVRandomGroupMap(ScenarioInstanceID)
  end
end

function s_Common_Scenario:StopAndUnload(ScenarioInstanceID)
  if self.Players and self.Players[ScenarioInstanceID] then
    self.Players[ScenarioInstanceID]:StopExit()
  end
end

function s_Common_Scenario:StopAll()
  if self.Players then
    for _, Player in pairs(self.DPlayers) do
      Player:StopExit(true)
    end
    for _, Player in pairs(self.NotDPlayers) do
      Player:StopExit(true)
    end
  end
  self.Players = {}
  self.DPlayers = {}
  self.NotDPlayers = {}
  self.OnlyPlayingPlayer = nil
  self.OnlyPlayingPlayerF = nil
  self:_CleanupLightWeightPlayState()
end

function s_Common_Scenario:TryUnloadAssets(ScenarioInstanceID)
  local player = self.Players[ScenarioInstanceID]
  if player and player.Status <= self.PlayerTemplate.StatusEnum.AssetsPrepared then
    if self.PlayQueue and #self.PlayQueue > 0 then
      for i = 1, #self.PlayQueue do
        if self.PlayQueue[i] == ScenarioInstanceID then
          self:LogDetail("s_Common_Scenario:TryUnloadAssets: ScenarioInstanceID: " .. ScenarioInstanceID .. ", in self.PlayQueue, UnloadAssets failure.")
          return
        end
      end
    end
    if player.IsAutoPlay then
      self:LogDetail("s_Common_Scenario:TryUnloadAssets: ScenarioInstanceID: " .. ScenarioInstanceID .. ", IsAutoPlay is true, UnloadAssets failure.")
      return
    elseif player.IsPendingAutoPlay then
      self:LogDetail("s_Common_Scenario:TryUnloadAssets: ScenarioInstanceID: " .. ScenarioInstanceID .. ", IsPendingAutoPlay is true, UnloadAssets failure.")
      return
    end
  end
  self:UnloadAssets(ScenarioInstanceID)
end

function s_Common_Scenario:UnloadAssets(ScenarioInstanceID, bTriggerPrepareQueue)
  if self.NextFloatingInstanceID == ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:UnloadAsset Reset NextFloatingInstanceID.")
    self.NextFloatingInstanceID = -1
  end
  local Player = self.Players[ScenarioInstanceID]
  if Player then
    if Player.Status == self.PlayerTemplate.StatusEnum.TransitionIn then
      self:LogDetail("s_Common_Scenario:UnloadAssets: While TransitionIn, Can Not UnloadAssets ScenarioInstanceID: " .. ScenarioInstanceID)
      return
    end
    if Player.Status == self.PlayerTemplate.StatusEnum.Playing then
      self:LogDetail("s_Common_Scenario:UnloadAssets: While Playing, Can Not UnloadAssets ScenarioInstanceID: " .. ScenarioInstanceID)
      return
    end
    if Player:EnableLog() then
    end
    if self.OnlyPlayingPlayer and self.OnlyPlayingPlayer.ScenarioInstanceID == ScenarioInstanceID then
      self.OnlyPlayingPlayer = nil
    end
    if self.OnlyPlayingPlayerF and self.OnlyPlayingPlayerF.ScenarioInstanceID == ScenarioInstanceID then
      self.OnlyPlayingPlayerF = nil
    end
    local ScenarioType = Player.ScenarioType
    if bEnableMemoryStat then
      self.PrepareManager:RemovePrepare(ScenarioType, ScenarioInstanceID)
      self.PrepareManager:RemoveSlot(ScenarioInstanceID)
    end
    Player:UnloadAssets()
    if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      if Player:EnableLog() then
        self:LogDetail("s_Common_Scenario:UnloadAssets: RecycleDPlayer ScenarioInstanceID: " .. ScenarioInstanceID)
      end
      self:RecycleDPlayer(Player)
      self.DPlayers[ScenarioInstanceID] = nil
    else
      self.NotDPlayers[ScenarioInstanceID] = nil
    end
    self.Players[ScenarioInstanceID] = nil
    if bTriggerPrepareQueue then
      self:PrepareQueueAssets(ScenarioInstanceID, self.PlayerTemplate.StatusEnum.Exit)
    end
  else
    self:LogDetail("s_Common_Scenario:UnloadAssets: ScenarioInstanceID: " .. ScenarioInstanceID .. ", Can Not Find ScenarioInstanceID in self.Players.", nil, nil, ScenarioInstanceID)
  end
end

function s_Common_Scenario:SetIsCTypeAutoPlay(bAutoPlay)
  self.IsCTypeAutoPlay = true == bAutoPlay
  local LocalCacheManager = _SP.LocalCacheManager
  if LocalCacheManager.CurUserId ~= nil and LocalCacheManager.CurUserId ~= "" and nil ~= LocalCacheManager.SystemType.Scenario then
    LocalCacheManager:SaveUserSetting(1, LocalCacheManager.SystemType.Scenario, "CTypeAutoPlay", tostring(self.IsCTypeAutoPlay))
  end
end

function s_Common_Scenario:GetIsCTypeAutoPlay()
  return self.IsCTypeAutoPlay
end

function s_Common_Scenario:SetIsCTypeAutoChoose(bAutoChoose)
  self.IsCTypeAutoChoose = true == bAutoChoose
end

function s_Common_Scenario:GetIsCTypeAutoChoose()
  return self.IsCTypeAutoChoose
end

function s_Common_Scenario:OnDPlayerPause(ScenarioInstanceID, SpeakerID2UID, bInstantly)
  self.DPlayerManager:OnDPlayerPause(ScenarioInstanceID, SpeakerID2UID, bInstantly)
end

function s_Common_Scenario:OnDPlayerResume(ScenarioInstanceID, SpeakerID2UID, bInstantly)
  self.DPlayerManager:OnDPlayerResume(ScenarioInstanceID, SpeakerID2UID, bInstantly)
end

function s_Common_Scenario:OnDContentNodeStart(ScenarioInstanceID, SpeakerID, TextID)
  self.DPlayerManager:OnDContentNodeStart(ScenarioInstanceID, SpeakerID, TextID)
end

function s_Common_Scenario:OnDContentNodeEnd(ScenarioInstanceID, SpeakerID)
  self.DPlayerManager:OnDContentNodeEnd(ScenarioInstanceID, SpeakerID)
end

function s_Common_Scenario:PullDWidgetComponentContent(WidgetComponentID)
  return self.DPlayerManager:PullDWidgetComponentContent(WidgetComponentID)
end

function s_Common_Scenario:SwitchScenarioScaleLevel(ScaleLevel, DebugConfig)
  self:LogDetail("s_Common_Scenario:SwitchScenarioScaleLevel: ScaleLevel: " .. (ScaleLevel or "nil"))
  local CurScaleLevelConfig
  if DebugConfig then
    CurScaleLevelConfig = DebugConfig
  else
    if type(ScaleLevel) == "string" then
      ScaleLevel = tonumber(ScaleLevel)
    end
    ScaleLevel = ScaleLevel or 2
    if self.CurScenarioScaleLevel == ScaleLevel then
      return
    end
    local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
    self.PlatformScaleLevels = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform] or {}
    if not next(self.PlatformScaleLevels) then
      self:LogDetail("s_Common_Scenario:SwitchScenarioScaleLevel: ScaleLevelConfig not found for ScalePlatform: " .. tostring(ScalePlatform), self.LogVerbosity.Warning, true)
      return
    end
    CurScaleLevelConfig = self.PlatformScaleLevels[ScaleLevel]
    if CurScaleLevelConfig then
      self.CurScenarioScaleLevel = ScaleLevel
    else
      self.CurScenarioScaleLevel = 2
    end
    CurScaleLevelConfig = self.PlatformScaleLevels[self.CurScenarioScaleLevel]
  end
  if not CurScaleLevelConfig then
    return
  end
  self:LogDetail("s_Common_Scenario:SwitchScenarioScaleLevel: CreateRadius: " .. CurScaleLevelConfig.CreateRadius)
  self:LogDetail("s_Common_Scenario:SwitchScenarioScaleLevel: ShowRadius: " .. CurScaleLevelConfig.ShowRadius)
  self:LogDetail("s_Common_Scenario:SwitchScenarioScaleLevel: HideRadius: " .. CurScaleLevelConfig.HideRadius)
  self:LogDetail("s_Common_Scenario:SwitchScenarioScaleLevel: DestroyRadius: " .. CurScaleLevelConfig.DestroyRadius)
  self.CurScaleDistanceLevelConfig = {
    Create = math.floor(CurScaleLevelConfig.CreateRadius),
    Show = math.floor(CurScaleLevelConfig.ShowRadius),
    Hide = math.floor(CurScaleLevelConfig.HideRadius),
    Destroy = math.floor(CurScaleLevelConfig.DestroyRadius)
  }
  self.CurScaleLevelConfig = CurScaleLevelConfig
  local InRadius = math.floor(tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "InRadius")) or 0)
  local OutRadius = math.floor(tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "OutRadius")) or 0)
  if self.bEnableNewDPlayerManager then
    self.DPlayerManager.ScenarioFrameManager:UpdateLevelConfig(CurScaleLevelConfig, InRadius, OutRadius)
  end
  local BMaxPreparedNum = CurScaleLevelConfig.BMaxPreparedNum
  local CMaxPreparedNum = CurScaleLevelConfig.CMaxPreparedNum
  local FMaxPreparedNum = CurScaleLevelConfig.FMaxPreparedNum
  self.PrepareManager:SwitchMaxPreparedCount({
    [_SP.DataManager.DataEnumTypeConfig.ScenarioType.A] = 0,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioType.B] = BMaxPreparedNum,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioType.C] = CMaxPreparedNum,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioType.D] = 0,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioType.F] = FMaxPreparedNum,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioType.E1] = 0,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioType.G] = 0
  })
  local DPlayerPoolNum = CurScaleLevelConfig.DPlayerPoolNum or 60
  self:LogDetail("s_Common_Scenario:SwitchScenarioScaleLevel: DPlayerPoolNum: " .. DPlayerPoolNum)
  self:UpdateDPlayerPoolNum(DPlayerPoolNum)
  self:GMAddDebugPanel()
end

function s_Common_Scenario:UpdateDPlayerPoolNum(DPlayerPoolNum)
  self:LogDetail("s_Common_Scenario:UpdateDPlayerPoolNum: DPlayerPoolNum: " .. DPlayerPoolNum)
  if DPlayerPoolNum > self.DPoolNum then
    local DPlayerBase = self:GetPlayerTemplate(_SP.DataManager.DataEnumTypeConfig.ScenarioType.D)
    for i = self.DPoolNum + 1, DPlayerPoolNum do
      local DPlayer = setmetatable({}, DPlayerBase)
      self.DPool[DPlayer] = true
      self.DPoolNum = self.DPoolNum + 1
    end
  elseif DPlayerPoolNum < self.DPoolNum then
    for DPlayer in pairs(self.DPool) do
      self.DPool[DPlayer] = nil
      self.DPoolNum = self.DPoolNum - 1
      if DPlayerPoolNum >= self.DPoolNum then
        break
      end
    end
  end
end

function s_Common_Scenario:LogDetail(LogContent, InLogVerbosity, bConfig, ScenarioInstanceID)
  if not LogContent then
    return
  end
  if nil == InLogVerbosity then
    InLogVerbosity = self.LogVerbosity.Log
  end
  if nil == bConfig then
    bConfig = false
  end
  local Context
  if bConfig then
    Context = "LogScenarioPlayerManagerConfig:"
  else
    Context = "LogScenarioPlayerManager:"
  end
  local DetailedContent = Context .. LogContent
  if InLogVerbosity == self.LogVerbosity.Log then
    if not (not self.ParentSubModule.bEnableDebug and ScenarioInstanceID and self.Players[ScenarioInstanceID]) or self.Players[ScenarioInstanceID].ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      if self.bLogWithFrameNumber then
        _SP.Logger.LogWithGFrameNumber(DetailedContent)
      else
        _SP.Logger.Log(DetailedContent)
      end
    end
  elseif InLogVerbosity == self.LogVerbosity.Warning then
    _SP.Logger.LogWarn(DetailedContent)
  elseif InLogVerbosity == self.LogVerbosity.Error then
    _SP.Logger.LogError(DetailedContent)
  end
end

function s_Common_Scenario:OnSlomoChanged(Slomo)
  self.Slomo = Slomo
end

function s_Common_Scenario:OnScaleLevelChanged(ScaleLevel)
  self:SwitchScenarioScaleLevel(ScaleLevel)
end

function s_Common_Scenario:GMShowDBubble()
  self.DPlayerManager:GMShowBubble()
end

function s_Common_Scenario:GMToggleResetPhysicsOnPreClick()
  self.bEnableResetPhysicsOnPreClick = not self.bEnableResetPhysicsOnPreClick
end

function s_Common_Scenario:GMTogglebChangeContentTime()
  if self.bEnablebChangeContentTime == nil then
    self.bEnablebChangeContentTime = true
  else
    self.bEnablebChangeContentTime = not self.bEnablebChangeContentTime
  end
end

function s_Common_Scenario:GMTogglePrintAudioTransStatus()
  self.bEnablePrintAudioTransStatus = not self.bEnablePrintAudioTransStatus
  _SP.Logger.Log(string.format("s_Common_Scenario:GMTogglePrintAudioTransStatus = %s", tostring(self.bEnablePrintAudioTransStatus)))
end

function s_Common_Scenario:GMAddDebugPanel()
  self:GMLevelDebugPanel()
  local AllLevels = {}
  for Level, LevelData in ipairs(self.PlatformScaleLevels) do
    table.insert(AllLevels, Level)
  end
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddOrEditComboBox({
    "Scenario",
    "SelectLevel",
    AllLevels,
    self,
    function(obj, NewLevel, Index)
      obj:SwitchScenarioScaleLevel(NewLevel)
    end,
    self.CurScenarioScaleLevel
  })
  self:GMAddPostProcessing()
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddButton({
    "Scenario",
    "Show/Hide DPlayerDebugInfo",
    self,
    function(obj)
      obj.bShowDPlayerDebugInfo = not obj.bShowDPlayerDebugInfo
    end
  })
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddButton({
    "Scenario",
    "Show/Hide CPlayerDebugInfo",
    self,
    function(obj)
      obj.bShowCPlayerDebugInfo = not obj.bShowCPlayerDebugInfo
    end
  })
end

function s_Common_Scenario:GetPlayerStatCount(ScenarioType)
  return self.PrepareManager:GetMaxPreparedCount(ScenarioType)
end

function s_Common_Scenario:DebugChangeScaleLevelParam(ParamName, ParamValue)
  local NewScaleLevelConfig = {}
  _SP.CopyTable(self.CurScaleLevelConfig, NewScaleLevelConfig)
  NewScaleLevelConfig[ParamName] = ParamValue
  self:SwitchScenarioScaleLevel(nil, NewScaleLevelConfig)
end

function s_Common_Scenario:GMLevelDebugPanel()
  local ScenarioNPCDistance = string.format("Create %d, Show %d, Hide %d, Destroy %d", self.CurScaleDistanceLevelConfig.Create, self.CurScaleDistanceLevelConfig.Show, self.CurScaleDistanceLevelConfig.Hide, self.CurScaleDistanceLevelConfig.Destroy)
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddOrEditText({
    "Scenario",
    "ScenarioNPCDistance",
    ScenarioNPCDistance
  })
  local PrepareNumberThreshold = string.format("A %d, B %d, C %d, D %d, F %d", self:GetPlayerStatCount(_SP.DataManager.DataEnumTypeConfig.ScenarioType.A), self:GetPlayerStatCount(_SP.DataManager.DataEnumTypeConfig.ScenarioType.B), self:GetPlayerStatCount(_SP.DataManager.DataEnumTypeConfig.ScenarioType.C), self:GetPlayerStatCount(_SP.DataManager.DataEnumTypeConfig.ScenarioType.D), self:GetPlayerStatCount(_SP.DataManager.DataEnumTypeConfig.ScenarioType.F))
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddOrEditText({
    "Scenario",
    "PrepareNumberThreshold",
    PrepareNumberThreshold
  })
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddOrEditText({
    "Scenario",
    "DPlayerPoolNumText",
    self.CurScaleLevelConfig ~= nil and self.CurScaleLevelConfig.DPlayerPoolNum or "NoConfig"
  })
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddOrEditText({
    "Scenario",
    "DPlayerPlotActorCreateMaxNumText",
    self.CurScaleLevelConfig ~= nil and self.CurScaleLevelConfig.DPlayerPlotActorCreateMaxNum or "NoConfig"
  })
  for _, DebugParamName in ipairs({
    "CreateRadius",
    "ShowRadius",
    "HideRadius",
    "DestroyRadius",
    "BMaxPreparedNum",
    "CMaxPreparedNum",
    "FMaxPreparedNum",
    "DPlayerPoolNum",
    "DPlayerPlotActorCreateMaxNum"
  }) do
    local InputData = {
      type = "input",
      elements = {}
    }
    local GMData = {
      "Scenario",
      DebugParamName,
      self,
      function(Obj, Param)
        Obj:DebugChangeScaleLevelParam(DebugParamName, math.floor(tonumber(Param)))
      end,
      {InputData}
    }
    require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddInputButton(GMData)
  end
end

function s_Common_Scenario:GMAddPostProcessing()
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddOrEditComboBox({
    "Scenario",
    "SelectPostProcessing",
    {
      "SceneBlack",
      "GaussianBlur",
      "Aberration",
      "FullScreenBlur",
      "Gray",
      "DepthOfField",
      "SceneBlack_OutFight"
    },
    self,
    self.GMOnPostProcessingChanged,
    "DepthOfField"
  })
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddButton({
    "Scenario",
    "StopPostProcessing",
    self,
    self.StopGMPostProcessing
  })
  local InputData = {
    type = "input",
    elements = {}
  }
  local CameraPostProcessing = {
    "Scenario",
    "CameraPostProcessing",
    self,
    self.GMTriggerCameraPostProcessing,
    {InputData}
  }
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddInputButton(CameraPostProcessing)
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddButton({
    "Scenario",
    "StopCameraPostProcessing",
    self,
    self.StopGMCameraPostProcessing
  })
end

function s_Common_Scenario:GMOnPostProcessingChanged(PostProcessing, index)
  if not self.OnlyPlayingPlayer then
    return
  end
  if self.OnlyPlayingPlayer.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
    return
  end
  self.GMPostProcessingID = index - 1
  local PostProcessingProfileNameIDs = _SP.BaseType.TArray.new()
  local PostProcessingConfigIDs = _SP.BaseType.TArray.new()
  PostProcessingProfileNameIDs:Add(self.GMPostProcessingID)
  PostProcessingConfigIDs:Add(1)
  self.PostProcessManager:RequestScenarioPostProcessingEffect(self.OnlyPlayingPlayer.ScenarioInstanceID, PostProcessingProfileNameIDs, PostProcessingConfigIDs)
end

function s_Common_Scenario:StopGMPostProcessing()
  if not self.GMPostProcessingID then
    return
  end
  self.GMPostProcessingID = nil
  self.PostProcessManager:StopAllScenarioPostProcessingEffect(self.OnlyPlayingPlayer.ScenarioInstanceID)
end

function s_Common_Scenario:GMTriggerCameraPostProcessing(CameraPostProcessingID)
  CameraPostProcessingID = math.floor(tonumber(CameraPostProcessingID))
  _SP.CameraSystem:ActivePostProcessOffset(CameraPostProcessingID)
end

function s_Common_Scenario:StopGMCameraPostProcessing()
  _SP.CameraSystem:DeactivatePostProcessOffset()
end

function s_Common_Scenario:GetTaskScenarioInstanceID(TaskID, TaskType, Index)
  local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(TaskID)), math.floor(tonumber(TaskType)), math.floor(tonumber(Index)))
  local InstanceId = math.floor(tonumber(InstanceIDStr))
  return InstanceId
end

function s_Common_Scenario:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    self:LogDetail(string.format("s_Common_Scenario:OnTaskPersistentCreate, SystemType is nil"))
    return
  end
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.ScenarioNPC then
    local TaskType = Data.TaskType
    local TaskID = Data.TaskID
    local Index = Data.Index
    if nil == TaskType or nil == TaskID or nil == Index then
      self:LogDetail("s_Common_Scenario:OnTaskPersistentCreate, Empty Data")
      return
    end
    local ScenarioInstanceTable_D_Task = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D_Task)
    local InstanceId = self:GetTaskScenarioInstanceID(TaskID, TaskType, Index)
    self:LogDetail("s_Common_Scenario:OnTaskPersistentCreate" .. InstanceId)
    local TemplateID = Data.TemplateID
    local ScenarioType = _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
    local TableId = TemplateID
    local EscapePoints = self:GetEscapePointsFromObjectParam(InstanceId, Data.ObjectParam)
    self.TaskStreamingScenarioIDs[InstanceId] = {
      ID = InstanceId,
      ScenarioType = ScenarioType,
      TableId = TableId,
      bHaveBarrierAtTop = ScenarioInstanceTable_D_Task and ScenarioInstanceTable_D_Task[InstanceId] and ScenarioInstanceTable_D_Task[InstanceId].bHaveBarrierAtTop,
      Position = Data.Position,
      Rotation = Data.Rotation,
      EscapePoints = EscapePoints,
      SecondaryTableId = tonumber(Data.ObjectParam2)
    }
    if self.bEnableNewDPlayerManager and self.DynamicStreamingScenarioIDs[InstanceId] then
      if self.TaskPersistentCreateDataRecord then
        self.TaskPersistentCreateDataRecord[InstanceId] = nil
      end
      self.DPlayerManager.ScenarioFrameManager:AddScenario(InstanceId, Data.Position.x, Data.Position.y)
    else
      if not self.TaskPersistentCreateDataRecord then
        self.TaskPersistentCreateDataRecord = {}
      end
      self.TaskPersistentCreateDataRecord[InstanceId] = Data
    end
  end
end

function s_Common_Scenario:OnTaskPersistentDestroy(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    self:LogDetail(string.format("s_Common_Scenario:OnTaskPersistentDestroy, SystemType is nil"))
    return
  end
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.ScenarioNPC then
    local TaskType = Data.TaskType
    local TaskID = Data.TaskID
    local Index = Data.Index
    if nil == TaskType or nil == TaskID or nil == Index then
      self:LogDetail("s_Common_Scenario:OnTaskPersistentDestroy, Empty Data")
      return
    end
    local InstanceId = self:GetTaskScenarioInstanceID(TaskID, TaskType, Index)
    self:LogDetail("s_Common_Scenario:OnTaskPersistentDestroy" .. InstanceId)
    self.TaskStreamingScenarioIDs[InstanceId] = nil
    if self.bEnableNewDPlayerManager then
      self.DPlayerManager.ScenarioFrameManager:RemoveScenario(InstanceId)
    end
  end
end

function s_Common_Scenario:GetCurrentMultiLanguageCode()
  local AudioSettingVal = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  local AudioLangType = _SP.MultiLanguageManager:GetVoiceType(AudioSettingVal)
  if AudioLangType then
    return self.MultiLanguageCode[AudioLangType]
  end
  return nil
end

function s_Common_Scenario:OnSettingChanged(changed_setting_id)
  for k, v in pairs(changed_setting_id) do
    if true == v and k == _SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage then
      for _, Player in pairs(self.NotDPlayers) do
        if Player.bLuaAssetsPrepared and Player.Status ~= self.PlayerTemplate.StatusEnum.Exit and Player.Status ~= self.PlayerTemplate.StatusEnum.TransitionOut and Player.Status ~= self.PlayerTemplate.StatusEnum.UnLoadAssets then
          Player:ChangeMultiLanguageCode()
        end
      end
    end
  end
end

function s_Common_Scenario:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  self:LogDetail(string.format("s_Common_Scenario:OnGameSystemActivePrepare ParamsNum: %d", #Params))
  self.bInGameplaySystemControl = true
  OutActivePrepareParams.PlayFadeIn = true
  OutActivePrepareParams.ExecuteAll = true
  local RealParams = Params[1]
  if not RealParams or RealParams.ScenarioInstanceIDs == nil or 0 == #RealParams.ScenarioInstanceIDs then
    self:LogDetail("s_Common_Scenario:OnGameSystemActivePrepare Params has no key ScenarioInstanceIDs", self.LogVerbosity.Warning)
    self:GameSystemActiveFinish()
    self.GameplaySystemHandle:TryExit()
    return
  end
  self:SetScenarioSessionMusic(true)
  local ScenarioInstanceIDs = RealParams.ScenarioInstanceIDs
  if #ScenarioInstanceIDs > 0 then
    local ScenarioInstanceID = ScenarioInstanceIDs[1]
    local PlayerParams = s_Common_Scenario.GetPlayerParams()
    PlayerParams.ScenarioInstanceID = ScenarioInstanceID
    PlayerParams.IsAutoPlay = false
    PlayerParams.IsPendingAutoPlay = true
    self:LogDetail("s_Common_Scenario:OnGameSystemActivePrepare PrepareAssets ScenarioInstanceID: " .. PlayerParams.ScenarioInstanceID)
    self:_InternalPrepareAssets(PlayerParams, true)
    local Player = self.Players[ScenarioInstanceID]
    if Player and Player.InstanceConfigTable and Player.InstanceConfigTable[1] then
      local InstanceConfig = Player.InstanceConfigTable[1]
      if InstanceConfig.bLoadingBlockMusic then
        self:SetLoadingBlockMusic(true)
        Player.bSetLoadingBlockMusic = true
      end
      if InstanceConfig.bBlackScreenBlockMusic then
        self:SetBlackScreenBlockMusic(true)
        Player.bSetBlackScreenBlockMusic = true
      end
    end
    self.BlackTimeList = nil
    if not Player then
      OutActivePrepareParams.PlayFadeIn = true
      OutActivePrepareParams.FadeInDuration = self.PrepareBlackBoardFadeInTime
      self.bGameplaySystemActiveBlack = true
      self:LogDetail(string.format("ScenarioBlackBoard: %d BlackIn %f Because Of Assets not Prepared. no Player", ScenarioInstanceID, self.PrepareBlackBoardFadeInTime))
    elseif Player.BlackFadeInTime and type(Player.BlackFadeInTime) == "table" and 3 == #Player.BlackFadeInTime then
      if 0 == Player.BlackFadeInTime[1] and 0 == Player.BlackFadeInTime[2] and 0 == Player.BlackFadeInTime[3] then
        OutActivePrepareParams.PlayFadeIn = false
        self.bGameplaySystemActiveBlack = false
      else
        OutActivePrepareParams.PlayFadeIn = true
        OutActivePrepareParams.FadeInDuration = Player.BlackFadeInTime[1]
        self.BlackTimeList = Player.BlackFadeInTime
        self.bGameplaySystemActiveBlack = true
      end
      self:LogDetail(string.format("ScenarioBlackBoard: %d Player.BlackFadeInTime: %f", ScenarioInstanceID, Player.BlackFadeInTime[1]))
    elseif Player.Status ~= self.PlayerTemplate.StatusEnum.AssetsPrepared then
      if Player.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 then
        OutActivePrepareParams.PlayFadeIn = false
        self.bGameplaySystemActiveBlack = false
        self:LogDetail(string.format("ScenarioBlackBoard:%d not need BlackFadeIn", ScenarioInstanceID))
      else
        OutActivePrepareParams.PlayFadeIn = true
        OutActivePrepareParams.FadeInDuration = self.PrepareBlackBoardFadeInTime
        self.bGameplaySystemActiveBlack = true
        self:LogDetail(string.format("ScenarioBlackBoard: %d BlackIn %f Because Of Assets not Prepared. Player.Status", ScenarioInstanceID, self.PrepareBlackBoardFadeInTime))
      end
    else
      OutActivePrepareParams.PlayFadeIn = false
      self.bGameplaySystemActiveBlack = false
    end
  end
  self.ScenarioGameplaySystemDelegate:ExecuteIfBind(true)
end

function s_Common_Scenario:OnGameSystemActiveStart(Params)
  self:LogDetail(string.format("s_Common_Scenario:OnGameSystemActiveStart ParamsNum: %d", #Params))
  self.bGameplaySystemBlack = true
  self:StopCurrentF()
  self:OnScenarioStateStart(Params, true)
  for i, RealParams in ipairs(Params) do
    if RealParams then
      self:AddPlayListOverCallback(RealParams.LuaObj, RealParams.LuaCallBack)
      if RealParams.ScenarioInstanceIDs then
        self:LogDetail(string.format("s_Common_Scenario:OnGameSystemActiveStart Params ScenarioInstanceIDs: %d, %s", i, _SP.TableToString(RealParams.ScenarioInstanceIDs)))
        self:AddPlayList(RealParams.ScenarioInstanceIDs)
      end
    end
  end
  if not self.PlayQueue or 0 == #self.PlayQueue then
    self:LogDetail("s_Common_Scenario:OnGameSystemActiveStart Params has no key ScenarioInstanceIDs", self.LogVerbosity.Warning)
    self:GameSystemActiveFinish()
    self.GameplaySystemHandle:TryExit()
    return
  end
  if not self.BlackTimeList then
    local ScenarioInstanceID = self.PlayQueue[1]
    local Player = self.Players[ScenarioInstanceID]
    if Player and Player.BlackFadeInTime and type(Player.BlackFadeInTime) == "table" and 3 == #Player.BlackFadeInTime then
      self.BlackTimeList = Player.BlackFadeInTime
    end
  end
  local BlackLoopTime = 0
  if self.BlackTimeList then
    BlackLoopTime = self.BlackTimeList[2]
  elseif self.bGameplaySystemActiveBlack then
    BlackLoopTime = self.PrepareCheckLoopTime
  end
  if BlackLoopTime > 0 then
    self.GameSystemLoopTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
    self.GameSystemLoopTimer:Bind(self, self.GameSystemActiveLoop)
    self.GameSystemLoopTimer:Start(false, BlackLoopTime)
    self:ManualScriptGC()
  else
    self:GameSystemActiveLoop()
  end
end

function s_Common_Scenario:GameSystemActiveLoop()
  self:LogDetail("s_Common_Scenario:GameSystemActiveLoop")
  if self.PlayQueue and #self.PlayQueue > 0 then
    local ScenarioInstanceID = self.PlayQueue[1]
    local Player = self.Players[ScenarioInstanceID]
    if Player then
      if Player.ConstructFailure or Player.Status >= self.PlayerTemplate.StatusEnum.AssetsPrepared then
        self:PlayScenarioQueue()
        return
      end
    else
      local PlayerParams = s_Common_Scenario.GetPlayerParams()
      PlayerParams.ScenarioInstanceID = ScenarioInstanceID
      PlayerParams.IsAutoPlay = false
      self:LogDetail("s_Common_Scenario:GameSystemActiveLoop PrepareAssets ScenarioInstanceID: " .. PlayerParams.ScenarioInstanceID)
      self:_InternalPrepareAssets(PlayerParams, true)
    end
    self.GameSystemLoopTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
    self.GameSystemLoopTimer:Bind(self, self.GameSystemActiveLoop)
    self.GameSystemLoopTimer:Start(false, self.PrepareCheckLoopTime)
  else
    self:LogDetail("s_Common_Scenario:GameSystemActiveLoop Params has no key ScenarioInstanceIDs")
    self:GameSystemActiveFinish()
    self.GameplaySystemHandle:TryExit()
  end
end

function s_Common_Scenario:CheckConstructFailurePlayer(ScenarioInstanceID)
  local Player = ScenarioInstanceID and self.Players[ScenarioInstanceID]
  if not Player or not Player.ConstructFailure then
    return false
  end
  if self.bGameplaySystemBlack then
    self:GameSystemActiveFinish()
  end
  self:OnScenarioPlayOverInternal(ScenarioInstanceID)
  if Player.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
    self.PreparedA = nil
  end
  Player:UnloadTables()
  self.Players[ScenarioInstanceID] = nil
  if self.bInGameplaySystemControl and self.PlayQueue and 1 == #self.PlayQueue and self.GameplaySystemHandle then
    table.remove(self.PlayQueue, 1)
    self.GameplaySystemHandle:TryExit()
    self:PlayScenarioQueue()
    return true
  end
  self:PrepareNext()
  if self.PlayQueue and #self.PlayQueue >= 1 then
    table.remove(self.PlayQueue, 1)
  end
  self:PlayScenarioQueue()
  return true
end

function s_Common_Scenario:GameSystemActiveFinish()
  self:LogDetail("s_Common_Scenario:GameSystemActiveFinish")
  if self.GameplaySystemHandle ~= nil then
    if not self.BlackTimeList then
      local ScenarioInstanceID = self.PlayQueue and self.PlayQueue[1]
      local Player = ScenarioInstanceID and self.Players[ScenarioInstanceID]
      if Player and Player.BlackFadeInTime and type(Player.BlackFadeInTime) == "table" and 3 == #Player.BlackFadeInTime then
        self.BlackTimeList = Player.BlackFadeInTime
      end
    end
    local BlackFadeOutTime = 0
    if self.BlackTimeList then
      BlackFadeOutTime = self.BlackTimeList[3]
    end
    local FinishParams = {}
    if BlackFadeOutTime > 0 then
      FinishParams.FadeOutDuration = BlackFadeOutTime
    else
      FinishParams.BlinkBlackOut = true
    end
    self.GameplaySystemHandle:OnSystemActiveFinished(FinishParams)
    self.bGameplaySystemBlack = false
    self.bGameplaySystemActiveBlack = false
    self.GameSystemLoopTimer = nil
  end
end

function s_Common_Scenario:OnGameSystemUpdate(Params)
  self:LogDetail(string.format("s_Common_Scenario:OnGameSystemUpdate ParamsNum: %d", #Params))
  local bNeedPrepareNext = false
  if self.PlayQueue and 1 == #self.PlayQueue then
    bNeedPrepareNext = true
  end
  for i, RealParams in ipairs(Params) do
    if RealParams then
      self:AddPlayListOverCallback(RealParams.LuaObj, RealParams.LuaCallBack)
      if RealParams.ScenarioInstanceIDs then
        self:LogDetail(string.format("s_Common_Scenario:OnGameSystemUpdate Params ScenarioInstanceIDs: %d, %s", i, _SP.TableToString(RealParams.ScenarioInstanceIDs)))
        self:AddPlayList(RealParams.ScenarioInstanceIDs)
      end
    end
  end
  if bNeedPrepareNext and #self.PlayQueue > 1 then
    local PlayerParams = s_Common_Scenario.GetPlayerParams()
    PlayerParams.ScenarioInstanceID = self.PlayQueue[2]
    PlayerParams.IsAutoPlay = false
    self:LogDetail("s_Common_Scenario:OnGameSystemUpdate PrepareAssets ScenarioInstanceID: " .. PlayerParams.ScenarioInstanceID)
    self:_InternalPrepareAssets(PlayerParams, true)
  end
end

function s_Common_Scenario:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  self:LogDetail("s_Common_Scenario:OnGameSystemDeActivePrepare")
  self.BlackTimeList = nil
  if self.OnlyPlayingPlayer then
    if self.OnlyPlayingPlayer.BlackFadeOutTime and type(self.OnlyPlayingPlayer.BlackFadeOutTime) == "table" and 3 == #self.OnlyPlayingPlayer.BlackFadeOutTime then
      local bExistBlackFadeOut = false
      for _, v in pairs(self.OnlyPlayingPlayer.BlackFadeOutTime) do
        if v > 0 then
          bExistBlackFadeOut = true
          break
        end
      end
      if bExistBlackFadeOut then
        OutDeActivePrepareParams.PlayFadeIn = true
        OutDeActivePrepareParams.FadeInDuration = self.OnlyPlayingPlayer.BlackFadeOutTime[1]
        self.BlackTimeList = self.OnlyPlayingPlayer.BlackFadeOutTime
        return
      end
    end
    self:BroadcastScenarioBlackFadeOut()
  end
  OutDeActivePrepareParams.PlayFadeIn = false
end

function s_Common_Scenario:OnGameSystemDeActiveStart(Params)
  self:LogDetail("s_Common_Scenario:OnGameSystemDeActiveStart")
  self.bGameplaySystemBlack = true
  if self.OnlyPlayingPlayer then
    if self.OnlyPlayingPlayer.bStopExit then
      self.OnlyPlayingPlayer:Stop()
    end
    local CurPlayer = self.OnlyPlayingPlayer
    self.OnlyPlayingPlayer:Exit()
    local BlackLoopTime = 0
    if self.BlackTimeList then
      BlackLoopTime = self.BlackTimeList[2]
    end
    if BlackLoopTime > 0 then
      self.GameSystemLoopTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
      self.GameSystemLoopTimer:Bind(self, self.GameSystemDeActiveFinish)
      self.GameSystemLoopTimer:Start(false, BlackLoopTime)
      self:ManualScriptGC()
    elseif CurPlayer and CurPlayer.Status == self.PlayerTemplate.StatusEnum.TransitionOut then
      self.bWaitPlayerExitForDeActive = true
      self:LogDetail("s_Common_Scenario:OnGameSystemDeActiveStart WaitPlayerExitForDeActive")
    else
      self:GameSystemDeActiveFinish()
    end
  else
    self:GameSystemDeActiveFinish()
  end
end

function s_Common_Scenario:GameSystemDeActiveFinish()
  self:LogDetail("s_Common_Scenario:GameSystemDeActiveFinish")
  self:BroadcastScenarioBlackFadeOut()
  self.bInGameplaySystemControl = false
  self.GameSystemLoopTimer = nil
  self:OnScenarioStateEnd(true)
  self:SetScenarioSessionMusic(false)
  if self.bPendingBroadcastScenarioQueueFinish then
    self:BroadcastScenarioQueueFinish()
    self.bPendingBroadcastScenarioQueueFinish = false
  end
  if self.PlayOverScenarioInstanceID then
    self:OnScenarioPlayOverInternal(self.PlayOverScenarioInstanceID)
    self.PlayOverScenarioInstanceID = nil
  end
  self.ScenarioGameplaySystemDelegate:ExecuteIfBind(false)
  if nil ~= self.GameplaySystemHandle then
    local BlackFadeOutTime = 0
    if self.BlackTimeList then
      BlackFadeOutTime = self.BlackTimeList[3]
    end
    local FinishParams = {}
    if BlackFadeOutTime > 0 then
      FinishParams.FadeOutDuration = BlackFadeOutTime
    else
      FinishParams.BlinkBlackOut = true
    end
    self.bGameplaySystemBlack = false
    self.GameplaySystemHandle:OnSystemDeActiveFinished(FinishParams)
  end
end

function s_Common_Scenario:OnScenarioStateStart(Params, bSetRoleState)
  self:LogDetail("s_Common_Scenario:OnScenarioStateStart")
  self:ParseRoleStateData(Params)
  if bSetRoleState then
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if RoleManagerModule then
      self:GetScenarioPlayerManager():RoleScenarioStart()
    else
      self:CPPCallBack_OnRolePlayScenarioAlready()
    end
  else
    self:LogDetail("s_Common_Scenario:Skip RoleScenarioStart")
  end
  UE.USilverUtility.SetCameraDitherState(false, UE.ECameraIgnoreUpdateDitherMPCReason.Scenario)
end

function s_Common_Scenario:CPPCallBack_OnRolePlayScenarioAlready()
  self:LogDetail("s_Common_Scenario:CPPCallBack_OnRolePlayScenarioAlready")
  if not self.bLightWeightPlaying and not self.bInGameplaySystemControl then
    local ScenarioInstanceID = self.ScenarioRoleStateData and self.ScenarioRoleStateData.ScenarioInstanceID
    self:LogDetail(string.format("CPPCallBack_OnRolePlayScenarioAlready ignored: gameplay control ended, ScenarioInstanceID=%s", tostring(ScenarioInstanceID)), self.LogVerbosity.Warning)
    return
  end
  if not self.bLightWeightPlaying or self.bInGameplaySystemControl then
    _SP.WorldStateSystem:OnScenarioStart()
  end
  if self.ScenarioRoleStateData == nil then
    self:LogDetail("s_Common_Scenario CPPCallBack_OnRolePlayScenarioAlready fail", self.LogVerbosity.Warning)
    return
  end
  self:RoleInScenarioStatusChange(s_Common_Scenario.RoleInScenarioStatus.ScenarioStart, self.ScenarioRoleStateData.IsHideCurrentCharacter, self.ScenarioRoleStateData.IsResetCurrentCharacter)
end

function s_Common_Scenario:OnScenarioStateEnd(bSetRoleState)
  self:LogDetail("s_Common_Scenario:OnScenarioStateEnd")
  if bSetRoleState then
    self:RoleInScenarioStatusChange(s_Common_Scenario.RoleInScenarioStatus.ScenarioEnd)
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if RoleManagerModule then
      self:GetScenarioPlayerManager():RoleScenarioEnd()
    end
  else
    self:LogDetail("s_Common_Scenario:Skip OnScenarioStateEnd")
  end
  if self.ParentSubModule.SubSystems.ScenarioUISys then
    self.ParentSubModule.SubSystems.ScenarioUISys.lastMouseMovedTime = nil
    self.ParentSubModule.SubSystems.ScenarioUISys:ClearAllScenarioPOVRandomGroupMap()
  end
  UE.USilverUtility.SetCameraDitherState(true, UE.ECameraIgnoreUpdateDitherMPCReason.Scenario)
  if not self.bLightWeightPlaying or bSetRoleState then
    _SP.WorldStateSystem:OnScenarioEnd()
  end
end

function s_Common_Scenario:RoleInScenarioStatusChange(RoleInScenarioStatus, IsHideCurrentCharacter, IsResetCurrentCharacter, Location, Rotation)
  self:LogDetail("s_Common_Scenario:RoleInScenarioStatusChange")
  if nil == IsHideCurrentCharacter then
    IsHideCurrentCharacter = false
  end
  if nil == IsResetCurrentCharacter then
    IsResetCurrentCharacter = false
  end
  if nil == Location then
    Location = _SP.BaseType.FVector:new(0, 0, 0)
  end
  if nil == Rotation then
    Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
  end
  local ScenarioType = self.ScenarioRoleStateData and self.ScenarioRoleStateData.ScenarioType
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    self:LogDetail("s_Common_Scenario:Skip RoleInScenarioStatusChange:" .. tostring(RoleInScenarioStatus))
    return
  end
  self:GetScenarioPlayerManager():RoleInScenarioStatusChange(RoleInScenarioStatus, IsHideCurrentCharacter, IsResetCurrentCharacter, _SP.TypeConversion.toUEVector(Location), _SP.TypeConversion.toUERotator(Rotation), ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1)
end

function s_Common_Scenario:ParseRoleStateData(Params)
  if self.ScenarioRoleStateData == nil then
    self.ScenarioRoleStateData = {}
    self.ScenarioRoleStateData.Location = _SP.BaseType.FVector:new(0, 0, 0)
    self.ScenarioRoleStateData.Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
  end
  self.ScenarioRoleStateData.ScenarioInstanceID = 0
  self.ScenarioRoleStateData.ScenarioType = 0
  self.ScenarioRoleStateData.IsHideCurrentCharacter = true
  self.ScenarioRoleStateData.IsResetCurrentCharacter = true
  if nil == Params then
    return
  end
  for i, RealParams in ipairs(Params) do
    if RealParams and RealParams.ScenarioInstanceIDs and nil ~= RealParams.ScenarioInstanceIDs[1] then
      self.ScenarioRoleStateData.ScenarioInstanceID = RealParams.ScenarioInstanceIDs[1]
      break
    end
  end
  if nil == self.ScenarioRoleStateData.ScenarioInstanceID or 0 == self.ScenarioRoleStateData.ScenarioInstanceID then
    self:LogDetail("s_Common_Scenario:ParseRoleStateData ScenarioInstanceID is wrong")
    return
  end
  local ScenarioInstanceConfig = self:GetScenarioInstanceConfig(self.ScenarioRoleStateData.ScenarioInstanceID)
  if nil == ScenarioInstanceConfig then
    self:LogDetail("s_Common_Scenario:ParseRoleStateData ScenarioInstanceConfig not found " .. tostring(self.ScenarioRoleStateData.ScenarioInstanceID))
    return
  end
  self.ScenarioRoleStateData.ScenarioType = ScenarioInstanceConfig.ScenarioType or 0
  local Player = self.Players[self.ScenarioRoleStateData.ScenarioInstanceID]
  local bPlayerBindingSuccess = Player and Player.bPlayerBindingSuccess
  if bPlayerBindingSuccess or self.ScenarioRoleStateData.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 then
    self.ScenarioRoleStateData.IsHideCurrentCharacter = false
    self.ScenarioRoleStateData.IsResetCurrentCharacter = false
  elseif self.ScenarioRoleStateData.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
    self.ScenarioRoleStateData.IsHideCurrentCharacter = false
  end
  if nil ~= ScenarioInstanceConfig.bNoResetCurrentCharacter and true == ScenarioInstanceConfig.bNoResetCurrentCharacter then
    self.ScenarioRoleStateData.IsResetCurrentCharacter = false
  end
end

function s_Common_Scenario:AddSetIgnoreCameraTrace(ScenarioInstanceID, ScenarioType)
  if nil ~= ScenarioType and (ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.F) then
    return
  end
  local EnableIgnoreCameraTrace = true
  local ScenarioPlayer = self.Players and self.Players[ScenarioInstanceID]
  local bEnableCameraPivot = ScenarioPlayer and ScenarioPlayer:GetEnableCameraPivot()
  if ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C and bEnableCameraPivot then
    EnableIgnoreCameraTrace = false
  end
  local instanceID = ScenarioInstanceID or 0
  local playerManager = self:GetScenarioPlayerManager()
  if playerManager then
    playerManager:SetIgnoreCameraTrace(instanceID, EnableIgnoreCameraTrace)
  end
end

function s_Common_Scenario:CleanSetIgnoreCameraTrace(ScenarioInstanceID, ScenarioType)
  if nil ~= ScenarioType and (ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D or ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.F) then
    return
  end
  local instanceID = ScenarioInstanceID or 0
  local playerManager = self:GetScenarioPlayerManager()
  if playerManager then
    playerManager:SetIgnoreCameraTrace(instanceID, false)
  end
end

function s_Common_Scenario:AddPlayListOverCallback(LuaObject, Callback)
  if Callback then
    local BindID = self.Delegate_OnScenarioListPlayOver:Register(LuaObject, Callback)
    if BindID then
      self.OnScenarioListPlayOverBindIDs[BindID] = true
    end
  end
end

function s_Common_Scenario:AddPlayList(ScenarioInstanceIDs)
  self.PlayQueue = self.PlayQueue or {}
  local ScenarioInstanceNum = #ScenarioInstanceIDs
  for i, v in ipairs(ScenarioInstanceIDs) do
    local ScenarioType = self:GetScenarioType(v)
    if nil == ScenarioType then
      self:LogDetail("s_Common_Scenario:AddPlayList: Try to Add Not Exist Scenario to PlayList. ID:" .. v, self.LogVerbosity.Warning, true)
    elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
      if i == ScenarioInstanceNum then
        self.PendingScenarioInstanceIdF = v
      else
        self:LogDetail(v .. ": F-type Scenario can only be placed at the end in the PlayList.", self.LogVerbosity.Warning, true)
      end
    elseif ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      self:LogDetail(v .. ": D-type Scenario can not be placed in the PlayList.", self.LogVerbosity.Warning, true)
    elseif self.PlayQueue[#self.PlayQueue] == v then
      self:LogDetail("s_Common_Scenario:AddPlayList: Try to Add Same Scenario to PlayList Next To Each Other. ID:" .. v, self.LogVerbosity.Warning, true)
    else
      table.insert(self.PlayQueue, v)
    end
  end
end

function s_Common_Scenario:OnDTypeScenarioStateChanged(bDisabled)
  if bDisabled then
    self:DTypeHideInScenarioState(true)
  else
    self:DTypeShowOutScenarioState(true)
  end
end

function s_Common_Scenario:OnUnInitialize()
  self:LogDetail("s_Common_Scenario:OnUnInitialize")
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
  self.PrepareManager:OnUnInitialize()
  self.ScenarioCppObjectCaches:OnUninitialize()
  if self.DTypeScenarioEnableHandle then
    if self.SystemStateObserver then
      self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.DTypeScenarioEnableHandle)
    end
    self.DTypeScenarioEnableHandle = nil
  end
  if self.ScenarioGameplaySystemDelegate then
    self.ScenarioGameplaySystemDelegate:UnBind()
  end
  if nil ~= self.NetReconnectingEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingEventID)
    self.NetReconnectingEventID = nil
  end
  if nil ~= self.NetReconnectAckEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckEventID)
    self.NetReconnectAckEventID = nil
  end
  if nil ~= self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  self:CleanSetIgnoreCameraTrace()
end

function s_Common_Scenario:InFight()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule and RoleManagerModule:GetRoleOuterState() == UE.ESPRoleState.Battle then
    return true
  end
  return false
end

function s_Common_Scenario:ApplyDTypeEscapeOverride(ScenarioPhasePOI, TargetPOIState)
  local WEE = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil == WEE or not WEE:IsInBattle() then
    return
  end
  local bWantDVisible = ScenarioPhasePOI ~= _SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal and TargetPOIState[_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.SceneNPC] == true
  if bWantDVisible then
    self:LogDetail(string.format("s_Common_Scenario:ApplyDTypeEscapeOverride PhasePOI: %d, Visible", ScenarioPhasePOI))
    self:DTypeRestartOutFight()
    self:DTypeShowOutScenarioState(false)
  elseif not self.DPlayerManager.ScenarioFrameManager.bScenarioHiding then
    self:DTypeStartToEscape()
  end
end

function s_Common_Scenario:GetGameFunctionalTypeByPOIType(POIType)
  local ScenarioPOIVisibility = _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility
  local GameFunctionalType = _SP.DataManager.DataEnumTypeConfig.GameFunctionalType
  if POIType == ScenarioPOIVisibility.NormalConversationNPC then
    return GameFunctionalType.ConversationNPC
  elseif POIType == ScenarioPOIVisibility.NPCMonster then
    return GameFunctionalType.NPCMonster
  elseif POIType == ScenarioPOIVisibility.NPCFlow then
    return GameFunctionalType.NPCFlow
  elseif POIType == ScenarioPOIVisibility.SceneNPC then
    return GameFunctionalType.DTypeScenario
  elseif POIType == ScenarioPOIVisibility.Billboard then
    return GameFunctionalType.Billboard
  elseif POIType == ScenarioPOIVisibility.Puzzle then
    return GameFunctionalType.Puzzle
  elseif POIType == ScenarioPOIVisibility.CollectionObject then
    return GameFunctionalType.CollectionObject
  elseif POIType == ScenarioPOIVisibility.Tram then
    return GameFunctionalType.Tram
  elseif POIType == ScenarioPOIVisibility.CableCar then
    return GameFunctionalType.CableCar
  elseif POIType == ScenarioPOIVisibility.NPCBubble then
    return GameFunctionalType.NPCBubble
  elseif POIType == ScenarioPOIVisibility.AirWall then
    return GameFunctionalType.AirWall
  elseif POIType == ScenarioPOIVisibility.NPCCrowd then
    return GameFunctionalType.NPCCrowd
  elseif POIType == ScenarioPOIVisibility.NPCInfo then
    return GameFunctionalType.NPCInfo
  elseif POIType == ScenarioPOIVisibility.SpecialMoveInteracting then
    return GameFunctionalType.SpecialMoveInteracting
  elseif POIType == ScenarioPOIVisibility.DungeonNPC then
    return GameFunctionalType.DungeonNPC
  elseif POIType == ScenarioPOIVisibility.TrafficFlow then
    return GameFunctionalType.TrafficFlow
  elseif POIType == ScenarioPOIVisibility.Elevator then
    return GameFunctionalType.Elevator
  end
  return POIType
end

function s_Common_Scenario:ResetPOIVisibility()
  if self.CurrentPOIVisibility and self.SystemStateObserver then
    for POIType, State in pairs(self.CurrentPOIVisibility) do
      if false == State then
        local GFT = self:GetGameFunctionalTypeByPOIType(POIType)
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(GFT, false, "s_Common_Scenario")
        self.CurrentPOIVisibility[POIType] = true
      end
    end
  end
end

function s_Common_Scenario:SwitchPOIVisibility(ScenarioPhasePOI, VisiblePOIs)
  self:LogDetail(string.format("s_Common_Scenario:SwitchPOIVisibility ScenarioPhasePOI: %d, VisiblePOIs: %s", ScenarioPhasePOI, _SP.TableToString(VisiblePOIs)))
  local inFight = self:InFight()
  if inFight then
    self:LogDetail("s_Common_Scenario:SwitchPOIVisibility ESPRoleState.Battle", self.LogVerbosity.Log, true)
  end
  if not self.SystemStateObserver then
    self:LogDetail("s_Common_Scenario:SwitchPOIVisibility no SystemStateObserver", self.LogVerbosity.Warning, true)
    return
  end
  local InFightAllowedPOITypes = {
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.CollectionObject] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NormalConversationNPC] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NPCFlow] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.SpecialMoveInteracting] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NPCMonster] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.Tram] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.CableCar] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.TrafficFlow] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.AirWall] = true,
    [_SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.Elevator] = true
  }
  local TargetPOIState = {}
  if VisiblePOIs then
    local BigWorldConfig = self.DefaultPOIVisibilityConfig[_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal]
    for ScenarioPOIVisibility, _ in pairs(BigWorldConfig) do
      TargetPOIState[ScenarioPOIVisibility] = false
    end
    if VisiblePOIs then
      local bAll
      for _, VisiblePOI in pairs(VisiblePOIs) do
        if VisiblePOI == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.All then
          bAll = true
          break
        end
        TargetPOIState[VisiblePOI] = true
      end
      if bAll then
        for ScenarioPOIVisibility, _ in pairs(BigWorldConfig) do
          TargetPOIState[ScenarioPOIVisibility] = true
        end
      end
    end
  elseif self.DefaultPOIVisibilityConfig[ScenarioPhasePOI] then
    TargetPOIState = self.DefaultPOIVisibilityConfig[ScenarioPhasePOI]
  end
  self:ApplyDTypeEscapeOverride(ScenarioPhasePOI, TargetPOIState)
  for POIType, Visibility in pairs(TargetPOIState) do
    if inFight and not InFightAllowedPOITypes[POIType] and Visibility then
    elseif self.CurrentPOIVisibility[POIType] ~= Visibility then
      self:LogDetail(string.format("s_Common_Scenario:SwitchPOIVisibility UpdateSystemDisableStateDirectly: POIType: %d, DisableState: %s", POIType, not Visibility))
      if POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NormalConversationNPC then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NPCMonster then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NPCFlow then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCFlow, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.SceneNPC then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.Billboard then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.Puzzle then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Puzzle, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.CollectionObject then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CollectionObject, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.DungeonNPC then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DungeonNPC, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.Tram then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Tram, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.CableCar then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CableCar, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NPCBubble then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCBubble, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.AirWall then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.AirWall, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NPCCrowd then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCCrowd, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.NPCInfo then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCInfo, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.SpecialMoveInteracting then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.SpecialMoveInteracting, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.TrafficFlow then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.TrafficFlow, not Visibility, "s_Common_Scenario")
      elseif POIType == _SP.DataManager.DataEnumTypeConfig.ScenarioPOIVisibility.Elevator then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Elevator, not Visibility, "s_Common_Scenario")
      end
      self.CurrentPOIVisibility[POIType] = Visibility
    end
  end
end

function s_Common_Scenario:PauseOrResumeVideo()
  if self.OnlyPlayingPlayer == nil or self.OnlyPlayingPlayer.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
    self:LogDetail("s_Common_Scenario:PauseOrResumeVideo: OnlyPlayingPlayer is nil or ScenarioType is not A", self.LogVerbosity.Warning, true)
    return
  end
  local APlayer = self.OnlyPlayingPlayer
  if APlayer:IsVideoPlaying() then
    APlayer:PauseVideo()
  else
    APlayer:ResumeVideo()
  end
end

function s_Common_Scenario:SetBlockControllerPlayNonFScenario(bBlock)
  self.bGMBlockControllerPlayNonFScenario = true == bBlock
  self:LogDetail(string.format("s_Common_Scenario:SetBlockControllerPlayNonFScenario: %s", tostring(self.bGMBlockControllerPlayNonFScenario)))
end

function s_Common_Scenario:JumpVideoTime(Time)
  if self.OnlyPlayingPlayer == nil or self.OnlyPlayingPlayer.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.A then
    self:LogDetail("s_Common_Scenario:JumpVideoTime: OnlyPlayingPlayer is nil or ScenarioType is not A", self.LogVerbosity.Warning, true)
    return
  end
  local APlayer = self.OnlyPlayingPlayer
  APlayer:JumpVideoTime(Time)
end

function s_Common_Scenario:PlayStateAudioForward(ScenarioInstanceID)
end

function s_Common_Scenario:IsOnlyScenarioPlaying(ScenarioInstanceID)
  if not self.PlayQueue or 0 == #self.PlayQueue then
    return false
  end
  return self.PlayQueue[1] == ScenarioInstanceID
end

function s_Common_Scenario:ManualScriptGC()
  self:LogDetail("s_Common_Scenario:ManualScriptGC Start ---------------------")
  local GCManager = UE.USPGCManager.Get(_SP.GetWorld())
  if nil == GCManager then
    _SP.Logger.LogError("s_Common_Scenario:ManualScriptGC GCManager is nil.")
    return
  end
  GCManager:ForceTriggerFullGC()
  self:LogDetail("s_Common_Scenario:ManualScriptGC End ---------------------")
end

function s_Common_Scenario:EnableDPlayerSplitFrame(Enable)
  self:LogDetail(string.format("s_Common_Scenario:EnableDPlayerSplitFrame: Enable: %s", Enable))
  self.DPlayerManager:DisableSplitFrame(not Enable)
end

function s_Common_Scenario:EnableDPlayerVisualDebug(Enable)
  if self.DPlayerManager.ScenarioFrameManager ~= nil then
    self.DPlayerManager.ScenarioFrameManager:EnableDPlayerVisualDebug(Enable)
  end
end

function s_Common_Scenario:OnReconnecting()
  if self.OnlyPlayingPlayer then
    if self.ParentSubModule.SubSystems.ScenarioUISys:GetSkipUIOpenState() == true then
      return
    end
    self.OnlyPlayingPlayer:SetPlayerPause(true)
  end
end

function s_Common_Scenario:ReconnectAck()
end

function s_Common_Scenario:OnEstablish()
  if self.OnlyPlayingPlayer then
    if self.ParentSubModule.SubSystems.ScenarioUISys:GetSkipUIOpenState() == true then
      return
    end
    self.OnlyPlayingPlayer:SetPlayerPause(false)
  end
end

function s_Common_Scenario:GetPreviewGender()
  return self.PreviewGender
end

function s_Common_Scenario:SetPreviewGender(value)
  if value == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE or value == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    self.PreviewGender = value
  else
    self.PreviewGender = nil
  end
  UE.USPAudioSystem.ClearExternalSourceCache_CPP(_SP.GetWorld())
  local Gender = self.PreviewGender
  if nil == Gender then
    local PlayerInfo = _SP.NetWork:GetPlayerInfo()
    if nil ~= PlayerInfo then
      Gender = PlayerInfo.gender
    end
  end
  if Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
    _SP.AudioUtil.PlayAudioAt2DSync(30419)
  elseif Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    _SP.AudioUtil.PlayAudioAt2DSync(30420)
  end
  self:LogDetail(string.format("s_Common_Scenario:SetPreviewGender %s", self.PreviewGender))
end

function s_Common_Scenario:SetLoadingBlockMusic(state)
  if state then
    _SP.MusicManager:Acquire("Freeze:ScenarioLoading")
  else
    _SP.MusicManager:Release("Freeze:ScenarioLoading")
  end
end

function s_Common_Scenario:SetBlackScreenBlockMusic(state)
  if state then
    _SP.MusicManager:PushOverlay("BlackScreen", "Scenario")
  else
    _SP.MusicManager:PopOverlay("BlackScreen", "Scenario")
  end
end

function s_Common_Scenario:SetScenarioSessionMusic(bEnter)
  if bEnter then
    _SP.MusicManager:PushOverlay("ScenarioSession", "Scenario")
  else
    _SP.MusicManager:PopOverlay("ScenarioSession", "Scenario")
  end
end

function s_Common_Scenario:GetDialogueCameraTrans()
  if self.OnlyPlayingPlayer and self.OnlyPlayingPlayer.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.G and self.OnlyPlayingPlayer.Status == self.PlayerTemplate.StatusEnum.Playing then
    return self.OnlyPlayingPlayer:GetDialogueCameraTrans()
  end
  return nil
end

function s_Common_Scenario:GetInstanceNormalPOIVisibilityConfig(ScenarioInstanceID)
  local Player = ScenarioInstanceID and self.Players[ScenarioInstanceID]
  if Player then
    return Player:GetInstanceNormalPOIVisibilityConfig()
  end
  return nil
end

function s_Common_Scenario:GMForcePOIVisibility(bInvisibleAll, InvisiblePOIs)
end

return s_Common_Scenario
