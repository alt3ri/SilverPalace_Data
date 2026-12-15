local SL_Common_FollowAssistant = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_FollowAssistant.value = {
  {
    SystemName = "FollowAssistant",
    SystemPath = "Module/CommonSubModule/SubModule_FollowAssistant/ModuleSystem/s_Common_FollowAssistant"
  },
  {
    SystemName = "FollowAssistantDialogueBubbleSystem",
    SystemPath = "Module/CommonSubModule/SubModule_FollowAssistant/ModuleSystem/s_CSM_FA_DialogueBubbleSystem"
  },
  {
    SystemName = "FollowAssistantTransition",
    SystemPath = "Module/CommonSubModule/SubModule_FollowAssistant/ModuleSystem/s_CSM_FA_TransitionSystem"
  }
}
return SL_Common_FollowAssistant
