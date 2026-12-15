local entity_BattleStateListener = {
  BattleField = nil,
  Processor = nil,
  SceneLogicHandleMap = {}
}

function entity_BattleStateListener:StartBattleField_Base()
  self:StartBattleField()
end

function entity_BattleStateListener:StartBattleField()
end

function entity_BattleStateListener:OnBattleFieldEnd_Base()
  self:OnBattleFieldEnd()
  self.Processor = nil
end

function entity_BattleStateListener:OnBattleFieldEnd()
end

function entity_BattleStateListener:OnTick_Base(DeltaTime)
  self:OnTick(DeltaTime)
end

function entity_BattleStateListener:OnTick(DeltaTime)
end

return entity_BattleStateListener
