local lt_Common_TS_ActionGroup_MixScenarioAndInspect = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("LA - MixScenarioAndInspect:OnConstruct client_param1 : %s client_param2: %s", tostring(ActionConfig.client_param1), tostring(ActionConfig.client_param2))
  if ActionConfig.client_param1 == nil or ActionConfig.client_param2 == nil then
    self:LevelActionLogWarn("lt_Common_TS_ActionGroup_MixScenarioAndInspect:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self:ParseInitParam(ActionConfig.client_param1, ActionConfig.client_param2)
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioModuleSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  end
  self.GameplaySysDispatch = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  self.SystemFuncType = _SP.SystemFunctionController.Config.SystemFunctionType
end

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TS_ActionGroup_MixScenarioAndInspect:StartLoading_CallFromBase CurrentScenarioList : %s ", tostring(_SP.TableToString(self.FirstScenarioID)))
  if self.ScenarioModuleSys ~= nil then
    self.DelegateHandle_AssetPrepare = self.ScenarioModuleSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
    self.ScenarioModuleSys:PrepareTaskScenario(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.FirstScenarioID, false)
  else
    self:LevelActionLogWarn("lt_Common_TS_ActionGroup_MixScenarioAndInspect:StartLoading_CallFromBase ScenarioID : %s ScenarioModule is nil ", tostring(self.FirstScenarioID))
  end
end

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:OnScenarioAssetPrepared(ScenarioID)
  if ScenarioID == self.FirstScenarioID then
    self:LevelActionLog("lt_Common_TS_ActionGroup_MixScenarioAndInspect:OnScenarioAssetPrepared FirstScenarioID : %s ", tostring(self.FirstScenarioID))
    self.ScenarioModuleSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:StartAction_CallFromBase()
  self:LevelActionLog("LA - MixScenarioAndInspect:StartAction")
  local CaseInspectModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  for _, param in pairs(self.MixParam) do
    if self.SystemFuncType.CaseInspect == param.Type then
      if nil ~= CaseInspectModule then
        if CaseInspectModule:IsCaseInspectInstanceLoaded(param.ID) then
          CaseInspectModule:StartCaseInspect(param.ID)
        else
          self:LevelActionLog("LA - MixScenarioAndInspect:CaseInspectInstance ID=%d is not loaded", param.ID)
        end
      end
    elseif (self.SystemFuncType.ScenarioFloating == param.Type or self.SystemFuncType.ScenarioMutex == param.Type) and nil ~= self.ScenarioModuleSys then
      local PlayerParams = self.ScenarioModuleSys.GetPlayerParams()
      PlayerParams.ScenarioInstanceIDs = param.ID
      PlayerParams.PlayReason = "TaskSystem_Action_MixScenarioAndInspect"
      PlayerParams.LuaObj = self
      self.ScenarioModuleSys:ControllerPlay(PlayerParams)
    end
  end
  if self.GameplaySysDispatch then
    self.Handler_SystemDispatchEnd = self.GameplaySysDispatch:RegisterSystemDispatchEndDelegate(self, self.OnSystemDispatchEnd)
  end
end

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:OnSystemDispatchEnd(systemFuncType)
  self:LevelActionLog("LA - MixScenarioAndInspect:OnSystemDispatchEnd FuncType=%s ", tostring(systemFuncType))
  local allFinish = true
  for _, param in pairs(self.MixParam) do
    if param.Type == systemFuncType then
      param.SystemFinish = true
    end
    if param.SystemFinish == false then
      allFinish = false
    end
  end
  if allFinish then
    if self.GameplaySysDispatch and self.Handler_SystemDispatchEnd ~= nil then
      self.GameplaySysDispatch:UnRegisterSystemDispatchEndDelegate(self.Handler_SystemDispatchEnd)
      self.Handler_SystemDispatchEnd = nil
    end
    self:LevelActionLog("LA - MixScenarioAndInspect:OnSystemDispatchEnd AllSystemFunction Finished.")
    self:OnActionEnd_Base()
  end
end

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:OnUnInitialize_CallFromBase()
  self:LevelActionLog("LA - MixScenarioAndInspect:OnUnInitialize ScenarioID ")
  if self.DelegateHandle_AssetPrepare ~= nil then
    self.ScenarioModuleSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
  end
end

function lt_Common_TS_ActionGroup_MixScenarioAndInspect:ParseInitParam(param1, param2)
  self.MixParam = {}
  if nil == param1 or nil == param2 then
    return
  end
  local Param1Tbl = _SP.SPUtil.split(param1, "#")
  local Param2Tbl = _SP.SPUtil.split(param2, "#")
  for idx, v in ipairs(Param1Tbl) do
    local type = tonumber(v)
    if 45 == type then
      table.insert(self.MixParam, {
        Type = self.SystemFuncType.CaseInspect,
        ID = Param2Tbl[idx],
        SystemFinish = false
      })
    elseif 11 == type or 29 == type then
      local scenarioList = _SP.SPUtil.split(Param2Tbl[idx], ",")
      local sysFuncType = self.SystemFuncType.ScenarioMutex
      if 1 == #scenarioList and self.ScenarioModuleSys:GetScenarioType(scenarioList[1]) == _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
        sysFuncType = self.SystemFuncType.ScenarioFloating
      end
      table.insert(self.MixParam, {
        Type = sysFuncType,
        ID = scenarioList,
        SystemFinish = false
      })
      if nil == self.FirstScenarioID then
        self.FirstScenarioID = scenarioList[1]
      end
    end
  end
end

return lt_Common_TS_ActionGroup_MixScenarioAndInspect
