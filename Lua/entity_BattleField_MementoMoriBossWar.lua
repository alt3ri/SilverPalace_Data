local entity_BattleField_MementoMoriBossWar = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleField")

function entity_BattleField_MementoMoriBossWar:OnTick(DeltaTime)
  entity_BattleField_MementoMoriBossWar.Super.OnTick(self, DeltaTime)
end

function entity_BattleField_MementoMoriBossWar:StartBattleField()
  self.OnBossWarStateChange = _SP.DeclarationUtil.LuaDelegate()
  if self.BattleFieldSystem ~= nil and nil ~= self.BattleFieldSystem.UEBattleFieldSystem then
    self.battlefield_mementomori = self.BattleFieldSystem.UEBattleFieldSystem:GetCurrentBattleField()
    if nil ~= self.battlefield_mementomori and nil ~= self.battlefield_mementomori.GetWarState then
      self.BossWarState = self.battlefield_mementomori:GetWarState()
    end
  end
end

function entity_BattleField_MementoMoriBossWar:OnBattleFieldFinish()
  if self.OnBossWarStateChange ~= nil then
    self.OnBossWarStateChange:UnBind()
  end
  self.battlefield_mementomori = nil
end

return entity_BattleField_MementoMoriBossWar
