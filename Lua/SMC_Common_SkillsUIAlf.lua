local SMC_Common_SkillsUIAlf = {}
SMC_Common_SkillsUIAlf.WidgetList = {
  UMG_Crosshair = {
    WidgetName = "UMG_CrosshairAlf",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Alf/UMG_Alf_Crosshair.UMG_Alf_Crosshair_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIAlf/Controller/c_UMG_Alf_Crosshair",
    bBindingDebug = true
  },
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPAlf",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Alf/UMG_Alf_StatusBar_New.UMG_Alf_StatusBar_New_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIAlf/Controller/c_UMG_Alf_StatusBar_New",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIAlf.bBindingDebug = true
return SMC_Common_SkillsUIAlf
