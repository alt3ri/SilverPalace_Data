local SL_Common_BossHealthBarUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_BossHealthBarUI.value = {
  {
    SystemName = "BossHealth",
    SystemPath = "/Module/CommonSubModule/SubModule_BossHealthBarUI/ModuleSystem/s_CSM_BHBUI_BossHealth"
  },
  {
    SystemName = "BossHealthBar_Decorator",
    SystemPath = "/Module/CommonSubModule/SubModule_BossHealthBarUI/ModuleSystem/s_CSM_BHBUI_BossHealthBar_Decorator"
  },
  {
    SystemName = "AshleyBossHealthWidgetSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BossHealthBarUI/ModuleSystem/s_CSM_BHBUI_AshleyBossHealthWidgetSystem"
  }
}
return SL_Common_BossHealthBarUI
