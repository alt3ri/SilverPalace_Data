local s_Common_SPSequenceManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local OneShotOutEvent_Prepare = 0
local OneShotOutEvent_StartBattle = 1
local OneShotOutEvent_PreStart = 2
local OneShotOutEvent_Start = 3
local OneShotOutEvent_End = 4
local OneShotInEvent_Prepare = 0
local OneShotInEvent_Start = 1
local OneShotInEvent_End = 2
local SPREAD_COMPLETION_KICK_INTERVAL_SEC = 0.2

function s_Common_SPSequenceManager:OnConstruct()
  self.InitWaitingHandle = nil
  self.SystemConfigLoadEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPSequenceConfigLoadFinish, self, self.OnConfigLoadFinish)
  self.SPLevelSequenceLoadFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPLevelSequenceLoadFinish, self, self.OnSPLevelSequenceLoadFinish)
  self.SPLevelSequenceStopedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPSequenceStoped, self, self.OnSPSequenceStopedCallback)
  self.SPReceiveSequenceEventEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPSequenceEvent, self, self.OnSPSequenceEvent)
  self.SPSequenceCameraLocationUpdateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSequenceCameraLocationUpdate, self, self.OnSequenceCameraLocationUpdate)
  self.SPSequenceCameraLocationUpdateFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSequenceCameraLocationUpdateFinish, self, self.OnSequenceCameraLocationUpdateFinish)
  self.SPSequenceUnloadedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPLevelSequenceUnloadFinish, self, self.OnSPSequenceUnloadFinish)
  if nil ~= _SP.SceneManager then
    self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  else
    _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:OnConstruct, can't register OnMainLevelSwitchStateChange because can't find _SP.SceneManager"))
  end
  self.LoadedCallbacks = {}
  self.UnloadedCallbacks = {}
  self.OnSequenceStoped = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSequenceMarkEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSequenceEventDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSequenceEventDelegates = {}
  self.OnSequenceCameraLocationUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSequenceCameraLocationUpdateDelegates = {}
  self.OnSequenceCameraLocationUpdateFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSequenceCameraLocationUpdateFinishDelegates = {}
  self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Skin
  self.HorseTeamSequenceID = nil
  self.HorseTeamTransitionMap = nil
  self._poll_accum = 0
  self._poll_loading_ids = {}
end

function s_Common_SPSequenceManager:OnInitialize()
end

function s_Common_SPSequenceManager:OnUnInitialize()
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnUnInitialize"))
  _SP.CppEventCenter:UnRegisterCppEvent(self.SystemConfigLoadEventID)
  self.SystemConfigLoadEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.SPLevelSequenceLoadFinishEventID)
  self.SPLevelSequenceLoadFinishEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.SPLevelSequenceStopedEventID)
  self.SPLevelSequenceStopedEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.SPReceiveSequenceEventEventID)
  self.SPReceiveSequenceEventEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.SPSequenceCameraLocationUpdateEventID)
  self.SPSequenceCameraLocationUpdateEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.SPSequenceCameraLocationUpdateFinishEventID)
  self.SPSequenceCameraLocationUpdateFinishEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.SPSequenceUnloadedEventID)
  self.SPSequenceUnloadedEventID = nil
  for key, value in pairs(self.LoadedCallbacks) do
    if nil ~= value then
      value:RemoveAll()
    end
  end
  for key, value in pairs(self.UnloadedCallbacks) do
    if nil ~= value then
      value:RemoveAll()
    end
  end
  self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Skin
  self.HorseTeamSequenceID = nil
  self.HorseTeamTransitionMap = nil
  self._poll_accum = 0
  self._poll_loading_ids = {}
end

function s_Common_SPSequenceManager:OnClear(WaitingList)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnClear"))
end

function s_Common_SPSequenceManager:OnCoreTick(delta_time)
  self:_PollSpreadCompletionKick(delta_time)
end

function s_Common_SPSequenceManager:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnMainLevelSwitchStateChange, %s, %s", tostring(SwitchToTargetModuleType), tostring(ArriveState)))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil == SPSequenceManager then
    _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:OnMainLevelSwitchStateChange SPSequenceManager not found"))
    return
  end
  local SwitchState = UE.ESPGameMainLevelSwitchState
  if ArriveState == SwitchState.AfterTravelMainLevel then
    self.InitWaitingHandle = StateWaitingList:RegisterWaitingList("SPSequenceManager")
    SPSequenceManager:AsyncLoadSystemConfigData(self.ParentSubModule.SubModuleConfig.LevelSequenceDataAssetConfigPath)
    SPSequenceManager:ActiveSystem()
    _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnMainLevelSwitchStateChange, ArriveState=AfterTravelMainLevel"))
  elseif ArriveState == SwitchState.BeforeTravelToEmptyLevel then
    SPSequenceManager:DeactiveSystem()
    if nil ~= _SP.SceneManager then
      _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
      self.SwitchLevelEventHandle = nil
    end
    _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnMainLevelSwitchStateChange, ArriveState=BeforeTravelToEmptyLevel"))
  end
end

function s_Common_SPSequenceManager:RegisterSPSequenceLoadedCallback(sequenceid, luaobj, callback)
  if self.LoadedCallbacks[sequenceid] == nil then
    self.LoadedCallbacks[sequenceid] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.LoadedCallbacks[sequenceid]:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSPSequenceLoadedCallback(sequenceid, BindID)
  if self.LoadedCallbacks[sequenceid] ~= nil and nil ~= BindID then
    self.LoadedCallbacks[sequenceid]:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:RegisterSPSequenceUnloadedCallback(sequenceid, luaobj, callback)
  if self.UnloadedCallbacks[sequenceid] == nil then
    self.UnloadedCallbacks[sequenceid] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.UnloadedCallbacks[sequenceid]:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSPSequenceUnloadedCallback(sequenceid, BindID)
  if self.UnloadedCallbacks[sequenceid] ~= nil and nil ~= BindID then
    self.UnloadedCallbacks[sequenceid]:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:RegisterSPSequenceStopedCallback(luaobj, callback)
  return self.OnSequenceStoped:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSPSequenceStopedCallback(BindID)
  if nil ~= BindID and nil ~= self.OnSequenceStoped then
    self.OnSequenceStoped:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:OnConfigLoadFinish()
  if self.InitWaitingHandle ~= nil then
    self.InitWaitingHandle:OnWaitingOver()
  end
  self.InitWaitingHandle = nil
end

function s_Common_SPSequenceManager:_PollSpreadCompletionKick(delta_time)
  if not next(self._poll_loading_ids) then
    return
  end
  local any_loading = false
  for id in pairs(self._poll_loading_ids) do
    if self:IsSPSequenceLoading(id) then
      any_loading = true
    else
      self._poll_loading_ids[id] = nil
    end
  end
  if not any_loading then
    self._poll_accum = 0
    return
  end
  self._poll_accum = self._poll_accum + delta_time
  if self._poll_accum < SPREAD_COMPLETION_KICK_INTERVAL_SEC then
    return
  end
  self._poll_accum = 0
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager and nil ~= SPSequenceManager.OnStreamingLevelLoaded then
    SPSequenceManager:OnStreamingLevelLoaded(-1)
  end
end

function s_Common_SPSequenceManager:_BeginSpreadCompletionPoll(SequenceID)
  if nil == SequenceID then
    return
  end
  self._poll_loading_ids[SequenceID] = true
end

function s_Common_SPSequenceManager:HasSPSequenceLoaded(SequenceID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:HasSPSequenceLoaded(SequenceID)
  end
  return false
end

function s_Common_SPSequenceManager:IsSPSequenceLoading(SequenceID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:IsSPSequenceLoading(SequenceID)
  end
  return false
end

function s_Common_SPSequenceManager:IsSequencePlaying(SequenceID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:IsSequencePlaying(SequenceID)
  end
  return false
end

function s_Common_SPSequenceManager:LoadSPSequence(SequenceID, LoadInfo)
  if nil == LoadInfo then
    _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:LoadSPSequence %s, Please provide LoadInfo", tostring(SequenceID)))
  end
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:LoadSPSequence %s, LoadInfo: %s", tostring(SequenceID), tostring(LoadInfo)))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if SPSequenceManager:LoadSPSequence(SequenceID) then
      self:_BeginSpreadCompletionPoll(SequenceID)
      return true
    else
      _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:LoadSPSequence Failed with SequenceID(%s), LoadInfo: %s", tostring(SequenceID), tostring(LoadInfo)))
    end
  end
  return false
end

function s_Common_SPSequenceManager:LoadSPTeamBuildSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:LoadSPTeamBuildSequence ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if SPSequenceManager:LoadSPSequence(SequenceID) then
      self:_BeginSpreadCompletionPoll(SequenceID)
      return true
    else
      _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:LoadSPTeamBuildSequence Failed with SequenceID(%s)", tostring(SequenceID)))
    end
  end
  return false
end

function s_Common_SPSequenceManager:LoadSPCharacterShowSequence(SequenceID, CharacterID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:LoadSPCharacterShowSequence ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if SPSequenceManager:LoadSPSequence(SequenceID) then
      self:_BeginSpreadCompletionPoll(SequenceID)
      return true
    else
      _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:LoadSPCharacterShowSequence Failed with SequenceID(%s), CharacterID(%s)", tostring(SequenceID), tostring(CharacterID)))
    end
  end
  return false
end

function s_Common_SPSequenceManager:LoadSPShopSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:LoadSPShopSequence SequenceID(%s)", tostring(SequenceID)))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if SPSequenceManager:LoadSPSequence(SequenceID) then
      self:_BeginSpreadCompletionPoll(SequenceID)
      return true
    else
      _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:LoadSPShopSequence Failed with SequenceID(%s)", tostring(SequenceID)))
    end
  end
  return false
end

function s_Common_SPSequenceManager:LoadSPEstatesSequence(SequenceID, EstatesInfo)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:LoadSPEStatesSequence SequenceID(%s), EstatesInfo(%s)", tostring(SequenceID), EstatesInfo))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if SPSequenceManager:LoadSPSequence(SequenceID) then
      self:_BeginSpreadCompletionPoll(SequenceID)
      return true
    else
      _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:LoadSPEStatesSequence Failed with SequenceID(%s), EstatesInfo(%s)", tostring(SequenceID), EstatesInfo))
    end
  end
  return false
end

function s_Common_SPSequenceManager:PreAddToWorld(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:PreAddToWorld ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:PreAddToWorld(SequenceID)
  end
end

function s_Common_SPSequenceManager:UnPreAddToWorld(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:UnPreAddToWorld ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:UnPreAddToWorld(SequenceID)
  end
end

function s_Common_SPSequenceManager:PrestreamTextures(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:PrestreamTextures ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:PrestreamTextures(SequenceID)
  end
end

function s_Common_SPSequenceManager:UnPrestreamTextures(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:UnPrestreamTextures ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:UnPrestreamTextures(SequenceID)
  end
end

function s_Common_SPSequenceManager:PlaySPSequence(SequenceID, Location, Rotation)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:PlaySPSequence ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:PlaySPSequence(SequenceID, Location, Rotation)
  end
end

function s_Common_SPSequenceManager:SetSceneCaptureRelativeLocation(RelativeLocation)
  if nil == RelativeLocation then
    return false
  end
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:SetSceneCaptureRelativeLocation(_SP.TypeConversion.toUEVector(RelativeLocation))
  end
  return false
end

function s_Common_SPSequenceManager:SetSceneCaptureRelativeLocationX(X)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    local NewRelativeLocation = _SP.BaseType.FVector:new(X, 0, 0)
    return SPSequenceManager:SetSceneCaptureRelativeLocation(_SP.TypeConversion.toUEVector(NewRelativeLocation))
  end
  return false
end

function s_Common_SPSequenceManager:PlaySPEstatesSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:PlaySPEstatesSequence ") .. tostring(SequenceID))
  local OutUIPosition, OutUIRotator
  local FoundUIAnchor = false
  local OutUISpawnTime = 0.0
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    self:PlaySPSequence(SequenceID)
    local UEVector, UERotator, UITime
    FoundUIAnchor, UEVector, UERotator = SPSequenceManager:GetEstates3DUITrasform(SequenceID)
    if FoundUIAnchor then
      OutUIPosition = _SP.TypeConversion.toLuaVector(UEVector)
      OutUIRotator = _SP.TypeConversion.toLuaRotator(UERotator)
    end
    OutUISpawnTime = SPSequenceManager:GetEstatesUISpawnTime(SequenceID)
    _SP.Logger.Log(string.format("s_Common_SPSequenceManager:PlaySPEstatesSequence UISpawnTime = ") .. tostring(OutUISpawnTime))
  end
  return FoundUIAnchor, OutUIPosition, OutUIRotator, OutUISpawnTime
end

function s_Common_SPSequenceManager:BScenario_JumpTo(InSequenceID, EventID, Reason)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_JumpTo Request jump to event %d by reason %s on Sequence[%d]", EventID, Reason, InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:BScenario_JumpTo(InSequenceID, EventID)
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_StartQTE(InSequenceID, InQTEStartEventID, InQTEFinishEventID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_StartQTE Request Start QTE by event [%d, %d] on Sequence[%d]", InQTEStartEventID, InQTEFinishEventID, InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:BScenario_StartQTE(InSequenceID, InQTEStartEventID, InQTEFinishEventID)
  end
  return -1
end

function s_Common_SPSequenceManager:BScenario_FinishQTE(InSequenceID, InQTEHandle)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_FinishQTE Request Finish QTE by handle[%d] on Sequence[%d]", InQTEHandle, InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:BScenario_FinishQTE(InSequenceID, InQTEHandle)
  end
  return false
end

function s_Common_SPSequenceManager:SetSPSequencePlayRate(InSequenceID, PlayRate)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:SetSPSequencePlayRate PlayRate[%s] on Sequence[%d]", PlayRate, InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if not SPSequenceManager then
    return
  end
  SPSequenceManager:SetSPSequencePlayRate(InSequenceID, PlayRate)
end

function s_Common_SPSequenceManager:BScenario_BindCommonActor(InSequenceID, InActor, InBindID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_BindCommonActor Request bind actor [%s] to sequence [%d] by id [%d]", tostring(InActor), InSequenceID, InBindID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:SetCommonOneShotOutActor(InSequenceID, InActor, InBindID)
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_UnbindCommonActor(InSequenceID, InBindID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_UnbindCommonActor Request unbind actors from sequence [%d] by id [%d]", InSequenceID, InBindID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:UnsetCommonOneShotOutActor(InSequenceID, InBindID)
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotOutPrepareEvent(InSequenceID, Location, Rotation)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotOutPrepareEvent Request OneShotOutPrepare on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if nil == Location then
      Location = _SP.BaseType.FVector:new(0, 0, 0)
    end
    if nil == Rotation then
      Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
    end
    return SPSequenceManager:BScenario_TriggerOneShotOutEvent(InSequenceID, OneShotOutEvent_Prepare, _SP.TypeConversion.toUEVector(Location), _SP.TypeConversion.toUERotator(Rotation))
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotOutStartBattleEvent(InSequenceID, Location, Rotation)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotOutStartBattleEvent Request OneShotOutStartBattle on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if nil == Location then
      Location = _SP.BaseType.FVector:new(0, 0, 0)
    end
    if nil == Rotation then
      Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
    end
    return SPSequenceManager:BScenario_TriggerOneShotOutEvent(InSequenceID, OneShotOutEvent_StartBattle, _SP.TypeConversion.toUEVector(Location), _SP.TypeConversion.toUERotator(Rotation))
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotOutPreStartEvent(InSequenceID, Location, Rotation)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotOutPreStartEvent Request OneShotOutPreStart on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if nil == Location then
      Location = _SP.BaseType.FVector:new(0, 0, 0)
    end
    if nil == Rotation then
      Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
    end
    return SPSequenceManager:BScenario_TriggerOneShotOutEvent(InSequenceID, OneShotOutEvent_PreStart, _SP.TypeConversion.toUEVector(Location), _SP.TypeConversion.toUERotator(Rotation))
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotOutStartEvent(InSequenceID, Location, Rotation)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotOutStartEvent Request OneShotOutStart on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if nil == Location then
      Location = _SP.BaseType.FVector:new(0, 0, 0)
    end
    if nil == Rotation then
      Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
    end
    return SPSequenceManager:BScenario_TriggerOneShotOutEvent(InSequenceID, OneShotOutEvent_Start, _SP.TypeConversion.toUEVector(Location), _SP.TypeConversion.toUERotator(Rotation))
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotOutEndEvent(InSequenceID, Location, Rotation)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotOutEndEvent Request OneShotOutEnd on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    if nil == Location then
      Location = _SP.BaseType.FVector:new(0, 0, 0)
    end
    if nil == Rotation then
      Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
    end
    return SPSequenceManager:BScenario_TriggerOneShotOutEvent(InSequenceID, OneShotOutEvent_End, _SP.TypeConversion.toUEVector(Location), _SP.TypeConversion.toUERotator(Rotation))
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotInPrepareEvent(InSequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotInPrepareEvent Request OneShotInPrepare on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:BScenario_TriggerOneShotInEvent(InSequenceID, OneShotInEvent_Prepare)
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotInStartEvent(InSequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotInStartEvent Request OneShotInStart on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:BScenario_TriggerOneShotInEvent(InSequenceID, OneShotInEvent_Start)
  end
  return false
end

function s_Common_SPSequenceManager:BScenario_TriggerOneShotInEndEvent(InSequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:BScenario_TriggerOneShotInEndEvent Request OneShotInEnd on sequence %d", InSequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:BScenario_TriggerOneShotInEvent(InSequenceID, OneShotInEvent_End)
  end
  return false
end

function s_Common_SPSequenceManager:TeamBuilder_MainToSingle(SlotID, HeightID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:TeamBuilder_MainToSingle(SlotID, HeightID)
  end
end

function s_Common_SPSequenceManager:TeamBuilder_SingleToMain(SlotID, HeightID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:TeamBuilder_SingleToMain(SlotID, HeightID)
  end
end

function s_Common_SPSequenceManager:TeamBuilder_ChangeCharacter(Character, SlotID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:TeamBuilder_ChangeCharacter(Character, SlotID)
  end
end

function s_Common_SPSequenceManager:TeamBuilder_PlayIntro()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:TeamBuilder_PlayIntro()
  end
end

function s_Common_SPSequenceManager:TeamBuilder_PlaySwitch()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:TeamBuilder_PlaySwitch()
  end
end

function s_Common_SPSequenceManager:TeamBuilder_ChangeHeight(SlotID, FromHeightID, ToHeightID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:TeamBuilder_ChangeHeight(SlotID, FromHeightID, ToHeightID)
  end
end

function s_Common_SPSequenceManager:HorseTeam_SetHorse(HorseActor)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_SetHorse(HorseActor)
  end
end

function s_Common_SPSequenceManager:HorseTeam_SetPlayer(PlayerActor)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_SetPlayer(PlayerActor)
  end
end

function s_Common_SPSequenceManager:HorseTeam_MainToObserve()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_MainToObserve()
  end
end

function s_Common_SPSequenceManager:HorseTeam_ObserveToMain()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_ObserveToMain()
  end
end

function s_Common_SPSequenceManager:HorseTeam_AttrsToSkin()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_AttrsToSkin()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Skin
  end
end

function s_Common_SPSequenceManager:HorseTeam_SkinToAttrs()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_SkinToAttrs()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Attrs
  end
end

function s_Common_SPSequenceManager:HorseTeam_AttrsToTalent()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_AttrsToTalent()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Talent
  end
end

function s_Common_SPSequenceManager:HorseTeam_TalentToAttrs()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_TalentToAttrs()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Attrs
  end
end

function s_Common_SPSequenceManager:HorseTeam_SkinToTalent()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_SkinToTalent()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Talent
  end
end

function s_Common_SPSequenceManager:HorseTeam_TalentToSkin()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_TalentToSkin()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Skin
  end
end

function s_Common_SPSequenceManager:HorseTeam_SkinToObserve()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_SkinToObserve()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Observe
  end
end

function s_Common_SPSequenceManager:HorseTeam_ObserveToSkin()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HorseTeam_ObserveToSkin()
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Skin
  end
end

function s_Common_SPSequenceManager:EnsureHorseTeamTransitionMap()
  if self.HorseTeamTransitionMap then
    return
  end
  local State = self.ParentSubModule.SubModuleConfig.HorseTeamState
  self.HorseTeamTransitionMap = {
    [State.Attrs] = {
      [State.Skin] = self.HorseTeam_AttrsToSkin,
      [State.Talent] = self.HorseTeam_AttrsToTalent
    },
    [State.Skin] = {
      [State.Attrs] = self.HorseTeam_SkinToAttrs,
      [State.Talent] = self.HorseTeam_SkinToTalent,
      [State.Observe] = self.HorseTeam_SkinToObserve
    },
    [State.Talent] = {
      [State.Attrs] = self.HorseTeam_TalentToAttrs,
      [State.Skin] = self.HorseTeam_TalentToSkin
    },
    [State.Observe] = {
      [State.Skin] = self.HorseTeam_ObserveToSkin
    }
  }
end

function s_Common_SPSequenceManager:HorseTeam_ToState(StateID)
  if nil == StateID or self.HorseTeamState == StateID then
    return
  end
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    local SequenceID = SPSequenceManager:GetCurrentPlayingExclusiveSPSequenceID()
    if nil ~= SequenceID and SequenceID > 0 then
      self.HorseTeamSequenceID = SequenceID
    end
  end
  self:EnsureHorseTeamTransitionMap()
  local FromMap = self.HorseTeamTransitionMap[self.HorseTeamState]
  local Direct = FromMap and FromMap[StateID]
  if Direct then
    Direct(self)
    return
  end
  _SP.Logger.LogError(string.format("s_Common_SPSequenceManager:HorseTeam_ToState unsupported From=%s To=%s", tostring(self.HorseTeamState), tostring(StateID)))
end

function s_Common_SPSequenceManager:Constellation_JumpTo(FromSlot, ToSlot)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:Constellation_Switch(FromSlot, ToSlot)
  end
end

function s_Common_SPSequenceManager:GetConstellationSlotUILocations()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    local posMap = UE.TMap(0, UE.FVector2D(0, 0))
    SPSequenceManager:GetConstellationStarUILocations(posMap)
    return posMap:ToTable()
  end
end

function s_Common_SPSequenceManager:StopSPSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:StopSPSequence ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:StopSPSequence(SequenceID)
  end
end

function s_Common_SPSequenceManager:PauseSPSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:PauseSPSequence ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:PauseSPSequence(SequenceID)
  end
end

function s_Common_SPSequenceManager:ResumeSPSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:ResumeSPSequence ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:ResumeSPSequence(SequenceID)
  end
end

function s_Common_SPSequenceManager:HideSPSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:HideSPSequence %s", tostring(SequenceID)))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:HideSPSequence(SequenceID)
  end
end

function s_Common_SPSequenceManager:UnLoadSPSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:UnLoadSPSequence ") .. tostring(SequenceID))
  if nil == SequenceID then
    _SP.Logger.LogWarn(string.format("s_Common_SPSequenceManager:UnLoadSPSequence Call Unload with sequence id == nil"))
  end
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:UnLoadSPSequence(SequenceID, false)
  end
end

function s_Common_SPSequenceManager:GetCurrentPlayingExclusiveSPSequenceID()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:GetCurrentPlayingExclusiveSPSequenceID()
  end
  return -1
end

function s_Common_SPSequenceManager:GetSPSequenceAsyncLoadBeginTime(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:GetSPSequenceAsyncLoadBeginTime ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:GetSPSequenceAsyncLoadBeginTime(SequenceID, false)
  end
  return 0
end

function s_Common_SPSequenceManager:GetSPSequenceAsyncLoadEndTime(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:GetSPSequenceAsyncLoadEndTime ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:GetSPSequenceAsyncLoadEndTime(SequenceID, false)
  end
  return 0
end

function s_Common_SPSequenceManager:GetSPSequenceAsyncLoadTime(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:GetSPSequenceAsyncLoadTime ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:GetSPSequenceAsyncLoadTime(SequenceID, false)
  end
  return 0
end

function s_Common_SPSequenceManager:GetSequencePlayingTime(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:GetSequencePlayingTime ") .. tostring(SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:GetSequencePlayingTime(SequenceID)
  end
  return 0
end

function s_Common_SPSequenceManager:GetSequenceEventExecuteTime(SequenceID, EventID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:GetSequenceEventExecuteTime ") .. tostring(SequenceID) .. ",EventID:" .. tostring(EventID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    return SPSequenceManager:GetSequenceEventExecuteTime(SequenceID, EventID)
  end
  return 0
end

function s_Common_SPSequenceManager:GetUESPSequenceManager()
  local SPSequenceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSequenceManager.StaticClass())
  return SPSequenceManager
end

function s_Common_SPSequenceManager:OnSPLevelSequenceLoadFinish(LoadedSequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnSPLevelSequenceLoadFinish ") .. tostring(LoadedSequenceID))
  if self.LoadedCallbacks[LoadedSequenceID] ~= nil then
    self.LoadedCallbacks[LoadedSequenceID]:Broadcast(LoadedSequenceID)
  end
end

function s_Common_SPSequenceManager:OnSPSequenceUnloadFinish(UnloadedSequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnSPSequenceUnloadFinish ") .. UnloadedSequenceID)
  if self.UnloadedCallbacks[UnloadedSequenceID] ~= nil then
    self.UnloadedCallbacks[UnloadedSequenceID]:Broadcast(UnloadedSequenceID)
  end
end

function s_Common_SPSequenceManager:OnSPSequenceStopedCallback(StopedSequenceID)
  if StopedSequenceID == self.HorseTeamSequenceID then
    self.HorseTeamSequenceID = nil
    self.HorseTeamState = self.ParentSubModule.SubModuleConfig.HorseTeamState.Skin
  end
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnSPSequenceStopedCallback ") .. tostring(StopedSequenceID))
  self.OnSequenceStoped:Broadcast(StopedSequenceID)
end

function s_Common_SPSequenceManager:ApplyCharacterShowSkyManagerDataAsset()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:ApplyCharacterShowSkyManagerDataAsset()
  end
end

function s_Common_SPSequenceManager:ResetBigWorldSkyManagerDataAsset()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:ResetBigWorldSkyManagerDataAsset()
  end
end

function s_Common_SPSequenceManager:RegisterSequenceMarkEvent(luaobj, callback)
  return self.OnSequenceMarkEvent:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSequenceMarkEvent(BindID)
  if nil ~= BindID and nil ~= self.OnSequenceMarkEvent then
    self.OnSequenceMarkEvent:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:RegisterSequenceEventDelegate_Deprecated(luaobj, callback)
  return self.OnSequenceEventDelegate:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSequenceEventDelegate_Deprecated(BindID)
  if nil ~= BindID and nil ~= self.OnSequenceEventDelegate then
    self.OnSequenceEventDelegate:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:OnSPSequenceEvent(CombinedEventID)
  local SequenceID = CombinedEventID & 4294967295
  local EventID = CombinedEventID >> 32
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnSPSequenceEvent %d, seq %d", EventID, SequenceID))
  if self.OnSequenceEventDelegates[SequenceID] ~= nil then
    self.OnSequenceEventDelegates[SequenceID]:Broadcast(EventID)
  end
  self.OnSequenceEventDelegate:Broadcast(EventID)
end

function s_Common_SPSequenceManager:GetSequenceCameraLocationParam(CombinedParam)
  local SequenceID = CombinedParam & 4294967295
  local HandleID = CombinedParam >> 32
  local CameraLocation, Index
  local SPSequenceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSequenceManager.StaticClass())
  if nil ~= SPSequenceManager then
    local bHasCameraLocation, OutCameraLocation, OutIndex = SPSequenceManager:ConsumeSequenceCameraLocation(HandleID)
    if bHasCameraLocation then
      CameraLocation = OutCameraLocation
      Index = OutIndex
    end
  end
  return SequenceID, HandleID, CameraLocation, Index
end

function s_Common_SPSequenceManager:OnSequenceCameraLocationUpdate(CombinedParam)
  local SequenceID, HandleID, CameraLocation, Index = self:GetSequenceCameraLocationParam(CombinedParam)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnSequenceCameraLocationUpdate seq %d, HandleID %d, CameraLocation = %s", SequenceID, HandleID, tostring(CameraLocation)))
  if self.OnSequenceCameraLocationUpdateDelegates[SequenceID] ~= nil then
    self.OnSequenceCameraLocationUpdateDelegates[SequenceID]:Broadcast(SequenceID, CameraLocation, Index)
  end
  self.OnSequenceCameraLocationUpdateDelegate:Broadcast(SequenceID, CameraLocation, Index)
end

function s_Common_SPSequenceManager:OnSequenceCameraLocationUpdateFinish(CombinedParam)
  local SequenceID, HandleID, CameraLocation, Index = self:GetSequenceCameraLocationParam(CombinedParam)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:OnSequenceCameraLocationUpdateFinish seq %d, HandleID %d, CameraLocation = %s", SequenceID, HandleID, tostring(CameraLocation)))
  if self.OnSequenceCameraLocationUpdateFinishDelegates[SequenceID] ~= nil then
    self.OnSequenceCameraLocationUpdateFinishDelegates[SequenceID]:Broadcast(SequenceID, CameraLocation, Index)
  end
  self.OnSequenceCameraLocationUpdateFinishDelegate:Broadcast(SequenceID, CameraLocation, Index)
end

function s_Common_SPSequenceManager:RegisterSequenceCameraLocationUpdateDelegate(SequenceID, luaobj, callback)
  if self.OnSequenceCameraLocationUpdateDelegates[SequenceID] == nil then
    self.OnSequenceCameraLocationUpdateDelegates[SequenceID] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.OnSequenceCameraLocationUpdateDelegates[SequenceID]:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSequenceCameraLocationUpdateDelegate(SequenceID, BindID)
  if nil ~= BindID and nil ~= self.OnSequenceCameraLocationUpdateDelegates[SequenceID] then
    self.OnSequenceCameraLocationUpdateDelegates[SequenceID]:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:RegisterSequenceCameraLocationUpdateFinishDelegate(SequenceID, luaobj, callback)
  if self.OnSequenceCameraLocationUpdateFinishDelegates[SequenceID] == nil then
    self.OnSequenceCameraLocationUpdateFinishDelegates[SequenceID] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.OnSequenceCameraLocationUpdateFinishDelegates[SequenceID]:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSequenceCameraLocationUpdateFinishDelegate(SequenceID, BindID)
  if nil ~= BindID and nil ~= self.OnSequenceCameraLocationUpdateFinishDelegates[SequenceID] then
    self.OnSequenceCameraLocationUpdateFinishDelegates[SequenceID]:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:RegisterSequenceEventDelegate(SequenceID, luaobj, callback)
  if self.OnSequenceEventDelegates[SequenceID] == nil then
    self.OnSequenceEventDelegates[SequenceID] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.OnSequenceEventDelegates[SequenceID]:Register(luaobj, callback)
end

function s_Common_SPSequenceManager:UnRegisterSequenceEventDelegate(SequenceID, BindID)
  if nil ~= BindID and nil ~= self.OnSequenceEventDelegates[SequenceID] then
    self.OnSequenceEventDelegates[SequenceID]:UnRegister(BindID)
  end
end

function s_Common_SPSequenceManager:EnableUnitTest()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:EnableUnitTest()
  end
end

function s_Common_SPSequenceManager:UnitTest_ValidateSequenceConfigs()
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:UnitTest_ValidateSequenceConfigs()
  end
end

function s_Common_SPSequenceManager:UnitTest_ValidateLoadedSequenceAsset(InSequenceID)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    SPSequenceManager:UnitTest_ValidateLoadedSequenceAsset(InSequenceID)
  end
end

function s_Common_SPSequenceManager:UnitTest_SetPlaybackPosition(InFrame)
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    _SP.Logger.Log(string.format("s_Common_SPSequenceManager:UnitTest_SetPlaybackPosition ") .. InFrame)
    SPSequenceManager:UnitTest_SetPlayBackPosition(InFrame)
  end
end

function s_Common_SPSequenceManager:UnitTest_LoadSPSequence(SequenceID)
  _SP.Logger.Log(string.format("s_Common_SPSequenceManager:UnitTest_LoadSPSequence load Sequence %d for UnitTest", SequenceID))
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager and SPSequenceManager:UnitTest_LoadSPSequence(SequenceID) then
    return true
  end
  return false
end

function s_Common_SPSequenceManager:UnitTest_GetTeamBuilderAnchorLocation(SlotIndex)
  local ResultLocations = {}
  local SPSequenceManager = self:GetUESPSequenceManager()
  if nil ~= SPSequenceManager then
    local UEVector = UE.FVector2D(0, 0)
    local HasResult = SPSequenceManager:GetTeamBuilderSlotUILocation(SlotIndex, UEVector)
    local luaVector2D = _SP.TypeConversion.toLuaVector2D(UEVector)
    return luaVector2D
  end
end

return s_Common_SPSequenceManager
