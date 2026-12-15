local SL_Common_UIManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_UIManager.value = {
  {
    SystemName = "UIInputGMSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_UIManager/ModuleSystem/s_CSM_UIM_UIInputGMSystem"
  },
  {
    SystemName = "UIPoolGMSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_UIManager/ModuleSystem/s_CSM_UIM_UIPoolGMSystem"
  }
}
return SL_Common_UIManager
