local lt_Common_TaskSystem_Action_EmptyAction = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_EmptyAction:OnConstruct_CallFromBase(ActionConfig)
  self.DelayTime = tonumber(ActionConfig.client_param1 or 1)
  self.DelayTime = math.min(math.max(self.DelayTime, 1), 30)
  self:LevelActionLog("lt_Common_TaskSystem_Action_EmptyAction:OnConstruct_CallFromBase DelayTime : %s ", tostring(self.DelayTime))
  self.TimerEvent_Delay = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerEvent_Delay:Bind(self, self.OnDelayOver)
  self.FuncStack = {}
  self.ParentSystem.TickManager:RegisterTickObjectLvA(self)
end

function lt_Common_TaskSystem_Action_EmptyAction:OnDelayOver(...)
  self.TimerEvent_Delay:Reset()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_EmptyAction:OnActionEnd_CallFromBase(...)
  self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
end

function lt_Common_TaskSystem_Action_EmptyAction:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_EmptyAction:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_EmptyAction:StartAction_CallFromBase(...)
  self.TimerEvent_Delay:Start(false, self.DelayTime)
end

function lt_Common_TaskSystem_Action_EmptyAction:OnCoreTick(DeltaTime)
  self.TimerEvent_Delay:TickEvent(DeltaTime)
  if #self.FuncStack > 0 then
    local func = self.FuncStack[1]
    func(self)
    table.remove(self.FuncStack, 1)
  end
end

function lt_Common_TaskSystem_Action_EmptyAction:OnUnInitialize_CallFromBase()
  self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
end

return lt_Common_TaskSystem_Action_EmptyAction
