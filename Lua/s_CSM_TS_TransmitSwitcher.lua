local s_CSM_TS_TransmitSwitcher = {}
s_CSM_TS_TransmitSwitcher.SceneManagerConfig = require("Global/GlobalSystem/SceneManager/SceneManagerConfig")
local SwitchState = UE.ESPTransmitState
local funtbl = {
  [SwitchState.BreakOut] = function()
  end,
  [SwitchState.BeforeTransmitStart] = function(self)
    _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:RealSwitchState SwitchState.BeforeTransmitStart")
  end,
  [SwitchState.BeforeFadeIn] = function(self)
    _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:RealSwitchState SwitchState.BeforeFadeIn")
  end,
  [SwitchState.OnFadeIn] = function(self)
    self:OnFadeIn()
    _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:RealSwitchState SwitchState.OnFadeIn")
  end,
  [SwitchState.BeforeFadeOut] = function(self)
    _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:RealSwitchState SwitchState.BeforeFadeOut")
  end,
  [SwitchState.BeforeTransmitEnd] = function(self)
    self:OnBeforeFadeOutOver()
    _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:RealSwitchState SwitchState.BeforeTransmitEnd")
  end,
  [SwitchState.AfterTransmitEnd] = function(self)
    _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:RealSwitchState SwitchState.AfterTransmitEnd")
    self:TransmitSwitchOver()
  end
}

function s_CSM_TS_TransmitSwitcher:OnInitialize(callback, callbackobject, ParentSubModule)
  self.WaitingList = _SP.DeclarationUtil:WaitingList()
  self.WaitingList:OnInitialize()
  self.BeforeFadeInKey = "BeforeFadeInKey"
  self.OnFadeInKey = "OnFadeIn"
  self.ParentSubModule = ParentSubModule
  self.TransmitSystem = self.ParentSubModule.SubSystems.TransmitSystem
  local StartState = self.TransmitSystem and self.TransmitSystem.GameplaySystemPre and SwitchState.OnFadeIn or SwitchState.BeforeFadeIn
  self.LoadingInfo = {
    CurrentState = StartState,
    callback = callback,
    callbackobject = callbackobject,
    WaitingList = self.WaitingList,
    LoadingStayTime = 0,
    CurrentStateStayTime = 0,
    StateStack = {}
  }
  self.bMarkAsBreakOut = false
  self.WaitingList.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnCurrentStateWaitingListWaitingOver)
  self:AppendState(StartState)
  self.CppWaitingListEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAllCppTransmitWaitingListOver, self, self.OnAllCppTransmitWaitingListOver)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.netBreakOutHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.OnNetBreakOut)
end

function s_CSM_TS_TransmitSwitcher:OnUnInitialize()
  if self.CppWaitingListEventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CppWaitingListEventID)
    self.CppWaitingListEventID = nil
  end
  if nil ~= self.netBreakOutHandle then
    _SP.NetWork:UnRegisterNetHandler(self.netBreakOutHandle)
    self.netBreakOutHandle = nil
  end
end

function s_CSM_TS_TransmitSwitcher:OnNetBreakOut()
  _SP.Logger.Log("s_CSM_TS_TransmitSwitcher:OnNetBreakOut")
  self.bMarkAsBreakOut = true
end

function s_CSM_TS_TransmitSwitcher:OnBreakOutHappened(BreakOutReason)
  if self.LoadingInfo.CurrentState <= SwitchState.BeforeFadeIn then
    self.bMarkAsBreakOut = true
    self.BreakOutReason = BreakOutReason
  end
end

function s_CSM_TS_TransmitSwitcher:OnBreakOut()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:OnBreakOut ")
  self.TransmitSystem:OnTransmitSwitchBreakOut(self.BreakOutReason)
end

function s_CSM_TS_TransmitSwitcher:OnAllCppTransmitWaitingListOver()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:OnAllCppTransmitWaitingListOver ")
  self.WaitingList:OnWaitingCountDown(UE.USPTransmitSystem:StaticClass():GetName())
end

function s_CSM_TS_TransmitSwitcher:OnCoreTick(DeltaTime)
  if self.LoadingInfo.CurrentState ~= SwitchState.BreakOut then
    if #self.LoadingInfo.StateStack > 0 then
      local stackstate = self.LoadingInfo.StateStack[1]
      table.remove(self.LoadingInfo.StateStack, 1)
      self:RealSwitchState(stackstate)
    end
    self.LoadingInfo.LoadingStayTime = self.LoadingInfo.LoadingStayTime + DeltaTime
    self.LoadingInfo.CurrentStateStayTime = self.LoadingInfo.CurrentStateStayTime + DeltaTime
    self.WaitingList:CheckAndExecuteWaitingList()
  end
end

function s_CSM_TS_TransmitSwitcher:OnCurrentStateWaitingListWaitingOver()
  local TickFunTable = {
    [SwitchState.BreakOut] = function()
    end,
    [SwitchState.BeforeTransmitStart] = function(self)
      self:AppendState(SwitchState.BeforeFadeIn)
    end,
    [SwitchState.BeforeFadeIn] = function(self)
      self:AppendState(SwitchState.OnFadeIn)
    end,
    [SwitchState.OnFadeIn] = function(self)
      self:AppendState(SwitchState.BeforeFadeOut)
    end,
    [SwitchState.BeforeFadeOut] = function(self)
      self:AppendState(SwitchState.BeforeTransmitEnd)
    end,
    [SwitchState.BeforeTransmitEnd] = function(self)
      self:AppendState(SwitchState.AfterTransmitEnd)
    end,
    [SwitchState.AfterTransmitEnd] = function(self)
    end
  }
  local func = TickFunTable[self.LoadingInfo.CurrentState]
  if type(func) == "function" then
    func(self)
  end
end

function s_CSM_TS_TransmitSwitcher:AppendState(TargetState)
  table.insert(self.LoadingInfo.StateStack, TargetState)
end

function s_CSM_TS_TransmitSwitcher:RealSwitchState(TargetState)
  self.WaitingList:StopCheck()
  self.WaitingList:EmptyWaitingList()
  local func = funtbl[TargetState]
  if type(func) == "function" then
    func(self)
  end
  self.LoadingInfo.CurrentState = TargetState
  self:BroadcastSwitchStateChange(TargetState)
end

function s_CSM_TS_TransmitSwitcher:BroadcastSwitchStateChange(ArriveState)
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:BroadcastSwitchStateChange")
  if ArriveState > SwitchState.BeforeFadeIn then
    self.TransmitSystem.OnTransmitSwitchStateChange:Broadcast(ArriveState, self.WaitingList)
  end
  local LuaEventCenter = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  local CPPRegisterList = LuaEventCenter:OnTransmitStateChange(ArriveState)
  for i = 1, CPPRegisterList:Num() do
    self.WaitingList:RegisterWaitingList(CPPRegisterList:Get(i))
  end
  if ArriveState == SwitchState.BeforeFadeIn then
    self.WaitingList:RegisterWaitingList(self.BeforeFadeInKey)
  end
  if ArriveState == SwitchState.OnFadeIn then
    self.WaitingList:RegisterWaitingList(self.OnFadeInKey)
  end
  self.WaitingList:StartCheck()
  if ArriveState > SwitchState.BeforeFadeIn and ArriveState == self.TransmitSystem.BroadcastState then
    self.TransmitSystem.BroadcastState = nil
    LuaEventCenter:BroadcastPlayerTransmitted()
  end
end

function s_CSM_TS_TransmitSwitcher:OnBeforeFadeInOver()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:OnBeforeFadeInOver")
  self.WaitingList:OnWaitingCountDown(self.BeforeFadeInKey)
end

function s_CSM_TS_TransmitSwitcher:OnBeforeFadeOutOver()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:OnBeforeFadeOutOver")
  self.TransmitSystem:ExitGamplaySystem()
end

function s_CSM_TS_TransmitSwitcher:OnFadeIn()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TransmitSwitcher:OnFadeIn")
  self.TransmitSystem:PrepareTransmit()
  if self.TransmitSystem.bCombatFailure then
    local PlayerDetailData = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailData then
      PlayerDetailData:RequestTeamData(self.WaitingList)
    end
  end
end

function s_CSM_TS_TransmitSwitcher:OnFadeInSwitchOver()
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:OnFadeInSwitchOver")
  self.WaitingList:OnWaitingCountDown(self.OnFadeInKey)
end

function s_CSM_TS_TransmitSwitcher:TransmitSwitchOver()
  if self.LoadingInfo.callback ~= nil and type(self.LoadingInfo.callback) == "function" and type(self.LoadingInfo.callbackobject) == "table" then
    self.LoadingInfo.callback(self.LoadingInfo.callbackobject)
  end
end

return s_CSM_TS_TransmitSwitcher
