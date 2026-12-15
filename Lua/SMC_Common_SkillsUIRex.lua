local SMC_Common_SkillsUIRex = {}
SMC_Common_SkillsUIRex.WidgetList = {
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPRex",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Rex/UMG_Rex_StatusBar_New.UMG_Rex_StatusBar_New_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIRex/Controller/c_UMG_Rex_StatusBar_New"
  }
}
SMC_Common_SkillsUIRex.PointState = {
  Empty = 0,
  Ready = 1,
  Full = 2
}
return SMC_Common_SkillsUIRex
