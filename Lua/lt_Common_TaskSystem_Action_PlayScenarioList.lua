local lt_Common_TaskSystem_Action_PlayScenarioList = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_PlayScenarioList:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioList:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioList:OnConstruct_CallFromBase Error client_param1")
    return
  end
  local Param1 = ActionConfig.client_param1
  self.ScenarioList = {}
  if type(Param1) == "string" then
    local Param1Tbl = _SP.SPUtil.split(Param1, ",")
    for i, v in ipairs(Param1Tbl) do
      if nil ~= tonumber(v) then
        table.insert(self.ScenarioList, tonumber(v))
      end
    end
  end
  if 0 == #self.ScenarioList then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioList:OnConstruct_CallFromBase Error ScenarioList")
    return
  end
  self.bPrepareCPPAssets = tonumber(ActionConfig.client_param2 or 0) > 0
end

function lt_Common_TaskSystem_Action_PlayScenarioList:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioList:StartLoading_CallFromBase CurrentScenarioList : %s ", tostring(_SP.TableToString(self.ScenarioList)))
  local FirstScenarioID = self.ScenarioList[1]
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_AssetPrepare = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
    ScenarioSys:PrepareTaskScenario(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, FirstScenarioID, self.bPrepareCPPAssets)
  else
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_PlayScenarioList:StartLoading_CallFromBase ScenarioID : %s ScenarioModule is nil ", tostring(FirstScenarioID))
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioList:GetLoadingLog()
end

function lt_Common_TaskSystem_Action_PlayScenarioList:OnScenarioAssetPrepared(ScenarioID)
  local FirstScenarioID = self.ScenarioList[1]
  if ScenarioID == FirstScenarioID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioList:OnScenarioAssetPrepared FirstScenarioID : %s ", tostring(FirstScenarioID))
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
      self.DelegateHandle_AssetPrepare = nil
    end
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioList:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PlayScenarioList:StartAction_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioList:StartAction_CallFromBase ScenarioIDList : %s ", tostring(_SP.TableToString(self.ScenarioList)))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    local PlayerParams = ScenarioSys.GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = self.ScenarioList
    PlayerParams.PlayReason = "TaskSystem_Action_PlayScenarioList"
    PlayerParams.LuaObj = self
    PlayerParams.LuaCallBack = self.OnScenarioListPlayOver
    ScenarioSys:ControllerPlay(PlayerParams)
  end
end

function lt_Common_TaskSystem_Action_PlayScenarioList:OnScenarioListPlayOver()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_PlayScenarioList:TryGetCurrentProgress()
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    local ID = ScenarioSys:GetCurrentPlayIDInQueue()
    if nil == ID then
      return 0, 0
    end
    return 0, 10
  end
  return 0, 0
end

function lt_Common_TaskSystem_Action_PlayScenarioList:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_PlayScenarioList:OnUnInitialize_CallFromBase ScenarioID : %s ", tostring(_SP.TableToString(self.ScenarioList)))
  if self:GetCurrentState() >= 2 then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule and self.ScenarioList and self.ScenarioList[1] then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys:TryUnloadAssets(self.ScenarioList[1])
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

return lt_Common_TaskSystem_Action_PlayScenarioList
