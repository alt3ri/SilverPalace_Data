local lt_Common_TaskSystem_Action_DoExpose = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_DoExpose:OnConstruct_CallFromBase(ActionConfig)
  self.FuncStack = {}
end

function lt_Common_TaskSystem_Action_DoExpose:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_DoExpose:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_DoExpose:StartAction_CallFromBase(...)
  local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounter then
    self:LevelActionLog("lt_Common_TaskSystem_Action_DoExpose:StartAction_CallFromBase, Register OnExposeNPC delegate")
    self.DelegateHandle_OnBattleStarted = WorldEnemyEncounter:RegisterOnWorldBattleStarted(self, self.OnExposeStarted)
  else
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_DoExpose:StartAction_CallFromBase, FocusSubModule is nil.")
  end
end

function lt_Common_TaskSystem_Action_DoExpose:OnExposeStarted(ExposeNPCID)
  self:LevelActionLog("lt_Common_TaskSystem_Action_DoExpose:OnExposeOver, NPC Expose Finished for NPCInstanceID: %d", ExposeNPCID)
  self:OnActionEnd_Base()
  if self.DelegateHandle_OnBattleStarted ~= nil then
    local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounter then
      WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
    end
    self.DelegateHandle_OnBattleStarted = nil
  end
end

function lt_Common_TaskSystem_Action_DoExpose:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_DoExpose:OnUnInitialize_CallFromBase, Unregister OnExposeNPC delegate")
  if self.DelegateHandle_OnBattleStarted ~= nil then
    local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounter then
      WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
    end
    self.DelegateHandle_OnBattleStarted = nil
  end
end

return lt_Common_TaskSystem_Action_DoExpose
