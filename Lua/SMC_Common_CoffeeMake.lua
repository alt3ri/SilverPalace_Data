local SMC_Common_CoffeeMake = {}
SMC_Common_CoffeeMake.CoffeeMakeProcessStepType = {
  None = 0,
  SelectBeans = 2,
  Grind = 3,
  Extraction = 4,
  AddIns = 5,
  Foam = 6,
  Settlement = 8,
  Match = 9,
  PreCountDown = 10
}
SMC_Common_CoffeeMake.CoffeeMakeProcessStepTypeName = {
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.None] = "None",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.SelectBeans] = "SelectBeans",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Grind] = "Grind",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Extraction] = "Extraction",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.AddIns] = "AddIns",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Foam] = "Foam",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Settlement] = "Settlement",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Match] = "Match",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.PreCountDown] = "PreCountDown"
}
SMC_Common_CoffeeMake.CoffeeMakeProcessStepPath = {
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.SelectBeans] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_SelectBeans",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Grind] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Grind",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Extraction] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Extraction",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.AddIns] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_AddIns",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Foam] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Foam",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Settlement] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Settlement",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.Match] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_Match",
  [SMC_Common_CoffeeMake.CoffeeMakeProcessStepType.PreCountDown] = "Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/ProcessState/Step_CSM_CM_PreCountDown"
}
return SMC_Common_CoffeeMake
