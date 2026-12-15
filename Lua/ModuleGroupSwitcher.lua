local ModuleGroupSwitcher = {}
local ModuleManagerConfig = require("Global/GlobalSystem/ModuleManager/ModuleManagerConfig")
local SwitcherState = {
  None = 1,
  FadeInToBlack = 2,
  ClearSubModule = 3,
  Active = 4,
  ActiveFinish = 6,
  FadeOutBlack = 7,
  Finish = 8
}

function ModuleGroupSwitcher:OnConstruct(ActiveModuleList, ClearSubModuleGroupList)
  self.ActiveModuleList = ActiveModuleList
  self.ClearSubModuleGroupList = ClearSubModuleGroupList
  self.StateStack = {}
  self.CurrentState = SwitcherState.None
  self.TimerEvent_FadeInOver = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_FadeInOver:Bind(self, self.OnFadeInOver)
  self.TimerEvent_FadeOutOver = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_FadeOutOver:Bind(self, self.OnFadeOutOver)
  self.WaitingList_ClearSubModule = _SP.DeclarationUtil.WaitingList()
  self.WaitingList_ClearSubModule.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnClearSubModuleOver)
  self.WaitingList_Active = _SP.DeclarationUtil.WaitingList()
  self.WaitingList_Active.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnActiveOver)
  if nil == ActiveModuleList then
    self:AppendState(SwitcherState.FadeOutBlack)
  else
    self:AppendState(SwitcherState.FadeInToBlack)
  end
end

function ModuleGroupSwitcher:OnCoreTick(DeltaTime)
  self.TimerEvent_FadeInOver:TickEvent(DeltaTime)
  self.TimerEvent_FadeOutOver:TickEvent(DeltaTime)
  self.WaitingList_Active:CheckAndExecuteWaitingList()
  self.WaitingList_ClearSubModule:CheckAndExecuteWaitingList()
  if #self.StateStack > 0 then
    self:SwitchState(self.StateStack[1])
    table.remove(self.StateStack, 1)
  end
end

function ModuleGroupSwitcher:OnClearSubModuleOver(...)
  self:AppendState(SwitcherState.Active)
end

function ModuleGroupSwitcher:OnActiveOver(...)
  self:AppendState(SwitcherState.ActiveFinish)
end

function ModuleGroupSwitcher:OnFadeInOver()
  self:AppendState(SwitcherState.ClearSubModule)
end

function ModuleGroupSwitcher:OnFadeOutOver()
  self:AppendState(SwitcherState.Finish)
end

function ModuleGroupSwitcher:AppendState(TargetState)
  table.insert(self.StateStack, TargetState)
end

function ModuleGroupSwitcher:SwitchState(TargetState)
  local funtbl = {
    [SwitcherState.FadeInToBlack] = function()
      _SP.ModuleManager:SwitchActiveSubModuleGroup(nil, self.ClearSubModuleGroupList, true, self.WaitingList_ClearSubModule)
    end,
    [SwitcherState.ClearSubModule] = function()
      self.WaitingList_ClearSubModule:StartCheck()
    end,
    [SwitcherState.Active] = function()
      _SP.ModuleManager:SwitchActiveSubModuleGroup(self.ActiveModuleList, nil, true, self.WaitingList_Active)
      self.WaitingList_Active:StartCheck()
    end,
    [SwitcherState.ActiveFinish] = function()
      self:AppendState(SwitcherState.FadeOutBlack)
    end,
    [SwitcherState.FadeOutBlack] = function()
      self.TimerEvent_FadeOutOver:Start(false, ModuleManagerConfig.BlackBoardFadeOutTime)
    end,
    [SwitcherState.Finish] = function()
      _SP.ModuleManager:OnSubModuleGroupSwitchOver()
    end
  }
  local func = funtbl[TargetState]
  if nil ~= func then
    func(self)
  end
  self.CurrentState = TargetState
end

return ModuleGroupSwitcher
