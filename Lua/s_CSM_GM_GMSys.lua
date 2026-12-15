local s_CSM_GM_GMSys = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TaskActionRunnerManagerPath = "Module/CommonSubModule/SubModule_GM/ModuleSystem/lt_CSM_GM_TaskActionRunnerManager"

function s_CSM_GM_GMSys:OnConstruct(waitingList)
  self.closeHighUITimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.closeHighUITimer:Bind(self, self.OnCloseHighUIWidget)
  self.needClose = false
  self.OnCloseHighUIWidgetEvent = _SP.DeclarationUtil.LuaDelegate()
  self.OpenHighTestWidgetEvent = _SP.DeclarationUtil.LuaDelegate()
  self.GMTaskActionRunnerManager = _SP.MakeClass(TaskActionRunnerManagerPath).New(self)
end

function s_CSM_GM_GMSys:OnInitialize(waitingList)
end

function s_CSM_GM_GMSys:OnActive()
end

function s_CSM_GM_GMSys:OnCloseHighUIWidget()
  self.OnCloseHighUIWidgetEvent:ExecuteIfBind()
end

function s_CSM_GM_GMSys:OpenHighTestWidget()
  self.ParentSubModule:OpenWidget("UMG_Common_GMTestHighUI")
  self.needClose = true
end

function s_CSM_GM_GMSys:OnCoreTick(DeltaTime)
  self.closeHighUITimer:TickEvent(DeltaTime)
  if self.needClose then
    self.needClose = false
    self.closeHighUITimer:Start(false, 5)
  end
end

function s_CSM_GM_GMSys:OnClear(waitingList)
  self:GetGMTaskActionRunnerManager():StopAllGMTaskActions(false)
end

function s_CSM_GM_GMSys:OnUnInitialize()
  self:GetGMTaskActionRunnerManager():StopAllGMTaskActions(false)
end

function s_CSM_GM_GMSys:GetGMTaskActionRunnerManager()
  if self.GMTaskActionRunnerManager ~= nil and self.GMTaskActionRunnerManager.OwnerSystem ~= self then
    self.GMTaskActionRunnerManager:StopAllGMTaskActions(false)
    self.GMTaskActionRunnerManager = nil
  end
  if self.GMTaskActionRunnerManager == nil then
    self.GMTaskActionRunnerManager = _SP.MakeClass(TaskActionRunnerManagerPath).New(self)
    if nil ~= self.GMTaskActionRunners then
      self.GMTaskActionRunnerManager:AdoptRunners(self.GMTaskActionRunners, self.NextGMTaskActionRunnerID)
      self.GMTaskActionRunners = nil
      self.NextGMTaskActionRunnerID = nil
    end
  end
  return self.GMTaskActionRunnerManager
end

function s_CSM_GM_GMSys:RunGMTaskAction(ActionTypeID, Param1, Param2, Param3)
  return self:GetGMTaskActionRunnerManager():RunGMTaskAction(ActionTypeID, Param1, Param2, Param3)
end

function s_CSM_GM_GMSys:StopGMTaskAction(RunnerID, bShowToast)
  return self:GetGMTaskActionRunnerManager():StopGMTaskAction(RunnerID, bShowToast)
end

function s_CSM_GM_GMSys:StopAllGMTaskActions(bShowToast)
  return self:GetGMTaskActionRunnerManager():StopAllGMTaskActions(bShowToast)
end

function s_CSM_GM_GMSys:OnGMTaskActionFinished(RunnerID)
  return self:GetGMTaskActionRunnerManager():OnGMTaskActionFinished(RunnerID)
end

function s_CSM_GM_GMSys:OnGMTaskActionFailed(RunnerID, ErrorMessage)
  return self:GetGMTaskActionRunnerManager():OnGMTaskActionFailed(RunnerID, ErrorMessage)
end

return s_CSM_GM_GMSys
