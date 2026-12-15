local lt_Common_TaskSystem_Action_DoExposeTarget = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_DoExposeTarget:OnConstruct_CallFromBase(ActionConfig)
  local param1 = ActionConfig.client_param1
  if param1 then
    self.TaskID = tonumber(param1)
  else
    self.TaskID = 0
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_DoExposeTarget:OnConstruct_CallFromBase Error client_param1")
  end
  local param2 = ActionConfig.client_param2
  if param2 then
    self.IndexID = tonumber(param2)
  else
    self.IndexID = 0
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_DoExposeTarget:OnConstruct_CallFromBase Error client_param2")
  end
end

function lt_Common_TaskSystem_Action_DoExposeTarget:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_DoExposeTarget:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_DoExposeTarget:StartAction_CallFromBase(...)
  local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounter then
    self:LevelActionLog("lt_Common_TaskSystem_Action_DoExposeTarget:StartAction_CallFromBase, Register OnExposeNPC delegate")
    self.DelegateHandle_OnBattleStarted = WorldEnemyEncounter:RegisterOnWorldBattleStarted(self, self.OnExposeStarted)
  else
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_DoExposeTarget:StartAction_CallFromBase, FocusSubModule is nil.")
  end
end

function lt_Common_TaskSystem_Action_DoExposeTarget:OnExposeStarted()
  local NPCFlowSystem = _SP.ModuleManager:GetSubModule("NPCFlow")
  if NPCFlowSystem and NPCFlowSystem:CheckActionDoExposeTarget(self.TaskID, self.IndexID) then
    self:LevelActionLog("lt_Common_TaskSystem_Action_DoExposeTarget:OnExposeOver, NPC Expose Finished for TaskID: %d, IndexID: %d", self.TaskID, self.IndexID)
    self:OnActionEnd_Base()
    if self.DelegateHandle_OnBattleStarted ~= nil then
      local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
      if nil ~= WorldEnemyEncounter then
        WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
      end
      self.DelegateHandle_OnBattleStarted = nil
    end
  end
end

function lt_Common_TaskSystem_Action_DoExposeTarget:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_DoExposeTarget:OnUnInitialize_CallFromBase, Unregister OnExposeNPC delegate")
  if self.DelegateHandle_OnBattleStarted ~= nil then
    local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounter then
      WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
    end
    self.DelegateHandle_OnBattleStarted = nil
  end
end

return lt_Common_TaskSystem_Action_DoExposeTarget
