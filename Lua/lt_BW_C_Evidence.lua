local lt_BW_C_Evidence = {}

function lt_BW_C_Evidence:OnConstruct(CaseID, EvidenceID, EvidenceState)
  self.CaseID = CaseID
  self.EvidenceID = EvidenceID
  self.EvidenceState = EvidenceState
end

return lt_BW_C_Evidence
