local lt_BW_C_Clue = {}
local ECaseCluePutType = _SP.DataManager.DataEnumTypeConfig.CaseCluePutType

function lt_BW_C_Clue:OnConstruct(CaseID, ClueID, ClueState, GainTime)
  self.CaseID = CaseID
  self.ClueID = ClueID
  self.ClueState = ClueState
  self.NodeID = 0
  self.GainTime = GainTime or 0
  self.Deduced = false
  self.ClueUICfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, ClueID)
  self.PClueCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseClueTable, ClueID)
end

function lt_BW_C_Clue:IsAutoPut()
  return self.PClueCfg ~= nil and self.PClueCfg.CluePutType == ECaseCluePutType.Auto
end

return lt_BW_C_Clue
