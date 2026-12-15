local entity_GameplayStageBase = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_GameplayStageBase")
local entity_ScenarioToActionCombatStage = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ActionCombatStage")

function entity_ScenarioToActionCombatStage:OnStageInit()
  entity_GameplayStageBase.OnStageInit(self)
  self.CppStage = UE.NewObject(UE.USPScenarioToActionCombatStage, self.Owner.UEBattleField)
  if self.CppStage ~= nil then
    self.CppStage.StageLoader = self.StageLoader
    self.CppStage:OnStageInit()
  else
    _SP.Logger.LogError(self:GetStageLogPrefix() .. " OnStageInit: Failed to create CppStage")
  end
end

function entity_ScenarioToActionCombatStage:OnStagePreStart()
  entity_GameplayStageBase.OnStagePreStart(self)
  local currentBattleAreaID = self:GetStageBattleAreaID()
  local currentBattleFieldID = self:GetStageBattleFieldID()
  _SP.Logger.Log("entity_ScenarioToActionCombatStage:OnGameplayStageEvent SwitchBattleArea CurrentBattleAreaID=" .. tostring(currentBattleAreaID) .. " CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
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
        _SP.Logger.LogError(self:GetStageLogPrefix() .. "entity_ScenarioToActionCombatStage:OnGameplayStageEvent SwitchBattleArea CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
      end
    end
  else
    self:PlayScenarios()
  end
end

function entity_ScenarioToActionCombatStage:OnBattleAreaSwitchFinish(battleAreaID)
  _SP.Logger.Log(string.format("entity_ScenarioToActionCombatStage:OnBattleAreaSwitchFinish, BattleAreaID:%d", battleAreaID))
  local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaSystem then
    local BattleAreaParam = UE.FSPGameBattleAreaParam()
    if nil ~= self.Owner and nil ~= self.Owner.BattleFieldSystem and nil ~= self.Owner.BattleFieldSystem.CachedBattleAreaParam then
      BattleAreaParam = self.Owner.BattleFieldSystem.CachedBattleAreaParam
    end
    BattleAreaSystem:StartBattleAreaWithParam(battleAreaID, BattleAreaParam)
  end
  self:PlayScenarios()
end

function entity_ScenarioToActionCombatStage:PlayScenarios()
  if self.CppStage ~= nil then
    self.CppStage:OnStagePreStart(self.Owner.UEBattleField)
  end
  if nil ~= self.Owner.BattleFieldSystem then
    self.Owner.BattleFieldSystem.bIsPlayingGameplayStageScenario = true
  end
  local scenarioIDs = self.StageLoader.ScenarioInstanceIDs
  if nil ~= scenarioIDs then
    scenarioIDs = scenarioIDs:ToTable()
    if nil ~= scenarioIDs and #scenarioIDs > 0 then
      local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
      local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
      if nil ~= scenarioSystem then
        local PlayerParams = scenarioSystem.GetPlayerParams()
        PlayerParams.ScenarioInstanceIDs = {}
        for i = 1, #scenarioIDs do
          PlayerParams.ScenarioInstanceIDs[i] = scenarioIDs[i]
        end
        PlayerParams.PlayReason = "ScenarioToBattle"
        scenarioSystem:ControllerPlay(PlayerParams)
      end
    end
  end
end

function entity_ScenarioToActionCombatStage:OnStageSequenceEnd()
  self:OnStageStart()
end

return entity_ScenarioToActionCombatStage
