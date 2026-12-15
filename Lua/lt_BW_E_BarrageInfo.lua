local lt_BW_E_BarrageInfo = {}

function lt_BW_E_BarrageInfo:OnConstruct(ID, BarrageCfg, TurnSeatID, StartShowTime, EndShowTime)
  self.ID = ID
  self.BarrageCfg = BarrageCfg
  self.TurnSeatID = TurnSeatID
  self.StartShowTime = StartShowTime
  self.EndShowTime = EndShowTime
  self.ProgressToAdd = 0
end

return lt_BW_E_BarrageInfo
