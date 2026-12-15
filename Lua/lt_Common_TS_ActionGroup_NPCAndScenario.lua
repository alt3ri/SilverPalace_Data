local lt_Common_TS_ActionGroup_NPCAndScenario = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TS_ActionGroup_NPCAndScenario:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("LA - NPCAndScenario:OnConstruct client_param1 : %s client_param2: %s", tostring(ActionConfig.client_param1), tostring(ActionConfig.client_param2))
  if ActionConfig.client_param1 == nil or ActionConfig.client_param2 == nil then
    self:LevelActionLogWarn("LA - NPCAndScenario:OnConstruct_CallFromBase Error param.")
    return
  end
  self:ParseInitParam(ActionConfig.client_param1, ActionConfig.client_param2, ActionConfig.client_param3)
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioModuleSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  end
end

function lt_Common_TS_ActionGroup_NPCAndScenario:StartLoading_CallFromBase(...)
  self:LevelActionLog("LA - NPCAndScenario:StartLoading Current ScenarioList : %s ", tostring(self.ScenarioList[1]))
  if self.ScenarioModuleSys ~= nil then
    self.DelegateHandle_AssetPrepare = self.ScenarioModuleSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
    self.ScenarioModuleSys:PrepareTaskScenario(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.ScenarioList[1], false)
  else
    self:LevelActionLogWarn("LA - NPCAndScenario:StartLoading ScenarioID : %s ScenarioModule is nil ", tostring(self.ScenarioList[1]))
  end
end

function lt_Common_TS_ActionGroup_NPCAndScenario:OnScenarioAssetPrepared(ScenarioID)
  if ScenarioID == self.ScenarioList[1] then
    self:LevelActionLog("LA - NPCAndScenario:OnScenarioAssetPrepared Scenario : %s ", tostring(self.ScenarioList[1]))
    self.ScenarioModuleSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TS_ActionGroup_NPCAndScenario:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TS_ActionGroup_NPCAndScenario:StartAction_CallFromBase()
  self:LevelActionLog("LA - NPCAndScenario:StartAction")
  self.FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  if self.FunctionalNPCModule ~= nil then
    self.Handler_NPCFuncModule = self.FunctionalNPCModule:RegisterFunctionalNPCInnerStateChange(self.NPCID, self, self.OnNPCStateChange)
  end
end

function lt_Common_TS_ActionGroup_NPCAndScenario:OnNPCStateChange(LastState, CurrentState)
  self:LevelActionLog("LA - NPCAndScenario:OnNPCStateChange CurrentState=%s ", tostring(CurrentState))
  if CurrentState == self.NPCState then
    if self.Handler_NPCFuncModule ~= nil and nil ~= self.FunctionalNPCModule then
      self.FunctionalNPCModule:UnregisterFunctionalNPCInnerStateChange(self.Handler_NPCFuncModule)
      self.Handler_NPCFuncModule = nil
    end
    local PlayerParams = self.ScenarioModuleSys:GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = self.ScenarioList
    PlayerParams.PlayReason = "NPCAndScenario"
    PlayerParams.LuaObj = self
    if self.bWaitScenarioEnd then
      PlayerParams.LuaCallBack = self.OnScenarioListPlayOver
    end
    self.ScenarioModuleSys:ControllerPlay(PlayerParams)
    if self.bWaitScenarioEnd == false then
      self:OnActionEnd_Base()
    end
  end
end

function lt_Common_TS_ActionGroup_NPCAndScenario:OnScenarioListPlayOver()
  self:LevelActionLog("LA - NPCAndScenario:OnNPCStateChange OnScenarioListPlayOver.")
  self:OnActionEnd_Base()
end

function lt_Common_TS_ActionGroup_NPCAndScenario:OnUnInitialize_CallFromBase()
  self:LevelActionLog("LA - NPCAndScenario:OnUnInitialize ScenarioID ")
  if self.DelegateHandle_AssetPrepare ~= nil then
    self.ScenarioModuleSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
  end
  if nil ~= self.Handler_NPCFuncModule and nil ~= self.FunctionalNPCModule then
    self.FunctionalNPCModule:UnregisterFunctionalNPCInnerStateChange(self.Handler_NPCFuncModule)
    self.Handler_NPCFuncModule = nil
  end
end

function lt_Common_TS_ActionGroup_NPCAndScenario:ParseInitParam(param1, param2, param3)
  if nil == param1 or nil == param2 then
    self:LevelActionLogWarn("LA - NPCAndScenario:ParseInitParam Error.")
    return
  end
  local Param1Tbl = _SP.SPUtil.split(param1, "#")
  local Param2Tbl = _SP.SPUtil.split(param2, "#")
  if 2 ~= #Param1Tbl or 0 == #Param2Tbl then
    self:LevelActionLogWarn("LA - NPCAndScenario:ParseInitParam Error.")
    return
  end
  self.ScenarioList = {}
  for _, v in pairs(Param2Tbl) do
    table.insert(self.ScenarioList, tonumber(v))
  end
  self.NPCID = tonumber(Param1Tbl[1])
  self.NPCState = tonumber(Param1Tbl[2])
  self.bWaitScenarioEnd = 1 == tonumber(param3)
end

return lt_Common_TS_ActionGroup_NPCAndScenario
