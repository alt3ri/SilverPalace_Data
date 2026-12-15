local SL_Common_GameSettingUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GameSettingUI.value = {
  {
    SystemName = "GameSettingUI",
    SystemPath = "/Module/CommonSubModule/SubModule_GameSettingUI/ModuleSystem/s_CSM_GSUI_GameSettingUI"
  },
  {
    SystemName = "UILoader",
    SystemPath = "/Module/CommonSubModule/SubModule_GameSettingUI/ModuleSystem/s_CSM_GSUI_UILoader"
  }
}
return SL_Common_GameSettingUI
