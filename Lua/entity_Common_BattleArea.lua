local entity_Common_BattleArea = {}
entity_Common_BattleArea.BattleAreaStateEnum = {
  None = 0,
  ReadyToLoad = 1,
  Loading = 2,
  ReadyToStart = 3,
  InBattle = 4,
  BattleEnd = 5,
  Max = 6
}

function entity_Common_BattleArea:OnConstruct(ID)
  self.InstanceID = ID
  self.Active = false
end

function entity_Common_BattleArea:Destroy()
  self.Active = false
end

return entity_Common_BattleArea
