local lt_CSM_GM_TaskActionRunnerManager = {}
local TaskActionRunnerPath = "Module/CommonSubModule/SubModule_GM/ModuleSystem/lt_CSM_GM_TaskActionRunner"

local function NormalizeTaskActionParam(Value)
  if nil == Value or "" == Value then
    return nil
  end
  return Value
end

function lt_CSM_GM_TaskActionRunnerManager:OnConstruct(OwnerSystem)
  self.OwnerSystem = OwnerSystem
  self.Runners = {}
  self.NextRunnerID = 1
end

function lt_CSM_GM_TaskActionRunnerManager:AdoptRunners(Runners, NextRunnerID)
  self.Runners = Runners or {}
  self.NextRunnerID = NextRunnerID or self.NextRunnerID
  for _, Runner in pairs(self.Runners) do
    Runner.Owner = self
  end
end

function lt_CSM_GM_TaskActionRunnerManager:RunGMTaskAction(ActionTypeID, Param1, Param2, Param3)
  ActionTypeID = tonumber(ActionTypeID)
  if nil == ActionTypeID or ActionTypeID ~= math.floor(ActionTypeID) then
    self:ShowToast(string.format("TaskAction\229\144\175\229\138\168\229\164\177\232\180\165\239\188\154\233\157\158\230\179\149ActionTypeID=%s", tostring(ActionTypeID)))
    return nil
  end
  local RunnerID = self.NextRunnerID
  self.NextRunnerID = RunnerID + 1
  local Params = {
    NormalizeTaskActionParam(Param1),
    NormalizeTaskActionParam(Param2),
    NormalizeTaskActionParam(Param3)
  }
  local Runner = _SP.MakeClass(TaskActionRunnerPath).New(self, RunnerID, ActionTypeID, Params)
  self.Runners[RunnerID] = Runner
  local bStarted = Runner:Start()
  if not bStarted or Runner.bFailed then
    return nil
  end
  if nil ~= self.Runners[RunnerID] then
    self:ShowToast(string.format("TaskAction\229\183\178\229\144\175\229\138\168\239\188\154RunnerID=%d\239\188\140Type=%d\239\188\140", RunnerID, ActionTypeID))
  end
  return RunnerID
end

function lt_CSM_GM_TaskActionRunnerManager:StopGMTaskAction(RunnerID, bShowToast)
  RunnerID = tonumber(RunnerID)
  local Runner = RunnerID and self.Runners[RunnerID] or nil
  if nil == Runner then
    if false ~= bShowToast then
      self:ShowToast(string.format("TaskAction\228\184\141\229\173\152\229\156\168\239\188\154RunnerID=%s", tostring(RunnerID)))
    end
    return false
  end
  local ActionTypeID = Runner.ActionTypeID
  Runner:Stop()
  self.Runners[RunnerID] = nil
  if false ~= bShowToast then
    self:ShowToast(string.format("TaskAction\229\183\178\229\129\156\230\173\162\239\188\154RunnerID=%d\239\188\140Type=%d", RunnerID, ActionTypeID))
  end
  return true
end

function lt_CSM_GM_TaskActionRunnerManager:StopAllGMTaskActions(bShowToast)
  local StopCount = 0
  for RunnerID, Runner in pairs(self.Runners) do
    Runner:Stop()
    self.Runners[RunnerID] = nil
    StopCount = StopCount + 1
  end
  if false ~= bShowToast then
    self:ShowToast(string.format("\229\183\178\229\129\156\230\173\162\229\133\168\233\131\168TaskAction\239\188\154\230\149\176\233\135\143=%d", StopCount))
  end
end

function lt_CSM_GM_TaskActionRunnerManager:OnGMTaskActionFinished(RunnerID)
  local Runner = self.Runners[RunnerID]
  if nil == Runner then
    return
  end
  local ActionTypeID = Runner.ActionTypeID
  Runner:Cleanup()
  self.Runners[RunnerID] = nil
  self:ShowToast(string.format("TaskAction\230\137\167\232\161\140\229\174\140\230\136\144\239\188\154RunnerID=%d\239\188\140Type=%d", RunnerID, ActionTypeID))
end

function lt_CSM_GM_TaskActionRunnerManager:OnGMTaskActionFailed(RunnerID, ErrorMessage)
  local Runner = self.Runners[RunnerID]
  if nil == Runner then
    return
  end
  local ActionTypeID = Runner.ActionTypeID
  Runner:Cleanup()
  self.Runners[RunnerID] = nil
  _SP.Logger.LogError("lt_CSM_GM_TaskActionRunnerManager:RunGMTaskAction failed, RunnerID=%s, Type=%s, Error=%s", tostring(RunnerID), tostring(ActionTypeID), tostring(ErrorMessage))
  self:ShowToast(string.format("TaskAction\230\137\167\232\161\140\229\164\177\232\180\165\239\188\154RunnerID=%d\239\188\140Type=%d\239\188\140\232\175\183\230\159\165\231\156\139\230\151\165\229\191\151", RunnerID, ActionTypeID))
end

function lt_CSM_GM_TaskActionRunnerManager:ShowToast(Message)
  local PopupModule = self.OwnerSystem:GetOtherSubModule("Popup")
  local PopupSystem = PopupModule and PopupModule:GetSubModuleSystem("PopupSystem") or nil
  if nil ~= PopupSystem then
    PopupSystem:ShowToastWidget(Message)
  else
    _SP.Logger.Log("[GMTaskAction] %s", tostring(Message))
  end
end

return lt_CSM_GM_TaskActionRunnerManager
