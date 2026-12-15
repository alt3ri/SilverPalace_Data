local SMC_Common_SkillsUICynthia = {}
SMC_Common_SkillsUICynthia.WidgetList = {
  UMG_Crosshair = {
    WidgetName = "UMG_CrosshairCynthia",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Cynthia/UMG_Cynthia_Crosshair.UMG_Cynthia_Crosshair_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUICynthia/Controller/c_UMG_Cynthia_Crosshair",
    bBindingDebug = true
  },
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPCynthia",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Cynthia/UMG_Cynthia_StatusBar_New.UMG_Cynthia_StatusBar_New_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUICynthia/Controller/c_UMG_Cynthia_StatusBar_New",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUICynthia.bBindingDebug = true
return SMC_Common_SkillsUICynthia
