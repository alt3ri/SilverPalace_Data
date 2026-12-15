local LoadingPercentCollecter_SwitchMainLevel = {}
local SwitchState = UE.ESPGameMainLevelSwitchState
local percenttbl = {
  [SwitchState.BreakOut] = 0,
  [SwitchState.BeforeShowLoading] = 5,
  [SwitchState.ShowLoading] = 9,
  [SwitchState.AfterShowLoading] = 11,
  [SwitchState.UnInitializeMainModule] = 12,
  [SwitchState.BeforeTravelToEmptyLevel] = 13,
  [SwitchState.TravelingToEmptyLevel] = 15,
  [SwitchState.AfterTravelToEmptyLevel] = 19,
  [SwitchState.LoadingMainLevel] = 24,
  [SwitchState.LoadingMainLevelOver] = 29,
  [SwitchState.BeforeTravelMainLevel] = 35,
  [SwitchState.TravelingMainLevel] = 60,
  [SwitchState.ConstructMainModule] = 65,
  [SwitchState.AfterTravelMainLevel] = 80,
  [SwitchState.BeforeHideLoading] = 81,
  [SwitchState.OnInitNetworkData] = 90,
  [SwitchState.InitializeMainModule] = 96,
  [SwitchState.HideLoading] = 100,
  [SwitchState.AfterHideLoading] = 100,
  [SwitchState.SwitchMainLevelOver] = 100
}

function LoadingPercentCollecter_SwitchMainLevel:OnInitialize()
  self.LoadingInfoCallback = _SP.DeclarationUtil.LuaDelegate()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
end

function LoadingPercentCollecter_SwitchMainLevel:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  local bGetInfoSucc, Info = self:GetSwitcherInfo()
  if true == bGetInfoSucc then
    local percent = self:GetPercent(Info.CurrentState)
    self.LoadingInfoCallback:ExecuteIfBind(Info, percent, 0)
  end
end

function LoadingPercentCollecter_SwitchMainLevel:OnCoreTick(DeltaTime)
  local bGetInfoSucc, Info = self:GetSwitcherInfo()
  if true == bGetInfoSucc then
    local percent = self:GetPercent(Info.CurrentState)
    self.LoadingInfoCallback:ExecuteIfBind(Info, percent, DeltaTime)
  end
end

function LoadingPercentCollecter_SwitchMainLevel:GetPercent(CurrentState)
  local percent = percenttbl[CurrentState]
  return percent
end

function LoadingPercentCollecter_SwitchMainLevel:OnUnInitialize()
  if _SP.SceneManager ~= nil and nil ~= self.SwitchLevelEventHandle then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
  end
  self.SwitchLevelEventHandle = nil
  if nil ~= _SP.LuaCoreTicker and nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
end

function LoadingPercentCollecter_SwitchMainLevel:GetSwitcherInfo()
  local info = {}
  local Switcher = _SP.SceneManager.CurrentSwitcher
  if nil == Switcher then
    return false, info
  end
  info = Switcher.LoadingInfo
  return true, info
end

return LoadingPercentCollecter_SwitchMainLevel
