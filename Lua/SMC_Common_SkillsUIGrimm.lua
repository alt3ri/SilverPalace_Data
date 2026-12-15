local SMC_Common_SkillsUIGrimm = {}
SMC_Common_SkillsUIGrimm.WidgetList = {
  UMG_Crosshair = {
    WidgetName = "UMG_CrosshairGrimm",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Grimm/UMG_Grimm_SkillUI_OuterFrame.UMG_Grimm_SkillUI_OuterFrame_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIGrimm/Controller/c_UMG_Grimm_Crosshair",
    bBindingDebug = true
  },
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPGrimm",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Grimm/UMG_Grimm_StatusBar.UMG_Grimm_StatusBar_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIGrimm/Controller/c_UMG_Grimm_StatusBar",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIGrimm.FrameCurvePath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Grimm/FrameScaleCurve.FrameScaleCurve"
SMC_Common_SkillsUIGrimm.VXScaleCurvePath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Grimm/VXScaleCurve.VXScaleCurve"
return SMC_Common_SkillsUIGrimm
