local SMC_Common_SkillsUIFirtho = {}
SMC_Common_SkillsUIFirtho.WidgetList = {
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPFirtho",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Firtho/UMG_Firtho_StatusBar.UMG_Firtho_StatusBar_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIFirtho/Controller/c_UMG_Firtho_StatusBar",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIFirtho.bBindingDebug = true
return SMC_Common_SkillsUIFirtho
