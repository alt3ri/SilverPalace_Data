local MainLevelSwitcher = {}
MainLevelSwitcher.SceneManagerConfig = require("Global/GlobalSystem/SceneManager/SceneManagerConfig")
local SwitchState = UE.ESPGameMainLevelSwitchState
local funtbl = {
  [SwitchState.BreakOut] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:BreakOut state")
    self.LoadingInfo.StateStack = {}
    self:OnBreakOut()
  end,
  [SwitchState.BeforeShowLoading] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.BeforeShowLoading")
  end,
  [SwitchState.ShowLoading] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.ShowLoading")
  end,
  [SwitchState.AfterShowLoading] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.AfterShowLoading")
  end,
  [SwitchState.UnInitializeMainModule] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.UnInitializeMainModule")
  end,
  [SwitchState.BeforeTravelToEmptyLevel] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.BeforeTravelToEmptyLevel")
  end,
  [SwitchState.TravelingToEmptyLevel] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.TravelingToEmptyLevel")
    UE.UGameplayStatics.OpenLevel(_SP.GetWorld(), self.SceneManagerConfig.TransitionMapPath, true)
  end,
  [SwitchState.AfterTravelToEmptyLevel] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.AfterTravelToEmptyLevel")
  end,
  [SwitchState.LoadingMainLevel] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.LoadingMainLevel")
  end,
  [SwitchState.LoadingMainLevelOver] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.LoadingMainLevelOver")
  end,
  [SwitchState.BeforeTravelMainLevel] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.BeforeTravelMainLevel")
  end,
  [SwitchState.TravelingMainLevel] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.TravelingMainLevel")
    local PackagePathIndex = string.find(self.LoadingInfo.SwitchToMainLevel, ".", 1, true)
    local PackagePath = string.sub(self.LoadingInfo.SwitchToMainLevel, 1, PackagePathIndex - 1)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:OpenLevel main package=" .. tostring(PackagePath))
    UE.UGameplayStatics.OpenLevel(_SP.GetWorld(), PackagePath, true, self.SceneManagerConfig.OpenLevelParam[self.LoadingInfo.SwitchToModule])
  end,
  [SwitchState.ConstructMainModule] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.ConstructMainModule")
  end,
  [SwitchState.AfterTravelMainLevel] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.AfterTravelMainLevel")
    if self.DelegateHandle_MainLevelDelegate ~= nil then
      _SP.LoadManager:ReleaseLoadHandle(self.DelegateHandle_MainLevelDelegate)
      self.DelegateHandle_MainLevelDelegate = nil
    end
  end,
  [SwitchState.BeforeHideLoading] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.BeforeHideLoading")
  end,
  [SwitchState.OnInitNetworkData] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.OnInitNetworkData")
  end,
  [SwitchState.InitializeMainModule] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.InitializeMainModule")
  end,
  [SwitchState.HideLoading] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.HideLoading")
  end,
  [SwitchState.AfterHideLoading] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.AfterHideLoading")
  end,
  [SwitchState.SwitchMainLevelOver] = function(self)
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState SwitchState.SwitchMainLevelOver")
    self:SwitchMainLevelOver(self.LoadingInfo.CurrentMainLevel, self.LoadingInfo.SwitchToMainLevel)
  end
}
local PLATFORM_TIMER_CONFIG = {
  EmptyLevel = {Win64 = 0.0, other = 0.0},
  LoadingMainLevel = {Win64 = 0.0, other = 0.0}
}

function MainLevelSwitcher:OnInitialize(bCustomLoading, SwitchTo, FromModule, SwitchToModule, CurrentMainLevel, callback, callbackobject, MapID, SceneSwitchID)
  _SP.Logger.LogWithGFrameNumber(string.format("MainLevelSwitcher:OnInitialize SwitchTo=%s SwitchToModule=%s", tostring(SwitchTo), tostring(SwitchToModule)))
  self.WaitingList = _SP.DeclarationUtil:WaitingList("MainLevelSwitcher")
  self.WaitingList:OnInitialize()
  self.LoadingInfo = {
    bCustomLoading = bCustomLoading,
    CurrentState = SwitchState.Min,
    SwitchToMainLevel = SwitchTo,
    SwitchToModule = SwitchToModule,
    StateStack = {},
    callback = callback,
    callbackobject = callbackobject,
    CurrentMainLevel = CurrentMainLevel,
    FromModule = FromModule,
    WaitingList = self.WaitingList,
    MapID = MapID,
    SceneSwitchID = SceneSwitchID
  }
  self.bMarkAsBreakOut = false
  self.BreakOutReason = _SP.SceneManager.SceneManagerConfig.BreakOutReason.None
  self.WaitingList.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnCurrentStateWaitingListWaitingOver)
  self:AppendState(SwitchState.BeforeShowLoading)
  self:ShowLoading()
  self.CppWaitingListEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAllCppModuleWaitingListOver, self, self.OnAllCppModuleWaitingListOver)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.netBreakOutHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetBreakOut)
end

function MainLevelSwitcher:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.CppWaitingListEventID)
  if self.netBreakOutHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.netBreakOutHandle)
    self.netBreakOutHandle = nil
  end
end

function MainLevelSwitcher:OnNetBreakOut()
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:OnNetBreakOut disconnected CurrentState and LoadingInfo : %s", tostring(_SP.TableToString(self.LoadingInfo)))
  if self.LoadingInfo.CurrentState >= SwitchState.ConstructMainModule and self.LoadingInfo.CurrentState <= SwitchState.OnInitNetworkData then
    self:OnBreakOutHappened("NetBreakOut")
  end
end

function MainLevelSwitcher:OnBreakOutHappened(BreakOutReason)
  local branch = "early"
  if self.LoadingInfo.CurrentState == SwitchState.BeforeHideLoading then
    branch = "BeforeHideLoading"
    self.LoadingInfo.StateStack = {}
    self.bMarkAsBreakOut = true
    self.BreakOutReason = BreakOutReason
  elseif self.LoadingInfo.CurrentState > SwitchState.BeforeHideLoading then
    branch = "afterBeforeHideLoading_BackToStartUp"
    _SP.SceneManager:BackToStartUp_Inner(self.LoadingInfo.CurrentState >= SwitchState.InitializeMainModule)
  else
    branch = "early"
    self.bMarkAsBreakOut = true
    self.BreakOutReason = BreakOutReason
  end
  _SP.Logger.LogWithGFrameNumber(string.format("MainLevelSwitcher:OnBreakOutHappened state=%s branch=%s reason=%s", tostring(self.LoadingInfo.CurrentState), branch, tostring(BreakOutReason)))
end

function MainLevelSwitcher:OnBreakOut()
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:OnBreakOut")
  _SP.SceneManager:OnMainModuleSwitchBreakOut(self.BreakOutReason)
end

function MainLevelSwitcher:OnAllCppModuleWaitingListOver()
  self.WaitingList:OnWaitingCountDown(UE.ULuaEventCenter:StaticClass():GetName())
end

function MainLevelSwitcher:OnFastCoreTick(DeltaTime)
  self:TickTimers(DeltaTime)
  if self.LoadingInfo.CurrentState ~= SwitchState.BreakOut then
    local stack = self.LoadingInfo.StateStack
    if #stack > 0 then
      local stackstate = table.remove(stack)
      self:RealSwitchState(stackstate)
    end
    self.WaitingList:CheckAndExecuteWaitingList()
  end
end

function MainLevelSwitcher:GetPlatformTime(config, platform)
  local r = config[platform] or config.other
  return r
end

function MainLevelSwitcher:CreateTimer(owner, timerPath, callback, platform, timeConfig)
  local timer = require(timerPath):New()
  timer:Bind(owner, callback)
  local time = self:GetPlatformTime(timeConfig, platform)
  timer:Start(false, time)
  return timer, time
end

function MainLevelSwitcher:ClearTimer(timerField)
  local timer = self[timerField]
  if timer then
    timer:UnBind()
    self[timerField] = nil
  end
end

function MainLevelSwitcher:TickTimers(DeltaTime)
  if self.EmptyLevelTimer then
    self.EmptyLevelTimer:TickEvent(DeltaTime)
  end
  if self.LoadingMainLevelTimer then
    self.LoadingMainLevelTimer:TickEvent(DeltaTime)
  end
end

function MainLevelSwitcher:SetEmptyLevelTimer(platform)
  if self.EmptyLevelTimer then
    return
  end
  local time = self:GetPlatformTime(PLATFORM_TIMER_CONFIG.EmptyLevel, platform)
  if time <= 0 then
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:SetEmptyLevelTimer skip, time<=0")
    self:AppendState(SwitchState.LoadingMainLevel)
    return
  end
  local timer = self:CreateTimer(self, _SP.CommonDefine.LuaFilePath.LuaTimerEvent, self.OnEmptyLevelTimerEnd, platform, PLATFORM_TIMER_CONFIG.EmptyLevel)
  self.EmptyLevelTimer = timer
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:SetEmptyLevelTimer delay=" .. tostring(time))
end

function MainLevelSwitcher:OnEmptyLevelTimerEnd()
  self:AppendState(SwitchState.LoadingMainLevel)
  self:ClearTimer("EmptyLevelTimer")
end

function MainLevelSwitcher:SetLoadingMainLevelTimer(platform)
  if self.LoadingMainLevelTimer then
    return
  end
  local time = self:GetPlatformTime(PLATFORM_TIMER_CONFIG.LoadingMainLevel, platform)
  if time <= 0 then
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:SetLoadingMainLevelTimer skip, time<=0")
    self:AppendState(SwitchState.ConstructMainModule)
    return
  end
  local timer = self:CreateTimer(self, _SP.CommonDefine.LuaFilePath.LuaTimerEvent, self.OnLoadingMainLevelTimerEnd, platform, PLATFORM_TIMER_CONFIG.LoadingMainLevel)
  self.LoadingMainLevelTimer = timer
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:SetLoadingMainLevelTimer delay=" .. tostring(time))
end

function MainLevelSwitcher:OnLoadingMainLevelTimerEnd()
  self:AppendState(SwitchState.ConstructMainModule)
  self:ClearTimer("LoadingMainLevelTimer")
end

function MainLevelSwitcher:OnDelayChangeLevelState(state, funcName)
  local Platform = _SP.CPPUtil.TargetType()
  if "Editor" == Platform then
    self:AppendState(state)
  else
    self[funcName](self, Platform)
  end
end

local TickFunTable = {
  [SwitchState.BreakOut] = function(self)
  end,
  [SwitchState.BeforeShowLoading] = function(self)
    self:AppendState(SwitchState.ShowLoading)
  end,
  [SwitchState.ShowLoading] = function(self)
    self:AppendState(SwitchState.AfterShowLoading)
  end,
  [SwitchState.AfterShowLoading] = function(self)
    self:AppendState(SwitchState.UnInitializeMainModule)
  end,
  [SwitchState.UnInitializeMainModule] = function(self)
    self:AppendState(SwitchState.BeforeTravelToEmptyLevel)
  end,
  [SwitchState.BeforeTravelToEmptyLevel] = function(self)
    self:AppendState(SwitchState.TravelingToEmptyLevel)
  end,
  [SwitchState.TravelingToEmptyLevel] = function(self)
    self:AppendState(SwitchState.AfterTravelToEmptyLevel)
  end,
  [SwitchState.AfterTravelToEmptyLevel] = function(self)
    self:OnDelayChangeLevelState(SwitchState.LoadingMainLevel, "SetEmptyLevelTimer")
  end,
  [SwitchState.LoadingMainLevel] = function(self)
    self:AppendState(SwitchState.LoadingMainLevelOver)
  end,
  [SwitchState.LoadingMainLevelOver] = function(self)
    self:AppendState(SwitchState.BeforeTravelMainLevel)
  end,
  [SwitchState.BeforeTravelMainLevel] = function(self)
    self:AppendState(SwitchState.TravelingMainLevel)
  end,
  [SwitchState.TravelingMainLevel] = function(self)
    self:OnDelayChangeLevelState(SwitchState.ConstructMainModule, "SetLoadingMainLevelTimer")
  end,
  [SwitchState.ConstructMainModule] = function(self)
    self:AppendState(SwitchState.AfterTravelMainLevel)
  end,
  [SwitchState.AfterTravelMainLevel] = function(self)
    self:AppendState(SwitchState.BeforeHideLoading)
  end,
  [SwitchState.BeforeHideLoading] = function(self)
    self:AppendState(SwitchState.OnInitNetworkData)
    self:EnableWorldRendering()
    _SP.Logger.LogWithGFrameNumber("SceneManager:BeforeHideLoading EnableWorldRendering")
  end,
  [SwitchState.OnInitNetworkData] = function(self)
    self:AppendState(SwitchState.InitializeMainModule)
  end,
  [SwitchState.InitializeMainModule] = function(self)
    self:AppendState(SwitchState.HideLoading)
  end,
  [SwitchState.HideLoading] = function(self)
    self:AppendState(SwitchState.AfterHideLoading)
  end,
  [SwitchState.AfterHideLoading] = function(self)
    self:AppendState(SwitchState.SwitchMainLevelOver)
  end,
  [SwitchState.SwitchMainLevelOver] = function(self)
    if not self.LoadingInfo.bCustomLoading then
      self:HideLoading()
    end
  end
}

function MainLevelSwitcher:OnCurrentStateWaitingListWaitingOver()
  local func = TickFunTable[self.LoadingInfo.CurrentState]
  if type(func) == "function" then
    func(self)
  else
    _SP.Logger.LogWithGFrameNumberWarn("MainLevelSwitcher:OnCurrentStateWaitingListWaitingOver no TickFunTable for state=" .. tostring(self.LoadingInfo.CurrentState))
  end
  if self.bMarkAsBreakOut == true then
    if self.LoadingInfo.CurrentState >= SwitchState.OnInitNetworkData then
      _SP.Logger.LogWithGFrameNumber(string.format("MainLevelSwitcher:BreakOut BackToStartUp_Inner currentState=%s", tostring(self.LoadingInfo.CurrentState)))
      _SP.SceneManager:BackToStartUp_Inner(true)
    else
      _SP.Logger.LogWithGFrameNumber(string.format("MainLevelSwitcher:BreakOut skip BackToStartUp_Inner currentState=%s (before OnInitNetworkData)", tostring(self.LoadingInfo.CurrentState)))
    end
  end
end

function MainLevelSwitcher:CheckCurrentMainLevel()
  local world = _SP.GetWorld()
  local name = UE.UGameplayStatics.GetCurrentLevelName(world, true)
  if name == self.CurrentMainLevel then
    _SP.Logger.LogWithGFrameNumber("SceneManager:CheckCurrentMainLevel true")
  else
    _SP.Logger.LogWithGFrameNumber(string.format("SceneManager:CheckCurrentMainLevel false CurrentMainLevel : %s LevelName : %s", self.CurrentMainLevel, name))
  end
end

function MainLevelSwitcher:AppendState(TargetState)
  table.insert(self.LoadingInfo.StateStack, 1, TargetState)
end

function MainLevelSwitcher:RealSwitchState(TargetState)
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:RealSwitchState state=" .. tostring(TargetState))
  local func = funtbl[TargetState]
  if type(func) == "function" then
    func(self)
  elseif nil ~= TargetState then
    _SP.Logger.LogWithGFrameNumberWarn("MainLevelSwitcher:RealSwitchState no funtbl for state=" .. tostring(TargetState))
  end
  self.LoadingInfo.CurrentState = TargetState
  self:BroadcastSwitchStateChange(TargetState, self.LoadingInfo.SwitchToModule)
end

function MainLevelSwitcher:BroadcastSwitchStateChange(ArriveState, SwitchToTargetModuleType)
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:BroadcastSwitchStateChange state=" .. tostring(ArriveState))
  self.WaitingList:StopCheck()
  self.WaitingList:EmptyWaitingList()
  _SP.SceneManager.OnMainLevelSwitchStateChange:Broadcast(SwitchToTargetModuleType, ArriveState, self.WaitingList)
  local LuaEventCenter = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.ULuaEventCenter.StaticClass())
  local LevelName = UE.USPGameLuaFunctionLibrary.LongPackageNameToFilename(self.LoadingInfo.SwitchToMainLevel)
  local CPPRegisterList = LuaEventCenter:OnMainSceneSwitchStateChange(LevelName, ArriveState)
  local CPPRegisterCount = CPPRegisterList:Num()
  for i = 1, CPPRegisterCount do
    self.WaitingList:RegisterWaitingList(CPPRegisterList:Get(i))
  end
  if ArriveState == SwitchState.LoadingMainLevel then
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:branch LoadingMainLevel AsyncLoad")
    self.DelegateHandle_MainLevelDelegate = _SP.LoadManager:AsyncLoadAsset(self.LoadingInfo.SwitchToMainLevel, self, self.OnAsyncLoadTargetMainLevelOver, {}, "SceneManager")
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainLevelLoadingKey)
  elseif ArriveState == SwitchState.ConstructMainModule then
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:branch ConstructMainModule SwitchMainModule")
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainModuleLoadingKey)
    _SP.ModuleManager:SwitchMainModule(self.LoadingInfo.SwitchToModule)
  elseif ArriveState == SwitchState.InitializeMainModule then
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:branch InitializeMainModule")
    _SP.ModuleManager.Delegate_OnMainModuleInitializeOver:Bind(self, self.OnMainModuleInitializeOver)
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainModuleInitializeKey)
    _SP.ModuleManager:InitializeMainModule()
    local MainModule = _SP.ModuleManager.CurrentModule
    if nil ~= MainModule and type(MainModule.SendSystemPreloadTrack) == "function" then
      MainModule:SendSystemPreloadTrack(MainModule.SystemPreloadTrackType.MainModuleName)
    end
  elseif ArriveState == SwitchState.UnInitializeMainModule then
    _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:branch UnInitializeMainModule")
    _SP.ModuleManager.Delegate_OnMainModuleUnInitializeOver:Bind(self, self.OnMainModuleUnInitializeOver)
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainModuleUnInitializeKey)
    _SP.ModuleManager:UnInitializeMainModule()
  elseif ArriveState == SwitchState.OnInitNetworkData then
    if self.bMarkAsBreakOut == true then
      _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:branch OnInitNetworkData enqueue BreakOut")
      self:AppendState(SwitchState.BreakOut)
    else
      _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:branch OnInitNetworkData InitNet")
    end
    _SP.ModuleManager.Delegate_OnMainModuleInitNetDataOver:Bind(self, self.OnMainModuleInitNetDataOver)
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainModuleInitNetworkDataKey)
    _SP.ModuleManager:InitializeMainModuleNetworkData()
  end
  self.WaitingList:StartCheck()
end

function MainLevelSwitcher:OnMainModuleUnInitializeOver()
  _SP.ModuleManager.Delegate_OnMainModuleUnInitializeOver:UnBind()
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainModuleUnInitializeKey)
end

function MainLevelSwitcher:OnMainModuleInitNetDataOver()
  _SP.ModuleManager.Delegate_OnMainModuleInitNetDataOver:UnBind()
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainModuleInitNetworkDataKey)
end

function MainLevelSwitcher:OnMainModuleInitializeOver()
  _SP.ModuleManager.Delegate_OnMainModuleInitializeOver:UnBind()
  local MainModule = _SP.ModuleManager.CurrentModule
  if nil ~= MainModule and type(MainModule.SendSystemPreloadTrack) == "function" then
    MainModule:SendSystemPreloadTrack(MainModule.SystemPreloadTrackType.WaitingCount)
  end
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainModuleInitializeKey)
end

function MainLevelSwitcher:OnMainModuleSwitchOver()
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainModuleLoadingKey)
end

function MainLevelSwitcher:CheckCurrentStateWaitingMapIsEmpty(CurrentState)
  local r = self.WaitingList:CheckWaitingListIsEmpty()
  return r
end

function MainLevelSwitcher:OnAsyncLoadTargetMainLevelOver(DelegateID, LoadedAsset, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("MainLevelSwitcher:OnAsyncLoadTargetMainLevelOver load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
  elseif nil == LoadedAsset then
    _SP.Logger.LogError("MainLevelSwitcher:OnAsyncLoadTargetMainLevelOver LoadedAsset is nil, DelegateID=%s", tostring(DelegateID))
  end
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainLevelLoadingKey)
end

function MainLevelSwitcher:SwitchMainLevelOver(FromMainLevel, ToMainLevel)
  _SP.Logger.LogWithGFrameNumber(string.format("MainLevelSwitcher:SwitchMainLevelOver From=%s To=%s", tostring(FromMainLevel), tostring(ToMainLevel)))
  if self.LoadingInfo.callback ~= nil and type(self.LoadingInfo.callback) == "function" and type(self.LoadingInfo.callbackobject) == "table" then
    self.LoadingInfo.callback(self.LoadingInfo.callbackobject, FromMainLevel, ToMainLevel)
  end
  local track_event = {}
  track_event.scene_switch_id = self.LoadingInfo.SceneSwitchID
  track_event.result = 0
  track_event.target_scene_id = self.LoadingInfo.MapID
  track_event.start_position = _SP.TrackSystem:GetCharacterPosAsJson()
  track_event.transition_type = 2
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Scene_Switch, config.SubCategoryType.Map_Transition_End, track_event)
end

function MainLevelSwitcher:ShowLoading()
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:ShowLoading SwitchToModule=" .. tostring(self.LoadingInfo.SwitchToModule))
  _SP.UIManager:ShowLoadingWidget(self.LoadingInfo.FromModule, self.LoadingInfo.SwitchToModule, _SP.CommonDefine.CommonLoadingType.SwitchModule, self.LoadingInfo.MapID)
  _SP.OwningGameInstance:ShowLoading()
end

function MainLevelSwitcher:HideLoading()
  _SP.UIManager:HideLoadingWidget()
end

function MainLevelSwitcher:EnableWorldRendering()
  _SP.OwningGameInstance:HideLoading()
end

return MainLevelSwitcher
