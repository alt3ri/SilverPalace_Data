local SL_Common_ChatUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_ChatUI.value = {
  {
    SystemName = "ChatMainUI",
    SystemPath = "/Module/CommonSubModule/SubModule_ChatUI/ModuleSystem/s_CSM_CUI_ChatMainUI"
  },
  {
    SystemName = "ChatInitiateUI",
    SystemPath = "/Module/CommonSubModule/SubModule_ChatUI/ModuleSystem/s_CSM_CUI_ChatInitiateUI"
  }
}
return SL_Common_ChatUI
