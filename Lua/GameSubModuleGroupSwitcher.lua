local GameSubModuleGroupSwitcher = {}
local SwitcherState = _SP.ModuleManager.ModuleManagerConfig.SubModuleSwitcherState
local funtbl = {
  [SwitcherState.FadeInToBlack] = function(self)
    self.TimerEvent_FadeInOver:Start(false, _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeInTime)
    if self.bPlayFade == true then
      self.SwitchTransitionID = _SP.UIManager:StartTransition(1, _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeInTime, "GameSubModuleGroupSwitcher")
      for i = 1, #self.ClearSubModuleGroupList do
        local GroupName = self.ClearSubModuleGroupList[i]
      end
    end
  end,
  [SwitcherState.ClearSubModule] = function(self)
    for i = 1, #self.ClearSubModuleGroupList do
      local GroupName = self.ClearSubModuleGroupList[i]
      self.ParentMainModule:ClearSubModuleGroupItems(GroupName, self.WaitingList_OnClearSubModuleGroup)
    end
    self.WaitingList_OnClearSubModuleGroup:StartCheck()
  end,
  [SwitcherState.UnInitialize] = function(self)
    for i = 1, #self.ClearSubModuleGroupList do
      local GroupName = self.ClearSubModuleGroupList[i]
      self.ParentMainModule:UnInitializeSubModuleGroupItems(GroupName, self.WaitingList_OnUnInitializeSubModuleGroup)
    end
    self.WaitingList_OnUnInitializeSubModuleGroup:StartCheck()
  end,
  [SwitcherState.Construct] = function(self)
    for i = 1, #self.ActiveSubModuleGroupList do
      local GroupName = self.ActiveSubModuleGroupList[i]
      self.ParentMainModule:ConstructSubModuleGroupItems(GroupName, self.WaitingList_OnConstructSubModuleGroup)
    end
    self.WaitingList_OnConstructSubModuleGroup:StartCheck()
  end,
  [SwitcherState.InitNetworkData] = function(self)
    for i = 1, #self.ActiveSubModuleGroupList do
      local GroupName = self.ActiveSubModuleGroupList[i]
      self.ParentMainModule:InitializeSubModuleGroupNetworkDataItems(GroupName, self.WaitingList_OnInitNetworkData)
    end
    self.WaitingList_OnInitNetworkData:StartCheck()
  end,
  [SwitcherState.Initialize] = function(self)
    for i = 1, #self.ActiveSubModuleGroupList do
      local GroupName = self.ActiveSubModuleGroupList[i]
      self.ParentMainModule:InitializeSubModuleGroupItems(GroupName, self.WaitingList_OnInitializeSubModuleGroup)
    end
    self.WaitingList_OnInitializeSubModuleGroup:StartCheck()
  end,
  [SwitcherState.Active] = function(self)
    for i = 1, #self.ActiveSubModuleGroupList do
      local GroupName = self.ActiveSubModuleGroupList[i]
      self.ParentMainModule:ActiveSubModuleGroupItems(GroupName, self.WaitingList_OnActiveSubModuleGroup)
    end
    self.WaitingList_OnActiveSubModuleGroup:StartCheck()
  end,
  [SwitcherState.ActiveFinish] = function(self)
    if self.bPlayFade == true then
      self:AppendState(SwitcherState.FadeOutBlack)
    else
      self:AppendState(SwitcherState.Finish)
    end
  end,
  [SwitcherState.FadeOutBlack] = function(self)
    self.TimerEvent_FadeOutOver:Start(false, _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeOutTime)
    if self.bPlayFade == true and self.SwitchTransitionID then
      _SP.UIManager:EndTransition(self.SwitchTransitionID, _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeOutTime, "SwitcherState.FadeOutBlack")
    end
  end,
  [SwitcherState.Finish] = function(self)
    self.Delegate_OnSwitchOver:ExecuteIfBind()
  end
}

function GameSubModuleGroupSwitcher:OnConstruct(ParentMainModule, ActiveSubModuleGroupList, ClearSubModuleGroupList, bIsFadeSwitch, SwitchParamTable)
  self.SwitcherState = _SP.ModuleManager.ModuleManagerConfig.SubModuleSwitcherState
  self.ParentMainModule = ParentMainModule
  if type(ActiveSubModuleGroupList) == "string" then
    self.ActiveSubModuleGroupList = {ActiveSubModuleGroupList}
  else
    self.ActiveSubModuleGroupList = ActiveSubModuleGroupList or {}
  end
  if type(ClearSubModuleGroupList) == "string" then
    self.ClearSubModuleGroupList = {ClearSubModuleGroupList}
  else
    self.ClearSubModuleGroupList = ClearSubModuleGroupList or {}
  end
  self.bPlayFade = bIsFadeSwitch
  self.StateStack = {}
  self.CurrentState = self.SwitcherState.None
  self.SwitchParamTable = SwitchParamTable or {}
  self.TimerEvent_FadeInOver = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_FadeInOver:Bind(self, self.OnFadeInOver)
  self.TimerEvent_FadeOutOver = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_FadeOutOver:Bind(self, self.OnFadeOutOver)
  self.WaitingList_OnUnInitializeSubModuleGroup = _SP.DeclarationUtil.WaitingList("WaitingList_OnUnInitializeSubModuleGroup")
  self.WaitingList_OnUnInitializeSubModuleGroup:BindCallBack(self, self.OnUnInitializeSubModuleGroupWaitingOver)
  self.WaitingList_OnClearSubModuleGroup = _SP.DeclarationUtil.WaitingList("WaitingList_OnClearSubModuleGroup")
  self.WaitingList_OnClearSubModuleGroup:BindCallBack(self, self.OnClearSubModuleGroupWaitingOver)
  self.WaitingList_OnConstructSubModuleGroup = _SP.DeclarationUtil.WaitingList("WaitingList_OnConstructSubModuleGroup")
  self.WaitingList_OnConstructSubModuleGroup:BindCallBack(self, self.OnConstructSubModuleGroupWaitingOver)
  self.WaitingList_OnInitializeSubModuleGroup = _SP.DeclarationUtil.WaitingList("WaitingList_OnInitializeSubModuleGroup")
  self.WaitingList_OnInitializeSubModuleGroup:BindCallBack(self, self.OnInitializeSubModuleGroupWaitingOver)
  self.WaitingList_OnActiveSubModuleGroup = _SP.DeclarationUtil.WaitingList("WaitingList_OnActiveSubModuleGroup")
  self.WaitingList_OnActiveSubModuleGroup:BindCallBack(self, self.OnActiveSubModuleGroupWaitingOver)
  self.WaitingList_OnInitNetworkData = _SP.DeclarationUtil.WaitingList("WaitingList_OnInitNetworkData")
  self.WaitingList_OnInitNetworkData:BindCallBack(self, self.OnInitNetworkDataWaitingOver)
  self.Delegate_OnSwitchOver = _SP.DeclarationUtil.LuaDelegate()
  if self.bPlayFade == true then
    self:AppendState(self.SwitcherState.FadeInToBlack)
  else
    self:AppendState(self.SwitcherState.ClearSubModule)
  end
end

function GameSubModuleGroupSwitcher:AppendState(TargetState)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleGroupSwitcher:AppendState : %s", tostring(_SP.FindValueKeyInTbl(self.SwitcherState, TargetState)))
  table.insert(self.StateStack, TargetState)
end

function GameSubModuleGroupSwitcher:SwitchState(TargetState)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleGroupSwitcher:SwitchState : %s", tostring(_SP.FindValueKeyInTbl(self.SwitcherState, TargetState)))
  local func = funtbl[TargetState]
  if nil ~= func then
    func(self)
  end
  self.CurrentState = TargetState
end

function GameSubModuleGroupSwitcher:OnCoreTick(DeltaTime)
  self.TimerEvent_FadeInOver:TickEvent(DeltaTime)
  self.TimerEvent_FadeOutOver:TickEvent(DeltaTime)
  self.WaitingList_OnUnInitializeSubModuleGroup:CheckAndExecuteWaitingList()
  self.WaitingList_OnClearSubModuleGroup:CheckAndExecuteWaitingList()
  self.WaitingList_OnConstructSubModuleGroup:CheckAndExecuteWaitingList()
  self.WaitingList_OnInitializeSubModuleGroup:CheckAndExecuteWaitingList()
  self.WaitingList_OnActiveSubModuleGroup:CheckAndExecuteWaitingList()
  self.WaitingList_OnInitNetworkData:CheckAndExecuteWaitingList()
  if #self.StateStack > 0 then
    self:SwitchState(self.StateStack[1])
    table.remove(self.StateStack, 1)
  end
  if self.CurrentState == self.SwitcherState.FadeInToBlack then
  elseif self.CurrentState == self.SwitcherState.FadeOutBlack then
  end
end

function GameSubModuleGroupSwitcher:OnUnInitializeSubModuleGroupWaitingOver()
  self:AppendState(self.SwitcherState.Construct)
end

function GameSubModuleGroupSwitcher:OnClearSubModuleGroupWaitingOver()
  self:AppendState(self.SwitcherState.UnInitialize)
end

function GameSubModuleGroupSwitcher:OnConstructSubModuleGroupWaitingOver()
  self:AppendState(self.SwitcherState.InitNetworkData)
end

function GameSubModuleGroupSwitcher:OnInitNetworkDataWaitingOver()
  self:AppendState(self.SwitcherState.Initialize)
end

function GameSubModuleGroupSwitcher:OnInitializeSubModuleGroupWaitingOver()
  self:AppendState(self.SwitcherState.Active)
end

function GameSubModuleGroupSwitcher:OnActiveSubModuleGroupWaitingOver()
  self:AppendState(self.SwitcherState.ActiveFinish)
end

function GameSubModuleGroupSwitcher:OnFadeInOver()
  self:AppendState(self.SwitcherState.ClearSubModule)
end

function GameSubModuleGroupSwitcher:OnFadeOutOver()
  self:AppendState(self.SwitcherState.Finish)
end

function GameSubModuleGroupSwitcher:GetSwitchParamTable()
  return self.SwitchParamTable
end

return GameSubModuleGroupSwitcher
