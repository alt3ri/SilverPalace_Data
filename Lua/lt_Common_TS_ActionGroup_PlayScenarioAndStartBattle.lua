local lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnConstruct_CallFromBase(ActionConfig, ...)
  self.RetryTimer = nil
  self:LevelActionLog("LA-PlayScenarioAndStartBattle : Param =%s ; Param2 = %s", tostring(ActionConfig.client_param1), tostring(ActionConfig.client_param2))
  if nil == ActionConfig.client_param1 or nil == ActionConfig.client_param2 then
    self:LevelActionLogWarn("LA-PlayScenarioAndStartBattle:OnConstruct Error client_param1")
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
    self:LevelActionLogWarn("LA-PlayScenarioAndStartBattle:OnConstruct Error ScenarioList")
    return
  end
  self.TargetBattleType = tonumber(ActionConfig.client_param2)
  self.TargetBattleID = tonumber(ActionConfig.client_param3)
  local Param3 = ActionConfig.client_param3
  if type(Param3) == "string" then
    local Param3Tbl = _SP.SPUtil.split(Param3, ",")
    if Param3Tbl and Param3Tbl[1] then
      self.TargetBattleID = tonumber(Param3Tbl[1])
    end
    if Param3Tbl and Param3Tbl[2] then
      self.TargetFieldID = tonumber(Param3Tbl[2])
    end
  end
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil == self.ScenarioSys then
      self:LevelActionLogWarn("LA - PlayScenarioAndStartBattle:OnConstruct Error ScenarioSys")
    end
  end
  self.WEEModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:StartLoading_CallFromBase(...)
  self:LevelActionLog("LA - PlayScenarioAndStartBattle:StartLoading ActionID : %s ScenarioFirst ID : %s ", tostring(self.ParentAction.ActionID), tostring(self.ScenarioList[1]))
  self.DelegateHandle_AssetPrepare = self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
  self.ScenarioSys:PrepareTaskScenario(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.ScenarioList[1], false)
  if self.ParentSystem:CheckActionIsFirstScenarioInTask(self.ParentAction.TaskType, self.ParentAction.ActionID, self.ParentAction.ParentTaskID) == true then
    self:LevelActionLog("LA - PlayScenarioAndStartBattle:StartLoading ScenarioID : %s Is First in Task Will be waiting to load", tostring(self.ScenarioList[1]))
  else
    self:LevelActionLog("LA - PlayScenarioAndStartBattle:StartLoading ScenarioID : %s Is not First in Task Will not be waiting to load", tostring(self.ScenarioList[1]))
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:GetLoadingLog()
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnScenarioAssetPrepared(ScenarioID)
  if ScenarioID == self.ScenarioList[1] then
    self:LevelActionLog("lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnScenarioAssetPrepared ScenarioID : %s ", tostring(self.ScenarioList[1]))
    self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:StartCreating_CallFromBase(...)
  self:LevelActionLog("LA-PlayScenarioAndStartBattle:StartCreating_CallFromBase ScenarioID : %s ", tostring(self.ScenarioList[1]))
  self:OnCreatingOver_Base()
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnCoreTick(DeltaTime)
  if self.RetryTimer ~= nil then
    if self.RetryTimer > 0 then
      self.RetryTimer = self.RetryTimer - DeltaTime
    else
      local BattleOverrideParam = {
        BattleAreaID = self.TargetBattleID,
        BattleFieldID = self.TargetFieldID
      }
      if self.WEEModule:TryStartBattle_ScenarioBattle(BattleOverrideParam) then
        self:LevelActionLog("LA-PlayScenarioAndStartBattle:StartAction, Start BattleArea by WorldEnemyEncounterModule")
        self.DelegateHandle_OnBattleFieldFinish = self.WEEModule:RegisterOnWorldBattleFinished(self, self.OnBattleFieldFinish)
        self.RetryTimer = nil
      else
        self.RetryTimer = 1
        _SP.Logger.LogFormat("LA-PlayScenarioAndStartBattle:StartAction, Start BattleArea Failed by WorldEnemyEncounterModule, will retry after %s seconds", tostring(self.RetryTimer))
      end
    end
  end
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:StartAction_CallFromBase(...)
  self:LevelActionLog("LA-PlayScenarioAndStartBattle:StartAction_CallFromBase ScenarioID : %s ", tostring(self.ScenarioList[1]))
  local PlayerParams = {}
  PlayerParams.ScenarioInstanceIDs = self.ScenarioList
  PlayerParams.PlayReason = "PlayScenarioAndStartBattle"
  PlayerParams.LuaObj = self
  PlayerParams.LuaCallBack = self.OnScenarioListPlayOver
  self.ScenarioSys:ControllerPlay(PlayerParams)
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnScenarioListPlayOver()
  if self.TargetBattleType == 1013 then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if nil ~= NPCMonsterModule then
      self:LevelActionLog("LA-PlayScenarioAndStartBattle:OnClusterDestroyed[StartAction]")
      self.OnClusterDestroyedDelegateHandle = NPCMonsterModule:RegisterOnClusterDestroyed(self, self.OnClusterDestroyed)
    end
  elseif self.TargetBattleType == 1010 then
    local BattleOverrideParam = {
      BattleAreaID = self.TargetBattleID,
      BattleFieldID = self.TargetFieldID
    }
    if self.WEEModule:TryStartBattle_ScenarioBattle(BattleOverrideParam) then
      self.DelegateHandle_OnBattleFieldFinish = self.WEEModule:RegisterOnWorldBattleFinished(self, self.OnBattleFieldFinish)
      self:LevelActionLog("LA-PlayScenarioAndStartBattle:Start BattleArea by WorldEnemyEncounterModule")
    else
      self.RetryTimer = 1
    end
  end
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnClusterDestroyed(ClusterID)
  if ClusterID == self.TargetBattleID then
    self:LevelActionLog("LA-PlayScenarioAndStartBattle:OnClusterDestroyed [%s]", tostring(ClusterID))
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule and self.OnClusterDestroyedDelegateHandle then
      NPCMonsterModule:UnRegisterOnClusterDestroyed(self.OnClusterDestroyedDelegateHandle)
      self.OnClusterDestroyedDelegateHandle = nil
    end
    self:OnActionEnd_Base()
  end
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnBattleFieldFinish(BattleType, BattleResult)
  self:LevelActionLog("LA-PlayScenarioAndStartBattle:OnBattleFieldFinish [%s]", tostring(BattleResult))
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self.WEEModule:UnRegisterOnWorldBattleFinished(self.DelegateHandle_OnBattleFieldFinish)
    self.DelegateHandle_OnBattleFieldFinish = nil
    self:OnActionEnd_Base()
  end
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnPreDestroy_CallFromBase(...)
  self:LevelActionLog("LA-PlayScenarioAndStartBattle:OnPreDestroy")
end

function lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle:OnUnInitialize_CallFromBase()
  self:LevelActionLog("LA-PlayScenarioAndStartBattle:OnUnInitialize_CallFromBase")
  if self.DelegateHandle_AssetPrepare ~= nil and self.ScenarioSys then
    self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
  end
  if nil ~= self.DelegateHandle_OnBattleFieldFinish then
    if self.WEEModule then
      self.WEEModule:UnRegisterOnWorldBattleFinished(self.DelegateHandle_OnBattleFieldFinish)
    end
    self.DelegateHandle_OnBattleFieldFinish = nil
  end
  if nil ~= self.OnClusterDestroyedDelegateHandle then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule then
      NPCMonsterModule:UnRegisterOnClusterDestroyed(self.OnClusterDestroyedDelegateHandle)
    end
    self.OnClusterDestroyedDelegateHandle = nil
  end
end

return lt_Common_TS_ActionGroup_PlayScenarioAndStartBattle
