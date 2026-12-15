local lt_Common_TaskSystem_Action_TimeCountDown = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TimeCountDown:OnConstruct_CallFromBase(ActionConfig)
  self.DelayTime = tonumber(ActionConfig.client_param1 or 1)
  self.DelayTime = math.max(self.DelayTime, 1)
  self.RedTime = tonumber(ActionConfig.client_param2 or 3)
  self.RedTime = math.max(self.RedTime, 1)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TimeCountDown:OnConstruct_CallFromBase DelayTime : %s ", tostring(self.DelayTime))
  self.TimerEvent_Delay = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerEvent_Delay:Bind(self, self.OnDelayOver)
  self.ParentSystem.TickManager:RegisterTickObject(self)
end

function lt_Common_TaskSystem_Action_TimeCountDown:OnDelayOver(...)
  self.TimerEvent_Delay:Reset()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_TimeCountDown:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TimeCountDown:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TimeCountDown:OnCoreTick(DeltaTime)
  if self.TimerEvent_Delay ~= nil then
    self.TimerEvent_Delay:TickEvent(DeltaTime)
    if nil ~= self.CountDownController then
      self.CountDownController:SetTime(self.TimerEvent_Delay:GetRemainingTime())
    end
  end
end

function lt_Common_TaskSystem_Action_TimeCountDown:StartAction_CallFromBase(...)
  self.TimerEvent_Delay:Start(false, self.DelayTime)
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.CountDownController = CommonUISubModule:GetCountdownController("lt_Common_TaskSystem_Action_TimeCountDown", self.RedTime)
  end
  if self.CountDownController ~= nil then
    self.CountDownController:SetTime(self.DelayTime)
    self.CountDownController:Activate()
  end
end

function lt_Common_TaskSystem_Action_TimeCountDown:OnUnInitialize_CallFromBase()
  self.ParentSystem.TickManager:UnRegisterTickObject(self)
  self.TimerEvent_Delay:Reset()
  if self.CountDownController ~= nil then
    self.CountDownController:DeActivate()
  end
end

return lt_Common_TaskSystem_Action_TimeCountDown
