local SL_Common_GameSettingCenter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GameSettingCenter.value = {
  {
    SystemName = "SettingCalOption",
    SystemPath = "/Module/CommonSubModule/SubModule_GameSettingCenter/ModuleSystem/s_CSM_GSC_SettingCalOption"
  },
  {
    SystemName = "GameSettingCenter",
    SystemPath = "/Module/CommonSubModule/SubModule_GameSettingCenter/ModuleSystem/s_CSM_GSC_GameSettingCenter"
  }
}
return SL_Common_GameSettingCenter
