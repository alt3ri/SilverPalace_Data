local SL_Common_GeneralShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GeneralShopUI.value = {
  {
    SystemName = "AchievementMainUISys",
    SystemPath = "/Module/CommonSubModule/SubModule_AchievementUI/ModuleSystem/s_CSM_AchievementUI_Main"
  },
  {
    SystemName = "AchievementListUISys",
    SystemPath = "/Module/CommonSubModule/SubModule_AchievementUI/ModuleSystem/s_CSM_AchievementUI_List"
  }
}
return SL_Common_GeneralShopUI
