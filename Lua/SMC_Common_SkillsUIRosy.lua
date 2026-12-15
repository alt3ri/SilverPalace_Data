local SMC_Common_SkillsUIRosy = {}
SMC_Common_SkillsUIRosy.WidgetList = {
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPRosy",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Rosy/UMG_Rosy_StatusBar_New.UMG_Rosy_StatusBar_New_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIRosy/Controller/c_UMG_Rosy_StatusBar_New"
  }
}
return SMC_Common_SkillsUIRosy
