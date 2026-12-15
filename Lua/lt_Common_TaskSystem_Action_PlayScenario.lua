local lt_Common_TaskSystem_Action_PlayScenario = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_PlayScenario:OnConstruct_CallFromBase(ActionConfig, ...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenario:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.ScenarioID = math.floor(tonumber(ActionConfig.client_param1 or 0))
  self.bPrepareCPPAssets = tonumber(ActionConfig.client_param2 or 0) > 0
end

function lt_Common_TaskSystem_Action_PlayScenario:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:StartLoading_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_AssetPrepare = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
    ScenarioSys:PrepareTaskScenario(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.ScenarioID, self.bPrepareCPPAssets)
    if self.ParentSystem:CheckActionIsFirstScenarioInTask(self.ParentAction.TaskType, self.ParentAction.ActionID, self.ParentAction.ParentTaskID) == true then
      self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:StartLoading_CallFromBase ScenarioID : %s Is First in Task Will be waiting to load", tostring(self.ScenarioID))
    else
      self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:StartLoading_CallFromBase ScenarioID : %s Is not First in Task Will not be waiting to load", tostring(self.ScenarioID))
      self:OnLoadingOver_Base()
    end
  end
end

function lt_Common_TaskSystem_Action_PlayScenario:GetLoadingLog()
end

function lt_Common_TaskSystem_Action_PlayScenario:OnScenarioAssetPrepared(ScenarioID)
  if ScenarioID == self.ScenarioID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:OnScenarioAssetPrepared ScenarioID : %s ", tostring(self.ScenarioID))
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
      self.DelegateHandle_AssetPrepare = nil
    end
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TaskSystem_Action_PlayScenario:StartCreating_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:StartCreating_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayScenario:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:StartAction_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    local PlayerParams = {}
    PlayerParams.ScenarioInstanceIDs = {
      self.ScenarioID
    }
    PlayerParams.PlayReason = "TaskSystem_Action_PlayScenario"
    PlayerParams.LuaObj = self
    PlayerParams.LuaCallBack = nil
    ScenarioSys:ControllerPlay(PlayerParams)
  else
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenario:StartAction_CallFromBase ScenarioID : %s ScenarioModule is nil ", tostring(self.ScenarioID))
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_PlayScenario:OnPreDestroy_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_PlayScenario:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenario:OnUnInitialize_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  if self:GetCurrentState() >= 2 then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys:TryUnloadAssets(self.ScenarioID)
    end
  end
  if nil ~= self.DelegateHandle_AssetPrepare then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
      self.DelegateHandle_AssetPrepare = nil
    end
  end
end

return lt_Common_TaskSystem_Action_PlayScenario
