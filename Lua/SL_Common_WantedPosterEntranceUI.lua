local SL_Common_WantedPosterEntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_WantedPosterEntranceUI.value = {
  {
    SystemName = "WantedPosterEntranceUISystem",
    SystemPath = "/Module/CommonSubModule/SubModule_WantedPosterEntranceUI/ModuleSystem/s_CSM_WPSEUI_WantedPosterEntranceUISystem"
  },
  {
    SystemName = "WantedPosterEntranceTeamSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_WantedPosterEntranceUI/ModuleSystem/s_CSM_WPSEUI_WantedPosterEntranceTeamSystem"
  }
}
return SL_Common_WantedPosterEntranceUI
