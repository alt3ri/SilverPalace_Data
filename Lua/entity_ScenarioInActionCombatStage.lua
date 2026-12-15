local entity_GameplayStageBase = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_GameplayStageBase")
local entity_ScenarioInActionCombatStage = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ScenarioToActionCombatStage")

function entity_ScenarioInActionCombatStage:OnStageInit()
  entity_GameplayStageBase.OnStageInit(self)
  self.CppStage = UE.NewObject(UE.USPScenarioInActionCombatStage, self.Owner.UEBattleField)
  if self.CppStage ~= nil then
    self.CppStage.StageLoader = self.StageLoader
    self.CppStage:OnStageInit()
  else
    _SP.Logger.LogError(self:GetStageLogPrefix() .. " OnStageInit: Failed to create CppStage")
  end
end

function entity_ScenarioInActionCombatStage:OnStagePreStart()
  entity_GameplayStageBase.OnStagePreStart(self)
  local currentBattleAreaID = self:GetStageBattleAreaID()
  local currentBattleFieldID = self:GetStageBattleFieldID()
  _SP.Logger.Log("entity_ScenarioInActionCombatStage:OnGameplayStageEvent SwitchBattleArea CurrentBattleAreaID=" .. tostring(currentBattleAreaID) .. " CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
  if currentBattleAreaID > 0 then
    local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaSystem then
      local callback = {
        func = self.OnBattleAreaSwitchFinish,
        object = self,
        TargetID = currentBattleAreaID
      }
      if currentBattleFieldID > 0 then
        BattleAreaSystem:CreateBattleAreaForDungeon(currentBattleAreaID, currentBattleFieldID, callback)
      else
        _SP.Logger.LogError(self:GetStageLogPrefix() .. "entity_ScenarioInActionCombatStage:OnGameplayStageEvent SwitchBattleArea CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
      end
    end
  else
    _SP.Logger.LogError(self:GetStageLogPrefix() .. "entity_ScenarioInActionCombatStage:OnGameplayStageEvent SwitchBattleArea fail CurrentBattleAreaID=" .. tostring(currentBattleAreaID))
  end
end

function entity_ScenarioInActionCombatStage:OnBattleAreaSwitchFinish(battleAreaID)
  _SP.Logger.Log(string.format("entity_ScenarioInActionCombatStage:OnBattleAreaSwitchFinish, BattleAreaID:%d", battleAreaID))
  local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaSystem then
    local BattleAreaParam = UE.FSPGameBattleAreaParam()
    if nil ~= self.Owner and nil ~= self.Owner.BattleFieldSystem and nil ~= self.Owner.BattleFieldSystem.CachedBattleAreaParam then
      BattleAreaParam = self.Owner.BattleFieldSystem.CachedBattleAreaParam
    end
    BattleAreaParam.StartBattleImmediately = false
    BattleAreaSystem:StartBattleAreaWithParam(battleAreaID, BattleAreaParam)
  end
  self:PlayScenarios()
end

return entity_ScenarioInActionCombatStage
