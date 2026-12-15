local SMC_Common_SkillsUIAshley = {}
SMC_Common_SkillsUIAshley.WidgetList = {
  UMG_Crosshair = {
    WidgetName = "UMG_CrosshairAshley",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Ashley/UMG_Ashley_Crosshair.UMG_Ashley_Crosshair_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIAshley/Controller/c_UMG_Ashley_Crosshair",
    bBindingDebug = true
  },
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPAshley",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Ashley/UMG_Ashley_StatusBar.UMG_Ashley_StatusBar_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIAshley/Controller/c_UMG_Ashley_StatusBar",
    bBindingDebug = true
  },
  UMG_ExtraEffect = {
    WidgetName = "UMG_SkillExAshley",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Ashley/UMG_Ashley_ExtraEffect.UMG_Ashley_ExtraEffect_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIAshley/Controller/c_UMG_Ashley_ExtraEffect",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIAshley.bBindingDebug = true
return SMC_Common_SkillsUIAshley
