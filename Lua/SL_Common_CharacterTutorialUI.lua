local SL_Common_CharacterTutorialUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_CharacterTutorialUI.value = {
  {
    SystemName = "CharacterTutorialUISystem",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterTutorialUI/ModuleSystem/s_CSM_CTUI_CharacterTutorialUISystem"
  },
  {
    SystemName = "CharacterTutorialUIDispatchSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterTutorialUI/ModuleSystem/s_CSM_CTUI_CharacterTutorialUIDispatchSystem"
  },
  {
    SystemName = "CombatTutorialUISystem",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterTutorialUI/ModuleSystem/s_CSM_CTUI_CombatTutorialUISystem"
  }
}
return SL_Common_CharacterTutorialUI
