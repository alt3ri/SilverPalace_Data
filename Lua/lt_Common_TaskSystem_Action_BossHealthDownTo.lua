local lt_Common_TaskSystem_Action_BossHealthDownTo = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_BossHealthDownTo:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_BossHealthDownTo:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_BossHealthDownTo:OnConstruct_CallFromBase Error client_param1")
  end
  self.TargetPercent = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_BossHealthDownTo:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_BossHealthDownTo:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_BossHealthDownTo:StartAction_CallFromBase(...)
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    self.BossHealthChangeEventID = BattleFieldModule:RegisterBattleHealthChangeDelegate(self, self.OnBossHealthChange)
  end
end

function lt_Common_TaskSystem_Action_BossHealthDownTo:OnBossHealthChange(LastHealth, NowHealth, MaxHealth)
  self.TargetPercent = self.TargetPercent or 5
  local CurrentPercent = NowHealth / MaxHealth * 100
  self:LevelActionLog("lt_Common_TaskSystem_Action_BossHealthDownTo:OnBossHealthChange NowHealth " .. tostring(NowHealth) .. " MaxHealth " .. tostring(MaxHealth))
  if CurrentPercent <= self.TargetPercent then
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnRegisterBattleHealthChangeDelegate(self.BossHealthChangeEventID)
      self.BossHealthChangeEventID = nil
    end
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_BossHealthDownTo:OnUnInitialize_CallFromBase()
  if self.BossHealthChangeEventID ~= nil then
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnRegisterBattleHealthChangeDelegate(self.BossHealthChangeEventID)
      self.BossHealthChangeEventID = nil
    end
  end
end

return lt_Common_TaskSystem_Action_BossHealthDownTo
