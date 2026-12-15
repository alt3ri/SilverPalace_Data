local SMC_Common_SkillsUIGratia = {}
SMC_Common_SkillsUIGratia.WidgetList = {
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPGratia",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Gratia/UMG_Gratia_StatusBar.UMG_Gratia_StatusBar_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIGratia/Controller/c_UMG_Gratia_StatusBar",
    bBindingDebug = true
  },
  UMG_ExtraEffect = {
    WidgetName = "UMG_SkillExGratia",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Gratia/UMG_Gratia_ExtraEffect.UMG_Gratia_ExtraEffect_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIGratia/Controller/c_UMG_Gratia_ExtraEffect",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIGratia.bBindingDebug = true
return SMC_Common_SkillsUIGratia
