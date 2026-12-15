local lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnConstruct_CallFromBase(ActionConfig, ...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnConstruct_CallFromBase Error client_param1")
  end
  self.ScenarioID = math.floor(tonumber(ActionConfig.client_param1 or 0))
  if nil == ActionConfig.client_param2 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLevel:OnConstruct_CallFromBase Error client_param2")
  end
  self.OpenLevelID = math.floor(tonumber(ActionConfig.client_param2 or 0))
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:StartAction_CallFromBase ScenarioID : %s", tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_FadeOut = ScenarioSys:RegisterFadeOut(self, self.OnFadeOut, self.ScenarioID)
    self.DelegateHandle_PlayOver = ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:Register(self, self.OnPlayOver)
  end
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:RealExecute()
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= self.DelegateHandle_FadeOut then
      ScenarioSys:UnRegisterFadeOut(self.ScenarioID, self.DelegateHandle_FadeOut)
      self.DelegateHandle_FadeOut = nil
    end
    if nil ~= self.DelegateHandle_PlayOver then
      ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
      self.DelegateHandle_PlayOver = nil
    end
  end
  local WorldRegion = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if nil == WorldRegion then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:SwitchMainLevel WorldRegionModule is nil")
    return
  end
  WorldRegion:ReleaseHoldForTravelToMap(self.OpenLevelID)
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnFadeOut()
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnFadeOut ScenarioID : %s", tostring(self.ScenarioID))
  self:RealExecute()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnPlayOver(ScenarioID)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnPlayOver ScenarioID : %s", tostring(self.ScenarioID))
  if ScenarioID ~= self.ScenarioID then
    return
  end
  self:RealExecute()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnPreDestroy_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel:OnUnInitialize_CallFromBase()
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= self.DelegateHandle_FadeOut then
      ScenarioSys:UnRegisterFadeOut(self.ScenarioID, self.DelegateHandle_FadeOut)
      self.DelegateHandle_FadeOut = nil
    end
    if nil ~= self.DelegateHandle_PlayOver then
      ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
      self.DelegateHandle_PlayOver = nil
    end
  end
end

return lt_Common_TaskSystem_Action_OnTargetScenarioFadeOutOpenLevel
