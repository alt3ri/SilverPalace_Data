local SMC_Common_SkillsUIArgos = {}
SMC_Common_SkillsUIArgos.WidgetList = {
  UMG_Crosshair = {
    WidgetName = "UMG_CrosshairArgos",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Argos/UMG_Argos_Crosshair.UMG_Argos_Crosshair_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIArgos/Controller/c_UMG_Argos_Crosshair",
    bBindingDebug = true
  },
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPArgos",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Argos/UMG_Argos_StatusBar.UMG_Argos_StatusBar_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIArgos/Controller/c_UMG_Argos_StatusBar",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIArgos.bBindingDebug = true
return SMC_Common_SkillsUIArgos
