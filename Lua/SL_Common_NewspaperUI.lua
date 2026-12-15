local SL_Common_NewspaperUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_NewspaperUI.value = {
  {
    SystemName = "NewspaperMainUI",
    SystemPath = "/Module/CommonSubModule/SubModule_NewspaperUI/ModuleSystem/s_CSM_NUI_NewspaperMainUI"
  },
  {
    SystemName = "NewspaperHistoryUI",
    SystemPath = "/Module/CommonSubModule/SubModule_NewspaperUI/ModuleSystem/s_CSM_NUI_NewspaperHistoryUI"
  }
}
return SL_Common_NewspaperUI
