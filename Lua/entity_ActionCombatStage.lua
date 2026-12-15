local entity_GameplayStageBase = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_GameplayStageBase")
local entity_ActionCombatStage = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_GameplayStageBase")

function entity_ActionCombatStage:OnStageInit()
  entity_GameplayStageBase.OnStageInit(self)
  self.CppStage = UE.NewObject(UE.USPActionCombatStage, self.Owner.UEBattleField)
  if self.CppStage ~= nil then
    self.CppStage.StageLoader = self.StageLoader
    self.CppStage:OnStageInit()
  else
    _SP.Logger.LogError(self:GetStageLogPrefix() .. " OnStageInit: Failed to create CppStage")
  end
end

function entity_ActionCombatStage:OnStagePreStart()
  entity_GameplayStageBase.OnStagePreStart(self)
  if self.CppStage ~= nil then
    self.CppStage:OnStagePreStart(self.Owner.UEBattleField)
  end
  local currentBattleAreaID = self:GetStageBattleAreaID()
  if 0 == currentBattleAreaID then
    self:OnStageStart()
  elseif -1 == currentBattleAreaID then
    _SP.Logger.LogError(self:GetStageLogPrefix() .. "entity_ActionCombatStage:OnStagePreStart SwitchBattleArea CurrentBattleAreaID=" .. tostring(currentBattleAreaID))
  else
    local currentBattleFieldID = self:GetStageBattleFieldID()
    if -1 == currentBattleFieldID then
      _SP.Logger.LogError(self:GetStageLogPrefix() .. "entity_ActionCombatStage:OnStagePreStart SwitchBattleArea CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
      return
    end
    _SP.Logger.Log("entity_ActionCombatStage:OnStagePreStart SwitchBattleArea CurrentBattleAreaID=" .. tostring(currentBattleAreaID) .. " CurrentBattleFieldID=" .. tostring(currentBattleFieldID))
    if currentBattleAreaID > 0 and currentBattleFieldID > 0 then
      local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
      if nil ~= BattleAreaSystem then
        local callback = {
          func = self.OnBattleAreaSwitchFinish,
          object = self,
          TargetID = currentBattleAreaID
        }
        BattleAreaSystem:CreateBattleAreaForDungeon(currentBattleAreaID, currentBattleFieldID, callback)
      end
    end
  end
end

function entity_ActionCombatStage:GetStageBattleAreaID()
  if self.StageLoader == nil then
    return -1
  end
  return self.StageLoader.BattleAreaID
end

function entity_ActionCombatStage:GetStageBattleFieldID()
  if self.StageLoader == nil then
    return -1
  end
  return self.StageLoader.BattleFieldID
end

function entity_ActionCombatStage:OnBattleAreaSwitchFinish(battleAreaID)
  _SP.Logger.Log(string.format("entity_ActionCombatStage:OnBattleAreaSwitchFinish, BattleAreaID:%d", battleAreaID))
  local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaSystem then
    local BattleAreaParam = UE.FSPGameBattleAreaParam()
    if nil ~= self.Owner and nil ~= self.Owner.BattleFieldSystem and nil ~= self.Owner.BattleFieldSystem.CachedBattleAreaParam then
      BattleAreaParam = self.Owner.BattleFieldSystem.CachedBattleAreaParam
    end
    BattleAreaSystem:StartBattleAreaWithParam(battleAreaID, BattleAreaParam)
  end
  self:OnStageStart()
end

function entity_ActionCombatStage:OnStageStart()
  entity_GameplayStageBase.OnStageStart(self)
  if self.CppStage ~= nil then
    self.CppStage:OnStageStart()
  end
  local currentBattleFieldID = self:GetStageBattleFieldID()
  if nil ~= self.Owner and nil ~= self.Owner.BattleFieldSystem then
    self.Owner.BattleFieldSystem:PlayBattleAudio(currentBattleFieldID)
    self.Owner.BattleFieldSystem:OnBattleFieldStart(currentBattleFieldID)
  end
end

function entity_ActionCombatStage:OnStageTick(DeltaSeconds)
  if self.CppStage ~= nil then
    self.CppStage:OnStageTick(DeltaSeconds)
  end
end

function entity_ActionCombatStage:OnStageEnd()
  entity_GameplayStageBase.OnStageEnd(self)
  local battleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil == battleAreaModule then
    _SP.Logger.LogError("entity_ActionCombatStage:OnStageEnd BattleAreaSubModule not found")
  else
    battleAreaModule:NotifyBattleFinishChangeState()
  end
  if nil ~= self.CppStage then
    self.CppStage:OnStageEnd()
  end
end

return entity_ActionCombatStage
