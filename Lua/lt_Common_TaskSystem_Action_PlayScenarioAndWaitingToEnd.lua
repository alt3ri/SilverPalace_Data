local lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnConstruct_CallFromBase(ActionConfig, ...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.ScenarioID = math.floor(tonumber(ActionConfig.client_param1))
  self.bPrepareCPPAssets = tonumber(ActionConfig.client_param2 or 0) > 0
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartLoading_CallFromBase ActionID : %s ScenarioID : %s ", tostring(self.ParentAction.ActionID), tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_AssetPrepare = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
    ScenarioSys:PrepareTaskScenario(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.ScenarioID, self.bPrepareCPPAssets)
    if self.ParentSystem:CheckActionIsFirstScenarioInTask(self.ParentAction.TaskType, self.ParentAction.ActionID, self.ParentAction.ParentTaskID) == true then
      self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartLoading_CallFromBase ScenarioID : %s Is First in Task Will be waiting to load", tostring(self.ScenarioID))
    else
      self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartLoading_CallFromBase ScenarioID : %s Is not First in Task Will not be waiting to load", tostring(self.ScenarioID))
      self:OnLoadingOver_Base()
    end
  else
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartLoading_CallFromBase ScenarioID : %s ScenarioModule is nil ", tostring(self.ScenarioID))
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:GetLoadingLog()
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnScenarioAssetPrepared(ScenarioID)
  if ScenarioID == self.ScenarioID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnScenarioAssetPrepared ScenarioID : %s ", tostring(self.ScenarioID))
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
      self.DelegateHandle_AssetPrepare = nil
    end
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartCreating_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartCreating_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartAction_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_PlayOver = ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:Register(self, self.OnPlayOver)
    local PlayerParams = {}
    PlayerParams.ScenarioInstanceIDs = {
      self.ScenarioID
    }
    PlayerParams.PlayReason = "PlayScenarioAndWaitingToEnd"
    PlayerParams.LuaObj = self
    PlayerParams.LuaCallBack = nil
    ScenarioSys:ControllerPlay(PlayerParams)
  else
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:StartAction_CallFromBase ScenarioID : %s ScenarioModule is nil ", tostring(self.ScenarioID))
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnPlayOver(ScenarioID)
  if ScenarioID == self.ScenarioID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnPlayOver ScenarioID : %s ", tostring(self.ScenarioID))
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    local bShouldEndAction = true
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
      self.DelegateHandle_PlayOver = nil
      ScenarioSys:TryUnloadAssets(self.ScenarioID)
      if ScenarioSys.bClearing then
        bShouldEndAction = false
      end
    else
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnPlayOver ScenarioID : %s ScenarioModule is nil ", tostring(self.ScenarioID))
    end
    if bShouldEndAction then
      self:OnActionEnd_Base()
    else
      self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnPlayOver ScenarioID : %s Stop by System Clear", tostring(self.ScenarioID))
    end
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnPreDestroy_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnPreDestroy_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= ScenarioSys and nil ~= self.DelegateHandle_PlayOver then
      ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
      self.DelegateHandle_PlayOver = nil
    end
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd:OnUnInitialize_CallFromBase ScenarioID : %s ", tostring(self.ScenarioID))
  if self:CheckCurrentState(7) then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys:StopCurrent()
      ScenarioSys:TryUnloadAssets(self.ScenarioID)
    end
  elseif self:GetCurrentState() >= 2 then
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
  if nil ~= self.DelegateHandle_PlayOver then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
      self.DelegateHandle_PlayOver = nil
    end
  end
end

return lt_Common_TaskSystem_Action_PlayScenarioAndWaitingToEnd
