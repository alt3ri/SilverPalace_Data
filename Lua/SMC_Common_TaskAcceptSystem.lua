local SMC_Common_TaskAcceptSystem = {}
SMC_Common_TaskAcceptSystem.Pool_Accept_Max = 20
SMC_Common_TaskAcceptSystem.Pool_Cond_Max = 30
SMC_Common_TaskAcceptSystem.AcceptConditionMap = {
  [1] = "Module/CommonSubModule/SubModule_TaskAcceptSystem/AcceptCond/lt_Common_TaskAccept_Cond_PlayerArrivePosition",
  [2] = "Module/CommonSubModule/SubModule_TaskAcceptSystem/AcceptCond/lt_Common_TaskAccept_Cond_NPCStateChange",
  [3] = "Module/CommonSubModule/SubModule_TaskAcceptSystem/AcceptCond/lt_Common_TaskAccept_Cond_ScenarioEnd"
}
SMC_Common_TaskAcceptSystem.AcceptClassName = "lt_Common_TaskAccept"
SMC_Common_TaskAcceptSystem.AcceptClassPath = "Module/CommonSubModule/SubModule_TaskAcceptSystem/ModuleSystem/lt_Common_TaskAccept"
return SMC_Common_TaskAcceptSystem
