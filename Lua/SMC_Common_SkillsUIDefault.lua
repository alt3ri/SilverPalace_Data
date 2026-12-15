local SMC_Common_SkillsUIDefault = {}
SMC_Common_SkillsUIDefault.WidgetList = {
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPDefault",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Default/UMG_Default_StatusBar.UMG_Default_StatusBar_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIDefault/Controller/c_UMG_Default_StatusBar",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIDefault.bBindingDebug = true
return SMC_Common_SkillsUIDefault
