local SMC_Common_AreaControl = {}
SMC_Common_AreaControl.DAPath = "/Game/LogicRes/DevelopGame/SystemFunctionController/DA_SystemFunctionControllerDataConfig.DA_SystemFunctionControllerDataConfig"
SMC_Common_AreaControl.AreaCheckInterval = 0.1
SMC_Common_AreaControl.ExtraCategory_ForceMove = "ForceMove"
SMC_Common_AreaControl.FuncCategoryNameMap = {
  JustWalk = SMC_Common_AreaControl.ExtraCategory_ForceMove,
  JustRun = SMC_Common_AreaControl.ExtraCategory_ForceMove
}
SMC_Common_AreaControl.CommonBlockStates = {
  [UE.EWorldState.EWS_PreFight] = true,
  [UE.EWorldState.EWS_Fight] = true,
  [UE.EWorldState.EWS_PostFight] = true
}
return SMC_Common_AreaControl
