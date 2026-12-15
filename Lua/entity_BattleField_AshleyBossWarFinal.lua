local entity_BattleField_AshleyBossWarFinal = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleField")

function entity_BattleField_AshleyBossWarFinal:OnTick(DeltaTime)
  if self.BattleFieldSystem.UEBattleFieldSystem:GetCurrentBattleField() == nil then
    return
  end
  if nil ~= self.battlefield_ashleyfinal then
    local NowState = self.battlefield_ashleyfinal:GetWarState()
    if self.BossWarState ~= NowState then
      self.OnBossWarStateChange:ExecuteIfBind(NowState)
      self.BossWarState = NowState
    end
  end
end

function entity_BattleField_AshleyBossWarFinal:StartBattleField()
  self.OnBossWarStateChange = _SP.DeclarationUtil.LuaDelegate()
  if self.BattleFieldSystem ~= nil and nil ~= self.BattleFieldSystem.UEBattleFieldSystem then
    self.battlefield_ashleyfinal = self.BattleFieldSystem.UEBattleFieldSystem:GetCurrentBattleField()
    if nil ~= self.battlefield_ashleyfinal then
      self.BossWarState = self.battlefield_ashleyfinal:GetWarState()
    end
  end
end

function entity_BattleField_AshleyBossWarFinal:OnBattleFieldFinish()
  self.OnBossWarStateChange:UnBind()
  self.battlefield_ashleyfinal = nil
end

function entity_BattleField_AshleyBossWarFinal:OnBattleFieldEnd()
  self.OnBossWarStateChange:UnBind()
end

return entity_BattleField_AshleyBossWarFinal
