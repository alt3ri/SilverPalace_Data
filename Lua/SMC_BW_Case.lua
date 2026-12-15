local SMC_BW_Case = {}
SMC_BW_Case.CaseType = _SP.DataManager.DataEnumTypeConfig.CaseType
SMC_BW_Case.ClueState = {OnHand = 1, OnBoard = 2}
SMC_BW_Case.EvidenceState = {Exploring = 1, Explored = 2}
SMC_BW_Case.StageDirection = {
  Forward = "forward",
  Backward = "backward",
  None = "none"
}
SMC_BW_Case.CaseClassBasePath = "Module/MainModule_BigWorld/SM_BW_Case/ModuleSystem/"
SMC_BW_Case.CaseClassPath = {
  [SMC_BW_Case.CaseType.Main] = SMC_BW_Case.CaseClassBasePath .. "lt_BW_C_Case",
  [SMC_BW_Case.CaseType.Deduction] = SMC_BW_Case.CaseClassBasePath .. "lt_BW_C_CaseDeduction",
  [SMC_BW_Case.CaseType.Region] = SMC_BW_Case.CaseClassBasePath .. "lt_BW_C_Case",
  [SMC_BW_Case.CaseType.Side] = SMC_BW_Case.CaseClassBasePath .. "lt_BW_C_Case"
}
SMC_BW_Case.ClueClassPath = SMC_BW_Case.CaseClassBasePath .. "lt_BW_C_Clue"
SMC_BW_Case.ConclusionClassPath = SMC_BW_Case.CaseClassBasePath .. "lt_BW_C_Conclusion"
SMC_BW_Case.EvidenceClassPath = SMC_BW_Case.CaseClassBasePath .. "lt_BW_C_Evidence"
return SMC_BW_Case
