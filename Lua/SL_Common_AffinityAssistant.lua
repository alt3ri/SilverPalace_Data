local SL_Common_AffinityAssistant = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_AffinityAssistant.value = {
  {
    SystemName = "Assistant",
    SystemPath = "Module/CommonSubModule/SubModule_AffinityAssistant/ModuleSystem/s_Common_AffinityAssistant"
  },
  {
    SystemName = "AssistantDialogueBubbleSystem",
    SystemPath = "Module/CommonSubModule/Submodule_AffinityAssistant/ModuleSystem/s_CSM_AA_DialogueBubbleSystem"
  }
}
return SL_Common_AffinityAssistant
