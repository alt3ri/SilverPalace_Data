local s_CSM_GT_GlobalTimeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GT_GlobalTimeSystem:OnConstruct(waitingList)
  self.CoreTickFunctionMap = {}
  self.TickFunctionHandle = 0
  self.GamePauseTrackContext = nil
end

function s_CSM_GT_GlobalTimeSystem:TESTFunc(DeltaTime)
  _SP.Logger.Log("GlobalTime:TESTFunc " .. DeltaTime)
end

function s_CSM_GT_GlobalTimeSystem:OnInitialize(waitingList)
end

function s_CSM_GT_GlobalTimeSystem:OnActive()
end

function s_CSM_GT_GlobalTimeSystem:OnClear(waitingList)
end

function s_CSM_GT_GlobalTimeSystem:OnUnInitialize()
  self.GamePauseTrackContext = nil
end

function s_CSM_GT_GlobalTimeSystem:OnCoreTick(DeltaTime)
  for handle, value in ipairs(self.CoreTickFunctionMap) do
    local DilationValue = self:QueryFixedDilationValue(value.DilationType)
    local FixedDeltaTime = DeltaTime * DilationValue
    value.RegisterTickFunc(value.LuaObj, FixedDeltaTime)
  end
end

function s_CSM_GT_GlobalTimeSystem:QueryFixedDilationValue(DilationType)
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  local DilationValue = 1.0
  if self.GlobalTimeSystemCPP ~= nil then
    local LocalDilationType = UE.ETimeDilationType.None
    if 1 == DilationType then
      LocalDilationType = UE.ETimeDilationType.AllUnits
    elseif 2 == DilationType then
      LocalDilationType = UE.ETimeDilationType.AllExceptPlayer
    end
    DilationValue = self.GlobalTimeSystemCPP:QueryGlobalTimeDilationValueOutFight(LocalDilationType)
  end
  return DilationValue
end

function s_CSM_GT_GlobalTimeSystem:QueryCurrentDilationValue()
  local CurrentDilationValue = 1.0
  if self.GlobalTimeSystemCPP == nil then
    self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  end
  if self.GlobalTimeSystemCPP ~= nil then
    CurrentDilationValue = self.GlobalTimeSystemCPP:QueryCurrentGlobalTimeDilationValue()
  end
  return CurrentDilationValue
end

function s_CSM_GT_GlobalTimeSystem:RequestGlobalTimeDilation(Type, Duration, DilationValue)
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  if self.GlobalTimeSystemCPP ~= nil then
    local DilationType = UE.ETimeDilationType.None
    if 1 == Type then
      DilationType = UE.ETimeDilationType.AllUnits
    elseif 2 == Type then
      DilationType = UE.ETimeDilationType.AllExceptPlayer
    end
    if -1 == Duration then
      Duration = 99999
    end
    return self.GlobalTimeSystemCPP:RequestGlobalTimeDilationOutFight(DilationType, Duration, DilationValue)
  end
end

function s_CSM_GT_GlobalTimeSystem:RequestCancelGlobalTimeDilation(TimeDilationKey)
  self.GlobalTimeSystemCPP:RequestCancelTimeDilationOutFight(TimeDilationKey)
end

function s_CSM_GT_GlobalTimeSystem:RegisterCoreTickFunction(Type, LuaObj, CallbackFunction)
  self.TickFunctionHandle = self.TickFunctionHandle + 1
  table.insert(self.CoreTickFunctionMap, {
    Handle = self.TickFunctionHandle,
    DilationType = Type,
    LuaObject = LuaObj,
    RegisterTickFunc = CallbackFunction
  })
  return self.TickFunctionHandle
end

function s_CSM_GT_GlobalTimeSystem:UnRegisterCoreTickFunction(TickFunctionHandle)
  for i, value in ipairs(self.CoreTickFunctionMap) do
    if value.Handle == TickFunctionHandle then
      self.CoreTickFunctionMap[i] = nil
    end
  end
end

function s_CSM_GT_GlobalTimeSystem:GetSPGameTimeInSeconds()
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  if self.GlobalTimeSystemCPP ~= nil then
    return self.GlobalTimeSystemCPP:GetSPGameTime()
  end
  return 0.0
end

function s_CSM_GT_GlobalTimeSystem:GetSPServerGameTimeInSeconds()
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  if self.GlobalTimeSystemCPP ~= nil then
    return self.GlobalTimeSystemCPP:GetSPServerGameTime()
  end
  return 0.0
end

function s_CSM_GT_GlobalTimeSystem:RequestGamePause()
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  if self.GlobalTimeSystemCPP ~= nil then
    local result = self.GlobalTimeSystemCPP:RequestGamePause()
    if nil ~= self.GamePauseTrackContext then
      return result
    end
    local config = _SP.TrackSystem.Config
    local game_state = _SP.TrackSystem:GetGameState()
    if nil == game_state then
      game_state = config.GameStateEnum[config.GameState.Other]
    end
    self.GamePauseTrackContext = {
      pause_id = _SP.TrackSystem:UpdateActionID("GamePause"),
      game_state = game_state,
      action_id = _SP.TrackSystem:UpdateActionID(tostring(game_state))
    }
    local track_event = _SP.TrackSystem:GetEventDataFromPool()
    track_event.pause_id = self.GamePauseTrackContext.pause_id
    track_event.game_state = self.GamePauseTrackContext.game_state
    track_event.action_id = self.GamePauseTrackContext.action_id
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Game_Pause, config.SubCategoryType.Pause_Start, track_event)
    return result
  end
end

function s_CSM_GT_GlobalTimeSystem:CancelGamePause()
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  if self.GlobalTimeSystemCPP ~= nil then
    local result = self.GlobalTimeSystemCPP:CancelGamePause()
    local track_context = self.GamePauseTrackContext
    if nil == track_context then
      return result
    end
    self.GamePauseTrackContext = nil
    local config = _SP.TrackSystem.Config
    local track_event = _SP.TrackSystem:GetEventDataFromPool()
    track_event.pause_id = track_context.pause_id
    track_event.game_state = track_context.game_state
    track_event.action_id = track_context.action_id
    track_event.result = 0
    track_event.message = ""
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Game_Pause, config.SubCategoryType.Pause_End, track_event)
    return result
  end
end

function s_CSM_GT_GlobalTimeSystem:IsGamePaused()
  local bIsPauseGame = false
  return bIsPauseGame
end

return s_CSM_GT_GlobalTimeSystem
