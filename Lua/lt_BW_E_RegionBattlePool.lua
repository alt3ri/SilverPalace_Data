local lt_BW_E_RegionBattlePool = {}

function lt_BW_E_RegionBattlePool:OnConstruct(SubRegionID)
  self.SubRegionID = SubRegionID
  self.NPCGroup2BattleList = {}
end

return lt_BW_E_RegionBattlePool
