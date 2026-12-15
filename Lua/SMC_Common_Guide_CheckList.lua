local SMC_Common_Guide_CheckList = {}
local ECheckListGuideCondition = _SP.DataManager.DataEnumTypeConfig.ECheckListGuideCondition
SMC_Common_Guide_CheckList.SubSystemBasePath = "/Module/CommonSubModule/SubModule_Guide_CheckList/ModuleSystem/"
SMC_Common_Guide_CheckList.ConditionMap = {
  [ECheckListGuideCondition.PlayerSkill] = SMC_Common_Guide_CheckList.SubSystemBasePath .. "s_CSM_GCL_ConditionPlayerSkill",
  [ECheckListGuideCondition.PlayerInput] = SMC_Common_Guide_CheckList.SubSystemBasePath .. "s_CSM_GCL_ConditionPlayerInput",
  [ECheckListGuideCondition.PlayerHoldInput] = SMC_Common_Guide_CheckList.SubSystemBasePath .. "s_CSM_GCL_ConditionPlayerHoldInput"
}
SMC_Common_Guide_CheckList.GroupObjPath = SMC_Common_Guide_CheckList.SubSystemBasePath .. "s_CSM_GCL_GuideGroup"
return SMC_Common_Guide_CheckList
