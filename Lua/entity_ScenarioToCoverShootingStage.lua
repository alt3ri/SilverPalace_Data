local entity_GameplayStageBase = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_GameplayStageBase")
local entity_ActionCombatStage = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ActionCombatStage")
local entity_ScenarioToCoverShootingStage = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ScenarioToActionCombatStage")

function entity_ScenarioToCoverShootingStage:OnStageInit()
  entity_GameplayStageBase.OnStageInit(self)
  self.CppStage = UE.NewObject(UE.USPScenarioToCoverShootingStage, self.Owner.UEBattleField)
  if self.CppStage ~= nil then
    self.CppStage.StageLoader = self.StageLoader
    self.CppStage:OnStageInit()
  else
    _SP.Logger.LogError(self:GetStageLogPrefix() .. " OnStageInit: Failed to create CppStage")
  end
end

function entity_ScenarioToCoverShootingStage:OnStagePreStart()
  entity_GameplayStageBase.OnStagePreStart(self)
  self.bBattleAreaSwitchFinished = false
  self.bScenarioPlayFinished = false
  self.bOnStageStartCalled = false
  local currentBattleAreaID = self:GetStageBattleAreaID()
  local currentBattleFieldID = self:GetStageBattleFieldID()
  _SP.Logger.LogWithGFrameNumber("entity_ScenarioToCoverShootingStage:OnGameplayStageEvent SwitchBattleArea CurrentBattleAreaID=" .. tostring(currentBattleAreaID) .. " CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
  local bNeedSwitchBattleArea = false
  if currentBattleAreaID > 0 then
    local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaSystem then
      local callback = {
        func = self.OnBattleAreaSwitchFinish,
        object = self,
        TargetID = currentBattleAreaID
      }
      if currentBattleFieldID > 0 then
        bNeedSwitchBattleArea = true
        BattleAreaSystem:CreateBattleAreaForDungeon(currentBattleAreaID, currentBattleFieldID, callback)
      else
        _SP.Logger.LogError(self:GetStageLogPrefix() .. "entity_ScenarioToCoverShootingStage:OnGameplayStageEvent SwitchBattleArea CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
      end
    end
  end
  if not bNeedSwitchBattleArea then
    self.bBattleAreaSwitchFinished = true
  end
  self:PlayScenarios()
  self:CheckPreStartAllFinished()
end

function entity_ScenarioToCoverShootingStage:OnBattleAreaSwitchFinish(battleAreaID)
  _SP.Logger.LogWithGFrameNumber(string.format("entity_ScenarioToCoverShootingStage:OnBattleAreaSwitchFinish, BattleAreaID:%d", battleAreaID))
  local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaSystem then
    local BattleAreaParam = UE.FSPGameBattleAreaParam()
    if nil ~= self.Owner and nil ~= self.Owner.BattleFieldSystem and nil ~= self.Owner.BattleFieldSystem.CachedBattleAreaParam then
      BattleAreaParam = self.Owner.BattleFieldSystem.CachedBattleAreaParam
    end
    BattleAreaSystem:StartBattleAreaWithParam(battleAreaID, BattleAreaParam)
  end
  self.bBattleAreaSwitchFinished = true
  self:CheckPreStartAllFinished()
end

function entity_ScenarioToCoverShootingStage:PlayScenarios()
  local scenarioIDs = self.StageLoader.ScenarioInstanceIDs
  if nil ~= scenarioIDs then
    scenarioIDs = scenarioIDs:ToTable()
  end
  if nil ~= scenarioIDs and #scenarioIDs > 0 then
    local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
    local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= scenarioSystem then
      local PlayerParams = scenarioSystem.GetPlayerParams()
      PlayerParams.ScenarioInstanceIDs = {}
      PlayerParams.LuaObj = self
      PlayerParams.LuaCallBack = self.OnScenarioEnd
      for i = 1, #scenarioIDs do
        PlayerParams.ScenarioInstanceIDs[i] = scenarioIDs[i]
        _SP.Logger.LogWithGFrameNumber(self:GetStageLogPrefix() .. " PlayScenarios: Play scenario instance id: " .. tostring(scenarioIDs[i]))
      end
      PlayerParams.PlayReason = "ScenarioToCoverShooting"
      scenarioSystem:ControllerPlay(PlayerParams)
    end
  else
    _SP.Logger.LogWithGFrameNumber(self:GetStageLogPrefix() .. " PlayScenarios: No scenario instance ids to play")
    self.bScenarioPlayFinished = true
  end
end

function entity_ScenarioToCoverShootingStage:OnScenarioEnd()
  _SP.Logger.LogWithGFrameNumber("entity_ScenarioToCoverShootingStage:OnScenarioEnd")
  if self.CppStage ~= nil then
    self.CppStage:OnStagePreStart(self.Owner.UEBattleField)
  end
  self.bScenarioPlayFinished = true
  self:CheckPreStartAllFinished()
end

function entity_ScenarioToCoverShootingStage:CheckPreStartAllFinished()
  if self.bOnStageStartCalled then
    return
  end
  if not self.bBattleAreaSwitchFinished or not self.bScenarioPlayFinished then
    return
  end
  self.bOnStageStartCalled = true
  _SP.Logger.LogWithGFrameNumber(self:GetStageLogPrefix() .. " CheckPreStartAllFinished: BattleArea switch and scenario play are both finished, start stage")
  self:OnStageStart()
end

function entity_ScenarioToCoverShootingStage:OnStageStart()
  entity_ActionCombatStage.OnStageStart(self)
  if self.Owner.BattleFieldSystem ~= nil and nil ~= self.Owner.BattleFieldSystem.ShootingStageEvent and self.StageLoader and self.StageLoader.ShootingType ~= UE.ESPShootingStageLuaEvent.None then
    _SP.Logger.LogWithGFrameNumber(string.format("entity_ScenarioToCoverShootingStage:OnStageStart, Broadcast ShootingStageEvent, ShootingType=%s", tostring(self.StageLoader.ShootingType)))
    self.Owner.BattleFieldSystem.ShootingStageEvent:Broadcast(self.StageLoader.ShootingType)
  end
end

return entity_ScenarioToCoverShootingStage
