local SMC_Common_Hunt = {}
SMC_Common_Hunt.HuntTarget = _SP.MakeClass("Module/CommonSubModule/SubModule_Hunt/Data/lt_H_D_HuntTarget")
SMC_Common_Hunt.HuntTargetOnBoard = _SP.MakeClass("Module/CommonSubModule/SubModule_Hunt/Data/lt_H_D_HuntTarget_OnBoard")
SMC_Common_Hunt.EHuntSettlementType = {
  InactiveConclusion = 1,
  ActivateConclusion = 2,
  UnFoundTarget = 3,
  FoundTarget = 4,
  KilledBoss = 5
}
return SMC_Common_Hunt
