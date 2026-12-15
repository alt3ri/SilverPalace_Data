local SMC_Common_SkillsUILorin = {}
SMC_Common_SkillsUILorin.WidgetList = {
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPLorin",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Lorin/UMG_Lorin_StatusBar.UMG_Lorin_StatusBar_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUILorin/Controller/c_UMG_Lorin_StatusBar",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUILorin.bBindingDebug = true
return SMC_Common_SkillsUILorin
