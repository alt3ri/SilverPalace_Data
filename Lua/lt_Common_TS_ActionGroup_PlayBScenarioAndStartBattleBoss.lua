local lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:OnConstruct_CallFromBase(ActionConfig, ...)
  self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss : Param =%s ; Param2 = %s", tostring(ActionConfig.client_param1), tostring(ActionConfig.client_param2))
  if ActionConfig.client_param1 == nil or ActionConfig.client_param2 == nil then
    self:LevelActionLogWarn("LA-PlayBScenarioAndStartBattleBoss:OnConstruct Error client_param1")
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
    self:LevelActionLogWarn("LA-PlayBScenarioAndStartBattleBoss:OnConstruct Error ScenarioList")
    return
  end
  self.TargetBattleAreaID = tonumber(ActionConfig.client_param2)
  self.TargetBattleFieldID = tonumber(ActionConfig.client_param3)
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil == self.ScenarioSys then
      self:LevelActionLogWarn("LA-PlayBScenarioAndStartBattleBoss:OnConstruct Error ScenarioSys")
    end
  end
  self.PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if nil == self.PlayerDetailDataModule then
    self:LevelActionLogWarn("LA-PlayBScenarioAndStartBattleBoss:OnConstruct Error PlayerDetailDataModule")
  end
  self.WEEModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil == self.WEEModule then
    self:LevelActionLogWarn("LA-PlayBScenarioAndStartBattleBoss:OnConstruct Error WorldEnemyEncounter")
  end
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:StartLoading_CallFromBase(...)
  self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:StartLoading ActionID : %s ScenarioFirst ID : %s ", tostring(self.ParentAction.ActionID), tostring(self.ScenarioList[1]))
  self.DelegateHandle_AssetPrepare = self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
  self.ScenarioSys:PrepareTaskScenario(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.ScenarioList[1], true)
  if self.ParentSystem:CheckActionIsFirstScenarioInTask(self.ParentAction.TaskType, self.ParentAction.ActionID, self.ParentAction.ParentTaskID) == true then
    self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:StartLoading ScenarioID : %s Is First in Task Will be waiting to load", tostring(self.ScenarioList[1]))
  else
    self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:StartLoading ScenarioID : %s Is not First in Task Will not be waiting to load", tostring(self.ScenarioList[1]))
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:GetLoadingLog()
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:OnScenarioAssetPrepared(ScenarioID)
  if ScenarioID == self.ScenarioList[1] then
    self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:OnScenarioAssetPrepared ScenarioID : %s ", tostring(self.ScenarioList[1]))
    self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:StartCreating_CallFromBase(...)
  self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:StartCreating actionID : %s ", tostring(self.ParentAction.ActionID))
  self:OnCreatingOver_Base()
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:StartAction_CallFromBase(...)
  if self.PlayerDetailDataModule then
    self.DelegateHandle_WaitRole = self.PlayerDetailDataModule:RegisterLAChangeCharacter(self, self.OnCharacterCreated)
    self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:SetMainRoleToCurTeam")
    self.PlayerDetailDataModule:SetMainRoleToCurTeam()
  end
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:OnCharacterCreated(...)
  self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:OnCharacterCreated action : %s ", tostring(self.ParentAction.ActionID))
  local PlayerParams = {}
  PlayerParams.ScenarioInstanceIDs = self.ScenarioList
  PlayerParams.PlayReason = "PlayScenarioAndStartBattleBoss"
  PlayerParams.LuaObj = self
  self.ScenarioSys:ControllerPlay(PlayerParams)
  local BattleOverrideParam = {
    BattleAreaID = self.TargetBattleAreaID,
    BattleFieldID = self.TargetBattleFieldID
  }
  self.WEEModule:TryStartBattle_Boss(BattleOverrideParam, false, true)
  if self.DelegateHandle_WaitRole ~= nil and self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:UnRegisterLAChangeCharacter(self.DelegateHandle_WaitRole)
    self.DelegateHandle_WaitRole = nil
  end
  self:OnActionEnd_Base()
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:OnPreDestroy_CallFromBase(...)
  self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:OnPreDestroy")
end

function lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss:OnUnInitialize_CallFromBase()
  self:LevelActionLog("LA-PlayBScenarioAndStartBattleBoss:OnUnInitialize")
  if self.DelegateHandle_AssetPrepare ~= nil and self.ScenarioSys then
    self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
  end
  if nil ~= self.DelegateHandle_WaitRole and self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:UnRegisterLAChangeCharacter(self.DelegateHandle_WaitRole)
    self.DelegateHandle_WaitRole = nil
  end
end

return lt_Common_TS_ActionGroup_PlayBScenarioAndStartBattleBoss
