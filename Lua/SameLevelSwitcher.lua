local SameLevelSwitcher = _SP.MakeClass("Global/GlobalSystem/SceneManager/MainLevelSwitcher")
local SwitchState = UE.ESPGameMainLevelSwitchState
local TickFunTable = {
  [SwitchState.BreakOut] = function(self)
  end,
  [SwitchState.UnInitializeMainModule] = function(self)
    self:AppendState(SwitchState.BeforeTravelToEmptyLevel)
  end,
  [SwitchState.BeforeTravelToEmptyLevel] = function(self)
    UE.UKismetSystemLibrary.CollectGarbage()
    self:AppendState(SwitchState.ConstructMainModule)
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
    self:FinishLoading()
  end
}

function SameLevelSwitcher:OnInitialize(bCustomLoading, SwitchTo, FromModule, SwitchToModule, CurrentMainLevel, callback, callbackobject, MapID, SceneSwitchID)
  _SP.Logger.LogWithGFrameNumber(string.format("SameLevelSwitcher:OnInitialize SwitchTo=%s SwitchToModule=%s", tostring(SwitchTo), tostring(SwitchToModule)))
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
  self.bLoadingFinished = false
  self.BreakOutReason = _SP.SceneManager.SceneManagerConfig.BreakOutReason.None
  self.WaitingList.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnCurrentStateWaitingListWaitingOver)
  self:AppendState(SwitchState.UnInitializeMainModule)
  self:ShowLoading()
  self.CppWaitingListEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAllCppModuleWaitingListOver, self, self.OnAllCppModuleWaitingListOver)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.netBreakOutHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetBreakOut)
end

function SameLevelSwitcher:FinishLoading()
  if self.bLoadingFinished == true then
    return
  end
  self.bLoadingFinished = true
  if self.LoadingInfo == nil or true ~= self.LoadingInfo.bCustomLoading then
    self:HideLoading()
  end
  self:EnableWorldRendering()
end

function SameLevelSwitcher:SwitchMainLevelOver(FromMainLevel, ToMainLevel)
  self:FinishLoading()
  SameLevelSwitcher.Super.SwitchMainLevelOver(self, FromMainLevel, ToMainLevel)
end

function SameLevelSwitcher:OnCurrentStateWaitingListWaitingOver()
  local func = TickFunTable[self.LoadingInfo.CurrentState]
  if type(func) == "function" then
    func(self)
  else
    _SP.Logger.LogWithGFrameNumberWarn("SameLevelSwitcher:OnCurrentStateWaitingListWaitingOver no TickFunTable for state=" .. tostring(self.LoadingInfo.CurrentState))
  end
  if self.bMarkAsBreakOut == true then
    if self.LoadingInfo.CurrentState >= SwitchState.OnInitNetworkData then
      _SP.Logger.LogWithGFrameNumber(string.format("SameLevelSwitcher:BreakOut BackToStartUp_Inner currentState=%s", tostring(self.LoadingInfo.CurrentState)))
      _SP.SceneManager:BackToStartUp_Inner(true)
    else
      _SP.Logger.LogWithGFrameNumber(string.format("SameLevelSwitcher:BreakOut skip BackToStartUp_Inner currentState=%s (before OnInitNetworkData)", tostring(self.LoadingInfo.CurrentState)))
    end
  end
end

function SameLevelSwitcher:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.CppWaitingListEventID)
  if self.netBreakOutHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.netBreakOutHandle)
    self.netBreakOutHandle = nil
  end
end

return SameLevelSwitcher
