local entity_GameplayStageBase = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_GameplayStageBase")
local entity_ActionCombatStage = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ActionCombatStage")
local entity_CoverShootingStage = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ActionCombatStage")

function entity_CoverShootingStage:OnStageInit()
  entity_GameplayStageBase.OnStageInit(self)
  self.CppStage = UE.NewObject(UE.USPCoverShootingStage, self.Owner.UEBattleField)
  if self.CppStage ~= nil then
    self.CppStage.StageLoader = self.StageLoader
    self.CppStage:OnStageInit()
  else
    _SP.Logger.LogError(self:GetStageLogPrefix() .. " OnStageInit: Failed to create CppStage")
  end
end

function entity_CoverShootingStage:OnStageStart()
  entity_ActionCombatStage.OnStageStart(self)
  if self.Owner.BattleFieldSystem ~= nil and nil ~= self.Owner.BattleFieldSystem.ShootingStageEvent and self.StageLoader and self.StageLoader.ShootingType ~= UE.ESPShootingStageLuaEvent.None then
    _SP.Logger.LogWithGFrameNumber(string.format("entity_CoverShootingStage:OnStageStart, Broadcast ShootingStageEvent, ShootingType=%s", tostring(self.StageLoader.ShootingType)))
    self.Owner.BattleFieldSystem.ShootingStageEvent:Broadcast(self.StageLoader.ShootingType)
  end
end

return entity_CoverShootingStage
